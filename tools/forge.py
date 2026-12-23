"""Procedural character modelling toolkit (runs inside Blender's Python).
All coordinates are Godot space: Y up, character faces +Z, its left is +X, metres."""
import numpy as np, json, math, os
V=lambda *a: np.array(a,dtype=float)
rng=np.random.default_rng(7)
def nrm(a): return a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9)
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def lerp(a,b,t): return a+(b-a)*t
# ---------- SDF primitives ----------
def rc(p,a,b,ra,rb=None):
    rb=ra if rb is None else rb
    a=np.asarray(a,float);b=np.asarray(b,float);ba=b-a
    t=np.clip(((p-a)@ba)/(ba@ba),0,1)
    return np.linalg.norm(p-a-t[:,None]*ba,axis=1)-(ra+(rb-ra)*t)
def ell(p,c,r,R=None):
    q=p-np.asarray(c,float)
    if R is not None: q=q@R
    r=np.asarray(r,float)
    k0=np.linalg.norm(q/r,axis=1);k1=np.linalg.norm(q/(r*r),axis=1)
    return k0*(k0-1)/np.maximum(k1,1e-9)
def box(p,c,h,r=0.0,R=None):
    q=p-np.asarray(c,float)
    if R is not None: q=q@R
    q=np.abs(q)-(np.asarray(h,float)-r)
    return np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0)-r
