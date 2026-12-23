"""Clothes for the bodies of human.py: cut from the body's own surface, let out, then dropped on it with a cloth simulation."""
from human import *
def split(v,F,W,n=1):
    """divides every quad into four, carrying weights along"""
    for _ in range(n):
        F=[tuple(f) for f in F];E={};vs=[v];ws=[W];k=len(v)
        fc=np.array([v[list(f)].mean(0) for f in F]);fw=np.array([W[list(f)].mean(0) for f in F]);ed=[]
        for f in F:
            for a,b in zip(f,f[1:]+f[:1]):
                e=(min(a,b),max(a,b))
                if e not in E: E[e]=k+len(ed);ed.append(e)
        ed=np.array(ed);c0=k+len(ed);G=[]
        for i,f in enumerate(F):
            for q in range(len(f)): a,b,p=f[q],f[(q+1)%len(f)],f[q-1];G.append((a,E[(min(a,b),max(a,b))],c0+i,E[(min(a,p),max(a,p))]))
        v=np.concatenate([v,v[ed].mean(1),fc]);W=np.concatenate([W,W[ed].mean(1),fw]);F=G
    return v,F,W
def edges(F): return np.array(sorted({(min(a,b),max(a,b)) for f in F for a,b in zip(f,tuple(f[1:])+(f[0],))}))
def soften(v,F,it=2,k=.5,hold=None):
    E=edges(F);c=np.zeros(len(v));np.add.at(c,E.ravel(),1)
    for _ in range(it):
        s=np.zeros_like(v);np.add.at(s,E[:,0],v[E[:,1]]);np.add.at(s,E[:,1],v[E[:,0]]);d=s/np.maximum(c,1)[:,None]-v;v=v+d*k*(1 if hold is None else (1-hold)[:,None])
    return v
def normals(v,F):
    n=np.zeros_like(v)
    for f in F:
        a=v[f[0]];x=np.cross(v[f[1]]-a,v[f[2]]-a)+(np.cross(v[f[2]]-a,v[f[3]]-a) if len(f)>3 else 0)
        for i in f: n[i]+=x
    return nrm(n)
def cut_from(h,keep,parts=1,group='helper-tights',smooth=2):
    """a piece of the close-fitting suit around the body. keep(points, weights of a bone) chooses it"""
    F=h.groups[group];k=keep(h.v);F=[tuple(c[0] for c in f) for f in F if all(k[c[0]] for c in f)];u=sorted({i for f in F for i in f});at={i:q for q,i in enumerate(u)}
    nm=sorted(h.W);W=np.stack([h.W[n][u] for n in nm],1);v,F,W=split(h.v[u],[tuple(at[i] for i in f) for f in F],W,parts);v=soften(v,F,smooth)
    return v,F,(nm,W)
def drape(v,F,solids,pin=None,frames=36,let_out=.0,gravity=9.8,stiff=6.0,bend=.25,gap=.004,mass=.25,goal=None,damp=4.0,quality=6,self_=False):
    """lets the cloth fall. pin: 0..1 how firmly each point is held (to where it starts, or to goal by the end). let_out: how much bigger the cloth is than its cut"""
    import bpy
    sc=bpy.context.scene;sc.frame_start=1;sc.frame_end=frames;sc.gravity=(0,0,-gravity);O=[]
    def ob(n,v,F):
        me=bpy.data.meshes.new(n);me.from_pydata(B(v).tolist(),[],[tuple(int(i) for i in f) for f in F]);o=bpy.data.objects.new(n,me);sc.collection.objects.link(o);O.append(o);return o
    for a,G,*thin in solids:
        o=ob('solid',a,G);o.modifiers.new('c','COLLISION');c=o.collision;c.thickness_outer=gap;c.thickness_inner=.004 if thin else .05;c.cloth_friction=12;c.use_normal=False;c.use_culling=False
    o=ob('cloth',v,F)
    if goal is not None:
        o.shape_key_add(name='a');k=o.shape_key_add(name='b');k.data.foreach_set('co',B(goal).ravel());k.value=0;k.keyframe_insert('value',frame=1);k.value=1;k.keyframe_insert('value',frame=int(frames*.5))
    m=o.modifiers.new('cloth','CLOTH');c=m.settings;c.quality=quality;c.mass=mass;c.tension_stiffness=c.compression_stiffness=stiff;c.shear_stiffness=stiff*.4;c.bending_stiffness=bend;c.tension_damping=c.compression_damping=c.shear_damping=damp;c.bending_damping=.5;c.air_damping=2.0;c.shrink_min=c.shrink_max=-let_out
    m.collision_settings.use_collision=bool(solids);m.collision_settings.distance_min=gap;m.collision_settings.collision_quality=3;m.collision_settings.use_self_collision=self_
    if self_: m.collision_settings.self_distance_min=.004
    if pin is not None:
        g=o.vertex_groups.new(name='pin');q=np.round(np.asarray(pin)*32).astype(int)
        for l in np.unique(q[q>0]): g.add(np.nonzero(q==l)[0].tolist(),l/32,'REPLACE')
        c.vertex_group_mass='pin';c.pin_stiffness=8.0
    m.point_cache.frame_start=1;m.point_cache.frame_end=frames
    for f in range(1,frames+1): sc.frame_set(f)
    e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();a=np.empty(len(e.vertices)*3);e.vertices.foreach_get('co',a);a=a.reshape(-1,3);r=np.stack([a[:,0],a[:,2],-a[:,1]],1)
    mv=np.linalg.norm(r-v,axis=1);print('drape',len(v),'points, moved %.3f mean %.3f max'%(mv.mean(),mv.max()))
    for x in O: bpy.data.objects.remove(x)
    sc.frame_set(1);return r