def smin(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
def un(k,*ds):
    d=ds[0]
    for e in ds[1:]: d=smin(d,e,k)
    return d
def rot(axis,deg):
    a=math.radians(deg);x,y,z=nrm(np.asarray(axis,float));c,s=math.cos(a),math.sin(a);C=1-c
    return np.array([[c+x*x*C,x*y*C-z*s,x*z*C+y*s],[y*x*C+z*s,c+y*y*C,y*z*C-x*s],[z*x*C-y*s,z*y*C+x*s,c+z*z*C]])
def wob(p,f,seed=0):
    r=np.random.default_rng(seed);o=0
    for i in range(5):
        k=nrm(r.normal(size=3))*f*(1+.35*i); o=o+np.sin(p@k+r.uniform(0,6.28)+1.3*np.sin(p@(k[[1,2,0]]*.6)))/(1+.35*i)
    return o/3
def limb_uv(p,a,b):
    """distance along limb and angle around it"""
    a=np.asarray(a,float);ba=np.asarray(b,float)-a;L=np.linalg.norm(ba);d=ba/L
    x=nrm(np.cross(d,V(0,0,1)));y=np.cross(d,x);q=p-a
    return q@d,np.arctan2(q@y,q@x),L
# ---------- surface nets ----------
def grid_eval(f,lo,hi,h):
    ax=[np.arange(l,u+h,h) for l,u in zip(lo,hi)];sh=tuple(map(len,ax))
    P=np.stack(np.meshgrid(*ax,indexing='ij'),-1).reshape(-1,3)
    return np.concatenate([f(c) for c in np.array_split(P,max(1,len(P)//250000))]).reshape(sh),ax
def sdf_mesh(f,lo,hi,h,project=3):
    lo=np.asarray(lo,float);d,ax=grid_eval(f,lo,hi,h);s=d<0;sh=np.array(d.shape)
    csh=tuple(sh-1);acc=np.zeros(csh+(3,));cnt=np.zeros(csh,int);quads=[]
    for a in range(3):
        b,c=(a+1)%3,(a+2)%3
        sl0=[slice(None)]*3;sl1=[slice(None)]*3;sl0[a]=slice(0,-1);sl1[a]=slice(1,None)
        d0,d1=d[tuple(sl0)],d[tuple(sl1)];I=np.argwhere((d0<0)!=(d1<0))
        if not len(I): continue
        v0=d0[tuple(I.T)];v1=d1[tuple(I.T)];t=v0/(v0-v1)
        pos=I.astype(float);pos[:,a]+=t
        ok=(I[:,b]>0)&(I[:,c]>0)&(I[:,b]<sh[b]-1)&(I[:,c]<sh[c]-1);I=I[ok];pos=pos[ok];v0=v0[ok]
        cs=[]
        for db,dc in((-1,-1),(0,-1),(0,0),(-1,0)):
            C=I.copy();C[:,b]+=db;C[:,c]+=dc;cs.append(C)
            np.add.at(acc,tuple(C.T),pos);np.add.at(cnt,tuple(C.T),1)
        q=np.stack([np.ravel_multi_index(tuple(C.T),csh) for C in cs],1)
        fl=v0>=0;q[fl]=q[fl][:,::-1];quads.append(q)
    m=cnt.ravel()>0;idx=-np.ones(m.size,int);idx[m]=np.arange(m.sum())
    v=(acc.reshape(-1,3)[m]/cnt.ravel()[m][:,None])*h+lo;q=idx[np.concatenate(quads)]
    for _ in range(project):
        g=grad(f,v,h*.35);e=f(v);st=(e/np.maximum((g*g).sum(1),.15))[:,None]*g
        n=np.linalg.norm(st,axis=1,keepdims=True);v=v-st*np.minimum(1,h*.6/np.maximum(n,1e-9))
    return v,q
def grad(f,v,e=.002):
    return np.stack([(f(v+e*np.eye(3)[i])-f(v-e*np.eye(3)[i]))/(2*e) for i in range(3)],1)
# ---------- parametric pieces: return (verts, faces(list of quads/tris arr), uv per vertex) ----------
def gridfaces(nu,nv,close_u=False,off=0):
    i,j=np.meshgrid(np.arange(nu if close_u else nu-1),np.arange(nv-1),indexing='ij');i=i.ravel();j=j.ravel();i2=(i+1)%nu
    return np.stack([i*nv+j,i2*nv+j,i2*nv+j+1,i*nv+j+1],1)+off
def tube(path,r,n=8,cap=True,flat=1.0,up=None,ucount=None):
    P=np.asarray(path,float);m=len(P);r=np.broadcast_to(np.asarray(r,float),(m,))
    T=nrm(np.gradient(P,axis=0));N=np.zeros_like(P)
    x=np.asarray(up,float) if up is not None else (V(0,1,0) if abs(T[0][1])<.9 else V(1,0,0))
    for i in range(m):
        x=x-T[i]*(x@T[i]);x=x/max(np.linalg.norm(x),1e-9);N[i]=x
    B=np.cross(T,N);a=np.linspace(0,2*np.pi,n,endpoint=False)
    v=(P[None]+(np.cos(a)[:,None,None]*N[None]*flat+np.sin(a)[:,None,None]*B[None])*r[None,:,None]).reshape(-1,3)
    L=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))])
    uv=np.stack([np.repeat(a/6.283*max(r.max()*6.28,.01),m),np.tile(L,n)],1)
    F=[tuple(q) for q in gridfaces(n,m,True)]
    if cap:
        F.append(tuple(np.arange(n)*m)[::-1]);F.append(tuple(np.arange(n)*m+m-1))
    return v,F,uv
def shell(S,nu,nv,th,rim=0.0,rimw=1,bulge=0.0,ref=None):
    """Thick plate from surface S(u,v)->pos, u,v in 0..1. Normal is dS/du x dS/dv flipped to point outward by sign of th."""
    u,v=np.meshgrid(np.linspace(0,1,nu),np.linspace(0,1,nv),indexing='ij');u=u.ravel();v=v.ravel();e=1e-3
    P=S(u,v);n=nrm(np.cross(S(u+e,v)-S(u-e,v),S(u,v+e)-S(u,v-e)))
    flip=ref is not None and ((P-np.asarray(ref,float))*n).sum(1).mean()<0
    if flip: n=-n
    ed=np.minimum(np.minimum(u,1-u)*(nu-1),np.minimum(v,1-v)*(nv-1))
    o=abs(th)*np.where(ed<.5,.35,1)+np.where((ed>.5)&(ed<rimw+.6),rim,0)+bulge*np.sin(np.pi*u)*np.sin(np.pi*v)
    out=P+n*o[:,None];inn=P-n*(abs(th)*.3)
    G=gridfaces(nu,nv);F=[tuple(q) for q in G]+[tuple(q[::-1]) for q in G+nu*nv]
    I=np.arange(nu*nv).reshape(nu,nv);loop=np.concatenate([I[:,0],I[-1,1:],I[::-1,-1][1:],I[0,::-1][1:-1]])
    k=len(loop)
    for a in range(k):
        x,y=loop[a],loop[(a+1)%k];F.append((y,x,x+nu*nv,y+nu*nv))
    P2=P.reshape(nu,nv,3);du=np.linalg.norm(np.diff(P2,axis=0),axis=2).mean(1);dv=np.linalg.norm(np.diff(P2,axis=1),axis=2).mean(0)
    U=np.concatenate([[0],np.cumsum(du)]);W=np.concatenate([[0],np.cumsum(dv)])
    uv=np.stack([np.repeat(U,nv),np.tile(W,nu)],1)
    if flip: F=[f[::-1] for f in F]
    return np.concatenate([out,inn]),F,np.concatenate([uv,uv])
def spline(pts,n):
    P=np.asarray(pts,float);m=len(P);t=np.linspace(0,m-1,n);i=np.clip(t.astype(int),0,m-2);f=(t-i)[:,None]
    Q=np.concatenate([[2*P[0]-P[1]],P,[2*P[-1]-P[-2]]]);a,b,c,d=Q[i],Q[i+1],Q[i+2],Q[i+3]
    return .5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f**2+(3*b-a-3*c+d)*f**3)
def rope(path,r,strands=3,turns=30,n=7):
    P=np.asarray(path,float);T=nrm(np.gradient(P,axis=0));x=V(0,1,0) if abs(T[0][1])<.8 else V(1,0,0);N=[]
    for t in T: x=nrm(x-t*(x@t));N.append(x)
    N=np.array(N);B=np.cross(T,N);L=np.linspace(0,1,len(P));out=[]
    for s in range(strands):
        a=2*np.pi*(turns*L+s/strands);out.append(tube(P+(np.cos(a)[:,None]*N+np.sin(a)[:,None]*B)*r*.52,r*.56,n))
    return merge(out)
def merge(ps):
    v=[];F=[];uv=[];o=0
    for a,f,u in ps:
        v.append(a);uv.append(u);F+= [tuple(int(x)+o for x in q) for q in f];o+=len(a)
    return np.concatenate(v),F,np.concatenate(uv)
def dome(c,n,r,h=.6,seg=8,rings=3):
    n=nrm(np.asarray(n,float));x=nrm(np.cross(n,V(.3,.9,.2)));y=np.cross(n,x);v=[np.asarray(c,float)+n*r*h];F=[]
    for i in range(1,rings+1):
        a=i/rings*np.pi/2
        for j in range(seg):
            t=j/seg*2*np.pi;v.append(np.asarray(c,float)+n*r*h*math.cos(a)+(x*math.cos(t)+y*math.sin(t))*r*math.sin(a))
    for j in range(seg): F.append((0,1+j,1+(j+1)%seg))
    for i in range(rings-1):
        for j in range(seg):
            a=1+i*seg+j;b=1+i*seg+(j+1)%seg;F.append((a,a+seg,b+seg,b))
    v=np.array(v);return v,F,np.stack([(v-c)@x,(v-c)@y],1)
def surf_loop(f,c,axis,start,n=72,a0=0,a1=360,off=0.0,rmax=.6,tilt=None):
    """points where rays from c (perp. to axis) leave the solid f: used to wrap belts and straps"""
    axis=nrm(np.asarray(axis,float));x=np.asarray(start,float);x=nrm(x-axis*(x@axis));y=np.cross(axis,x)
    a=np.radians(np.linspace(a0,a1,n));D=np.cos(a)[:,None]*x+np.sin(a)[:,None]*y;C=np.broadcast_to(np.asarray(c,float),(n,3))
    if tilt is not None: C=C+tilt(a)[:,None]*axis
    ts=np.linspace(.01,rmax,120);best=np.full(n,.05)
    for t in ts:
        ins=f(C+D*t)<0;best=np.where(ins,t,best)
    for _ in range(6): best=best-f(C+D*best[:,None])*.8
    return C+D*(best+off)[:,None],D
def band(P,N,w,th,nw=5,round_=.35,closed=False,wv=None):
    """flat strap of width w following points P with outward normals N"""
    P=np.asarray(P,float);T=nrm(np.gradient(P,axis=0));
    if closed: T[0]=T[-1]=nrm(P[1]-P[-2])
    N=nrm(N-T*(N*T).sum(1)[:,None]);W=np.cross(T,N) if wv is None else nrm(np.broadcast_to(wv,P.shape))
    m=len(P);w=np.broadcast_to(np.asarray(w,float),(m,));s=np.linspace(-1,1,nw)
    top=[(x,th*(1-round_*abs(x)**4)) for x in s];prof=top+[(1,-th*.4),(-1,-th*.4)]
    v=np.concatenate([P+W*(x*w/2)[:,None]+N*y for x,y in prof]);n=len(prof)
    F=[tuple(q) for q in gridfaces(n,m,True)]
    if not closed: F+= [tuple(np.arange(n)*m)[::-1],tuple(np.arange(n)*m+m-1)]
    L=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))])
    uv=np.concatenate([np.stack([L,np.full(m,x*w.mean()/2)],1) for x,_ in prof]);return v,F,uv