def capped(v,F):
    """closes every hole with a fan, so that inside and outside are certain"""
    E={}
    for f in F:
        for a,b in zip(f,f[1:]+f[:1]): E[(a,b)]=1
    nx={b:a for (a,b) in E if (b,a) not in E};V_=[tuple(q) for q in np.asarray(v)];G=list(F);seen=set()
    for s0 in list(nx):
        if s0 in seen: continue
        L=[];q=s0
        while q in nx and q not in seen: seen.add(q);L.append(q);q=nx[q]
        if len(L)<3 or q!=s0: continue
        c=len(V_);V_.append(tuple(np.asarray(v)[L].mean(0)));G+=[(a,b,c) for a,b in zip(L,L[1:]+L[:1])]
    return np.array(V_),G
def subdivide(p):
    """splits every four-sided face of a part in four, keeping skin weights and texture layout"""
    v=[tuple(q) for q in p['v']];W=np.asarray(p['w']);W2=[w for w in W];E={};F=[];U=[];k=0;fuv=p['fuv']
    def mid(ix):
        ky=tuple(sorted(ix))
        if ky not in E: E[ky]=len(v);v.append(tuple(np.mean([p['v'][i] for i in ix],0)));W2.append(np.mean([W[i] for i in ix],0))
        return E[ky]
    for f in p['F']:
        n=len(f);u=np.array(fuv[k:k+n]);k+=n;c=mid(f);uc=u.mean(0)
        for i in range(n): a,b,z=f[i],f[(i+1)%n],f[i-1];F.append((a,mid((a,b)),c,mid((z,a))));U+=[tuple(u[i]),tuple((u[i]+u[(i+1)%n])/2),tuple(uc),tuple((u[i]+u[i-1])/2)]
    p['v']=np.array(v);p['w']=np.array(W2);p['mask']=np.zeros(len(v));p['uv']=None;p['F']=F;p['fuv']=U;return p
def keep_out(v,f,d):
    """no cloth inside the body"""
    for _ in range(3):
        e=f(v)-d;i=e<0
        if not i.any(): break
        v=v.copy();v[i]-=e[i,None]*nrm(grad(f,v[i]))
    return v
def two_sided(m,v,F,out,inn,skin,uv=None,th=.0022,**kw):
    n=normals(v,F);m.add((v+n*th*.5,F,uv) if uv is not None else (v+n*th*.5,F),out,skin,**kw)
    if inn: m.add((v-n*th*.5,[f[::-1] for f in F],uv) if uv is not None else (v-n*th*.5,[f[::-1] for f in F]),inn,skin,**kw)
def sheet(S,nu,nv):
    u,v=np.meshgrid(np.linspace(0,1,nu),np.linspace(0,1,nv),indexing='ij');P=S(u.ravel(),v.ravel());return P,[tuple(q)[::-1] for q in gridfaces(nu,nv)],u.ravel(),v.ravel()
def cloth_uv(P,nu,nv):
    q=P.reshape(nu,nv,3);a=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=2).mean(1))]);b=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(q,axis=1),axis=2).mean(0))]);return np.stack([np.repeat(a,nv),np.tile(b,nu)],1)
def flat_uv(v,j,F):
    """lays cloth texture along limbs and around the trunk"""
    x=np.abs(v[:,0]);d=nrm(j['wr']-j['ua']);q=v*V(0,1,1)+np.stack([x,0*x,0*x],1)-j['ua'];t=q@d;arm=(t>.02)&(x>j['ua'][0]-.02);a=nrm(np.cross(d,V(0,0,1)))
    U=np.where(arm,q@a+q[:,2],v[:,0]+v[:,2]*np.sign(v[:,0]+1e-6));return np.stack([U,np.where(arm,t,v[:,1])],1)
# ---------- hair
def lock(P,w,up,col=0,curl=.25,nw=3,taper=.55,v0=0.,v1=1.):
    """a strip of strands along P, bowed across, facing up"""
    P=np.asarray(P,float);n=len(P);T=nrm(np.gradient(P,axis=0));U=np.broadcast_to(np.asarray(up,float),P.shape);U=nrm(U-T*(U*T).sum(1)[:,None]);X=np.cross(T,U);t=np.linspace(0,1,n);w=w*(1-taper*t**2.5);s=np.linspace(-1,1,nw)
    v=np.concatenate([P+X*(w/2*x)[:,None]-U*(w*curl*x*x)[:,None] for x in s]);uv=np.concatenate([np.stack([np.full(n,(col+.5+x*.48)/4),v0+(v1-v0)*t],1) for x in s]);F=[tuple(q) for q in gridfaces(nw,n)];return v,F,uv
def plait(P,r,n=6,cols=(0,1),**kw):
    """a solid roll of hair (material scalp)"""
    v,F,uv=tube(P,r,n,**kw);k=uv[:,0]/max(uv[:,0].max(),1e-6);return v,F,np.stack([(cols[0]+.12+.76*k)/4,uv[:,1]*1.6],1)
def groom(m,L,skin,mat='locks',**kw): 
    g=merge(L);return m.add(g,mat,skin(g[0]) if callable(skin) else skin,**kw)
def finish2(m,name):
    for i,p in enumerate(m.parts):
        if not np.isfinite(p['v']).all(): print('Error NaN part',i,p['mat'])
    by={}
    for p in m.parts: by[p['mat']]=by.get(p['mat'],0)+sum(len(f)-2 for f in p['F'])
    print('EXPORTED tris',m.tris(),by);export(m,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/%s.glb'%name))