# ---------- model ----------
class Model:
    def __init__(s,name): s.name=name;s.bones={};s.order=[];s.parts=[];s.chains=[];s.mats=[]
    def bone(s,n,par,h,t): s.bones[n]=(par,np.asarray(h,float),np.asarray(t,float));s.order.append(n)
    def chain(s,name,par,pts,**kw):
        ns=[]
        for i in range(len(pts)-1):
            n=f"{name}_{i}";s.bone(n,par if i==0 else ns[-1],pts[i],pts[i+1]);ns.append(n)
        s.chains.append(dict(name=name,parent=par,bones=ns,tip=[float(x) for x in pts[-1]],**kw));return ns
    def auto(s,v,names,k=.022):
        D=np.stack([rc(v,s.bones[n][1],s.bones[n][2],0) for n in names],1);D-=D.min(1,keepdims=True)
        w=np.exp(-D/k);w/=w.sum(1,keepdims=True);return names,w
    def add(s,geo,mat,skin,uv=None,sharp=40,mask=0.0,k=.022):
        v,F=np.asarray(geo[0],float),geo[1];uv=geo[2] if len(geo)>2 else uv
        if isinstance(skin,str): names,w=[skin],np.ones((len(v),1))
        elif isinstance(skin,list): names,w=s.auto(v,skin,k)
        else: names,w=skin
        s.parts.append(dict(v=v,F=[tuple(int(a) for a in q) for q in F],uv=uv,mat=mat,names=names,w=np.asarray(w),mask=np.broadcast_to(mask,(len(v),)).astype(float),sharp=sharp))
        if mat not in s.mats: s.mats.append(mat)
        return s.parts[-1]
    def sdf(s,f,lo,hi,h,mat,skin,tris=None,**kw):
        v,q=sdf_mesh(f,lo,hi,h);F=q
        if tris and len(q)*2>tris: v,F=decimate(v,q,tris/(len(q)*2))
        return s.add((v,F),mat,skin,**kw)
    def mirror(s,start):
        for p in list(s.parts[start:]):
            q=dict(p);q['v']=p['v']*V(-1,1,1);q['F']=[f[::-1] for f in p['F']]
            q['names']=[n.replace('.L','.#').replace('.R','.L').replace('.#','.R') for n in p['names']];s.parts.append(q)
    def tris(s): return sum(len(f)-2 for p in s.parts for f in p['F'])
def decimate(v,q,ratio):
    import bpy
    me=bpy.data.meshes.new('t');me.from_pydata(v.tolist(),[],[tuple(map(int,x)) for x in q]);o=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(o)
    m=o.modifiers.new('d','DECIMATE');m.ratio=ratio;dg=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(dg).to_mesh()
    nv=np.empty(len(e.vertices)*3);e.vertices.foreach_get('co',nv);F=[tuple(p.vertices) for p in e.polygons];bpy.data.objects.remove(o);return nv.reshape(-1,3),F
def B(v): v=np.asarray(v,float);return np.stack([v[...,0],-v[...,2],v[...,1]],-1)
def export(model,path,ao=True,ao_dist=.25,skinned=True):
    import bpy
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    sc=bpy.context.scene;Vs=[];Fs=[];mi=[];uvl=[];mask=[];o=0;W={};sharpn=[]
    for p in model.parts:
        Vs.append(p['v']);mask.append(p['mask']);k=model.mats.index(p['mat'])
        n=np.zeros_like(p['v'])
        fi=0
        for f in p['F']:
            a,b,c=p['v'][f[0]],p['v'][f[1]],p['v'][f[2]];fn=np.cross(b-a,c-a)
            Fs.append(tuple(i+o for i in f));mi.append(k);sharpn.append(p['sharp'])
            if p.get('fuv') is not None: uvl+=p['fuv'][fi:fi+len(f)];fi+=len(f)
            elif p['uv'] is not None: uvl+= [tuple(p['uv'][i]) for i in f]
            else:
                ax=int(np.argmax(np.abs(fn)))
                for i in f:
                    q=p['v'][i];uvl.append((q[2],q[1]) if ax==0 else (q[0],q[2]) if ax==1 else (q[0],q[1]))
        for j,nm in enumerate(p['names']): W.setdefault(nm,[]).append((o,p['w'][:,j]))
        o+=len(p['v'])
    v=np.concatenate(Vs);mask=np.concatenate(mask)
    bad=~np.isfinite(v).all(1)
    if bad.any(): raise SystemExit(f"Error: {bad.sum()} NaN vertices")
    me=bpy.data.meshes.new(model.name);me.from_pydata(B(v).tolist(),[],Fs)
    for m in model.mats:
        me.materials.append(bpy.data.materials.new(m))
    me.polygons.foreach_set('material_index',mi);me.polygons.foreach_set('use_smooth',[True]*len(Fs))
    ob=bpy.data.objects.new(model.name,me);sc.collection.objects.link(ob)
    ul=me.uv_layers.new(name='UV');ul.data.foreach_set('uv',np.array(uvl).ravel())
    me.set_sharp_from_angle(angle=math.radians(42))
    # curvature -> edge wear
    E=np.empty(len(me.edges)*2,int);me.edges.foreach_get('vertices',E);E=E.reshape(-1,2)
    N=np.empty(len(v)*3);me.vertices.foreach_get('normal',N);N=N.reshape(-1,3);bv=B(v)
    d=bv[E[:,1]]-bv[E[:,0]];l=np.linalg.norm(d,axis=1)+1e-6;c=((N[E[:,1]]-N[E[:,0]])*d).sum(1)/l
    cur=np.zeros(len(v));ct=np.zeros(len(v))
    for a in(0,1): np.add.at(cur,E[:,a],c);np.add.at(ct,E[:,a],1)
    cur=np.clip(cur/np.maximum(ct,1)*1.6,0,1)
    aov=np.ones(len(v))
    if ao:
        import addon_utils;addon_utils.enable('cycles');sc.render.engine='CYCLES';sc.cycles.samples=48;sc.cycles.device='CPU'
        if sc.world is None: sc.world=bpy.data.worlds.new('w')
        sc.world.light_settings.distance=ao_dist
        at=me.color_attributes.new('ao','FLOAT_COLOR','POINT');me.color_attributes.active_color=at
        bpy.context.view_layer.objects.active=ob;ob.select_set(True)
        bpy.ops.object.bake(type='AO',target='VERTEX_COLORS')
        a=np.empty(len(v)*4);me.color_attributes['ao'].data.foreach_get('color',a);aov=np.clip(a.reshape(-1,4)[:,0],0,1);me.color_attributes.remove(me.color_attributes['ao'])
    # glTF exporter drops vertex colours after the first material, so pack into UV2: x = trim level(0-20) + ao, y = wear
    lv=np.empty(len(me.loops),int);me.loops.foreach_get('vertex_index',lv);u2=me.uv_layers.new(name='DATA')
    u2.data.foreach_set('uv',np.stack([np.round(mask*20)+aov*.96+.02,cur],1)[lv].ravel())
    if skinned:
        ad=bpy.data.armatures.new('rig');ar=bpy.data.objects.new('Rig',ad);sc.collection.objects.link(ar)
        bpy.context.view_layer.objects.active=ar;bpy.ops.object.mode_set(mode='EDIT')
        for n in model.order:
            par,h,t=model.bones[n];b=ad.edit_bones.new(n);b.head=B(h);b.tail=B(t)
            if par: b.parent=ad.edit_bones[par]
        bpy.ops.object.mode_set(mode='OBJECT')
        for n in model.order: ob.vertex_groups.new(name=n)
        for nm,L in W.items():
            g=ob.vertex_groups[nm]
            for off,w in L:
                qz=np.round(w*64).astype(int)
                for lv in np.unique(qz[qz>0]): g.add((np.nonzero(qz==lv)[0]+off).tolist(),lv/64,'REPLACE')
        ob.parent=ar;ob.modifiers.new('a','ARMATURE').object=ar
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_vertex_color='NONE',export_all_influences=False,export_influence_nb=4,export_def_bones=False)
    if skinned:
        J={n:[float(x) for x in model.bones[n][1]] for n in model.order};T={n:[float(x) for x in model.bones[n][2]] for n in model.order}
        json.dump(dict(joints=J,tails=T,chains=model.chains),open(path.replace('.glb','.json'),'w'))
    print('EXPORTED',path,'tris',model.tris(),'verts',len(v),'bones',len(model.order))
