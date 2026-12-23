"""A real human body from the MakeHuman base mesh (CC0), shaped with its own sliders and stood in this game's rest pose.
Needs ../sources/mpfb/data and ../sources/mh (see README). Output space: Y up, faces +Z, its left is +X, metres."""
from forge import *
import gzip,glob
SRC=os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','sources'))
if os.name=='nt': SRC='\\\\?\\'+SRC   # some of these paths are longer than Windows normally allows
D=os.path.join(SRC,'mpfb','data');MH=os.path.join(SRC,'mh')
_base=None
def base():
    global _base
    if _base: return _base
    v=[];vt=[];groups={};g=None
    for l in open(os.path.join(D,'3dobjs','base.obj'),encoding='utf-8'):
        a=l.split()
        if not a: continue
        if a[0]=='v': v.append([float(x) for x in a[1:4]])
        elif a[0]=='vt': vt.append([float(x) for x in a[1:3]])
        elif a[0]=='g': g=groups.setdefault(a[1],[])
        elif a[0]=='f': g.append([tuple(int(y)-1 for y in x.split('/')[:2]) for x in a[1:]])
    _base=(np.array(v),np.array(vt),groups);return _base
def target(path):
    f=os.path.join(D,'targets',*path.split('/'))+'.target.gz'
    if not os.path.exists(f): return None
    I=[];X=[]
    for l in gzip.open(f,'rt'):
        a=l.split()
        if len(a)==4 and a[0][0]!='#': I.append(int(a[0]));X.append([float(x) for x in a[1:]])
    return np.array(I,int),np.array(X).reshape(-1,3)
def _mix(x,names):  # position on a scale of 0..1 between evenly spaced names
    t=x*(len(names)-1);i=min(int(t),len(names)-2);f=t-i;return [(n,w) for n,w in((names[i],1-f),(names[i+1],f)) if w>1e-4]
def shape(gender=1.0,age=.5,muscle=.5,weight=.5,prop=.5,height=.5,race=dict(asian=1.0),cup=.5,firm=.5,**sl):
    """sl: slider names with '/' written as __ and '-' as _, value 0..1. A name ending in _x takes -1..1 and picks decr / incr"""
    v=base()[0].copy();miss=[]
    def go(p,w):
        t=target(p)
        if t is None: miss.append(p);return
        v[t[0]]+=t[1]*w
    G=[(n,w) for n,w in(('female',1-gender),('male',gender)) if w>1e-4]
    A=_mix((age-.5)*2,['young','old']) if age>=.5 else [(n,w) for n,w in(('child',1-(age-.1875)/.3125),('young',(age-.1875)/.3125))]
    M=_mix(muscle,['minmuscle','averagemuscle','maxmuscle']);W=_mix(weight,['minweight','averageweight','maxweight'])
    for g,a in G:
        for ag,b in A:
            for r,c in race.items(): go(f'macrodetails/{r}-{g}-{ag}',a*b*c)
            for m,d in M:
                for w,e in W:
                    k=a*b*d*e;go(f'macrodetails/universal-{g}-{ag}-{m}-{w}',k)
                    if prop!=.5: go(f'macrodetails/proportions/{g}-{ag}-{m}-{w}-'+('ideal' if prop>.5 else 'uncommon')+'proportions',k*abs(prop-.5)*2)
                    if height!=.5: go(f'macrodetails/height/{g}-{ag}-{m}-{w}-'+('max' if height>.5 else 'min')+'height',k*abs(height-.5)*2)
                    if g=='female':
                        for cn,f in _mix(cup,['mincup','averagecup','maxcup']):
                            for fn,h in _mix(firm,['minfirmness','averagefirmness','maxfirmness']):
                                if (m,w,cn,fn)!=('averagemuscle','averageweight','averagecup','averagefirmness'): go(f'breast/female-{ag}-{m}-{w}-{cn}-{fn}',k*f*h)
    for n,x in sl.items():
        n=n.replace('__','/').replace('_','-')
        if n.endswith('-x'):
            for a,b in(('incr','decr'),('up','down'),('out','in'),('forward','backward'),('convex','concave')):
                if os.path.exists(os.path.join(D,'targets',*(n[:-2]+'-'+a).replace('/s-','/l-').split('/'))+'.target.gz'): n=n[:-2]+'-'+(a if x>0 else b);x=abs(x);break
        if n.split('/')[1].startswith('s-'):   # both sides
            for s in 'lr': go(n.replace('/s-','/'+s+'-'),x)
        else: go(n,x)
    if miss: print('no such slider:',miss[:12])
    return v
MAP={'root':'hips','pelvis':'hips','spine05':'hips','spine04':'spine','spine03':'spine','spine02':'chest','spine01':'chest','breast':'chest','clavicle':'clav','shoulder01':'clav','upperarm01':'uptw','upperarm02':'uparm',
 'lowerarm01':'foarm','lowerarm02':'fotw','wrist':'hand','metacarpal':'hand','upperleg':'thigh','lowerleg':'shin','foot':'foot','toe':'toe','neck':'neck','jaw':'jaw','eye':'eye'}
def bone_of(n):
    side=n[-2:] if n[-2:] in('.L','.R') else '';b=n[:-2] if side else n
    if b.startswith('finger'):
        f,k=int(b[6]),int(b[8]);return (('thumb' if f==1 else 'fing')+('a' if k==1 else 'b' if k==2 else 'b' if f==1 else 'c'))+side
    if b in('oris05','oris06','oris07','special04') or b.startswith('tongue') or b in('oris06','oris07'): return 'jaw'
    for k,t in MAP.items():
        if b.startswith(k): return t+(side if t not in('hips','spine','chest','neck','jaw') else '')
    return 'head'
class Human:
    """v: vertices in the rest pose, faces(group), j: joints, W: weights per bone name"""
    def __init__(s,hips=1.0,arms=True,**kw):
        b,vt,gr=base();raw=shape(**kw);s.vt=vt;s.groups=gr
        cen=lambda n: raw[sorted({c[0] for f in gr['joint-'+n] for c in f})].mean(0)
        J={'hips':cen('pelvis'),'spine':cen('spine-3'),'chest':cen('spine-2'),'neck':cen('neck'),'head':cen('head'),'top':cen('head-2'),'jaw':cen('jaw')}
        for a,n in(('sh','clavicle'),('ua','shoulder'),('el','elbow'),('wr','hand'),('th','upper-leg'),('kn','knee'),('an','ankle'),('to','foot-1'),('eye','eye')): J[a]=cen('l-'+n)
        for f in range(1,6):
            for k in range(1,5): J[f'f{f}{k}']=cen(f'l-finger-{f}-{k}')
        body=sorted({c[0] for f in gr['body'] for c in f});lo=raw[body,1].min()
        J['hips']=V(0,J['th'][1]+.42,J['th'][2]-.02)   # the game turns the pelvis about a point level with and between the hip joints
        k=hips/(J['hips'][1]-lo);s.k=k;o=V(0,-lo,-J['hips'][2])
        s.v=(raw+o)*k;s.j={n:(p+o)*k for n,p in J.items()}
        w=json.load(open(os.path.join(D,'rigs','standard','weights.default.json')))['weights'];W={}
        for n,L in w.items():
            a=W.setdefault(bone_of(n),np.zeros(len(raw)))
            for i,x in L: a[int(i)]+=x
        t=sum(W.values());s.W={n:a/np.maximum(t,1e-9) for n,a in W.items()};s.un=t<1e-6
        if s.un.any():   # helper parts follow the nearest skin
            from mathutils.kdtree import KDTree
            T=KDTree(len(body))
            for i in body: T.insert(raw[i],i)
            T.balance();idx=np.nonzero(s.un)[0];near=np.array([T.find(raw[i])[1] for i in idx])
            for a in s.W.values(): a[idx]=a[near]
        if arms: s._straighten()
        s.j['fi']=(s.j['f31']+s.j['f21']+s.j['f41'])/3
    def _straighten(s):
        """turn the arms so that they point the way the game's rest pose expects"""
        D45=nrm(V(.72,-.69,0));j=s.j;order=['clav','uptw','uparm','foarm','fotw','hand','thumba','thumbb','finga','fingb','fingc'];legs=['thigh','shin','foot','toe'];M={n:(np.eye(3),V(0,0,0)) for n in order+legs}
        def turn(p,a,b,to,names):
            f=nrm(b-a);x=np.cross(f,to);c=f@to;K=np.array([[0,-x[2],x[1]],[x[2],0,-x[0]],[-x[1],x[0],0]]);R=np.eye(3)+K+K@K/(1+c)
            for n in names: r,o=M[n];M[n]=(R@r,R@o+a-R@a)
            for q in p: j[q]=R@(j[q]-a)+a
        F=[f'f{f}{k}' for f in range(1,6) for k in range(1,5)]
        turn(['el','wr']+F,j['ua'].copy(),j['el'].copy(),D45,order[1:]);turn(['wr']+F,j['el'].copy(),j['wr'].copy(),nrm(D45+V(0,0,.07)),order[3:]);turn(F,j['wr'].copy(),(j['f31']+j['f21']+j['f41'])/3,D45,order[5:])
        turn(['kn','an','to'],j['th'].copy(),j['an'].copy(),nrm(V(.035,-1,(j['an']-j['th'])[2])),legs)
        a=j['an'].copy();turn(['to'],a,a+V(0,-1,0)+(j['to']-a)*0,V(0,-1,0),legs[2:])
        # palm: thumb side forward
        a=j['wr'].copy();ax=D45;t=j['f21']-j['f51'];t=nrm(t-ax*(t@ax));z=V(0,0,1);an=math.degrees(math.atan2(np.cross(t,z)@ax,t@z));R=rot(ax,an);print('palm turned %.0f'%an)
        for i,n in enumerate(order[4:]):
            r,o=M[n];Q=rot(ax,an*(.5 if n=='fotw' else 1));M[n]=(Q@r,Q@o+a-Q@a)
        for q in F: j[q]=R@(j[q]-a)+a
        out=np.zeros_like(s.v);left=s.v[:,0]>=0
        for n,w in s.W.items():
            q=n[:-2]
            if n.endswith('.L') and q in M: r,o=M[q];p=s.v@r.T+o
            elif n.endswith('.R') and q in M: r,o=M[q];f=V(-1,1,1);p=((s.v*f)@r.T+o)*f
            else: p=s.v
            out+=p*w[:,None]
        s.v=out
    def faces(s,group='body',keep=None):
        F=s.groups[group];return [f for f in F if keep is None or all(keep[c[0]] for c in f)]
    def rig(s,m):
        """bones of the model, named as rig.gd expects them"""
        j=s.j;B_=m.bone;B_('hips',None,j['hips'],j['spine']);B_('spine','hips',j['spine'],j['chest']);B_('chest','spine',j['chest'],j['neck']);B_('neck','chest',j['neck'],j['head']);B_('head','neck',j['head'],j['top']);B_('jaw','head',j['jaw'],j['jaw']+V(0,-.03,.08))
        for S,f in(('.L',V(1,1,1)),('.R',V(-1,1,1))):
            g=lambda n:j[n]*f;L=lerp
            B_('clav'+S,'chest',g('sh'),g('ua'));B_('uparm'+S,'clav'+S,g('ua'),g('el'));B_('uptw'+S,'clav'+S,g('ua'),L(g('ua'),g('el'),.5));B_('foarm'+S,'uparm'+S,g('el'),g('wr'));B_('fotw'+S,'foarm'+S,L(g('el'),g('wr'),.5),g('wr'));B_('hand'+S,'foarm'+S,g('wr'),g('fi'))
            mid=lambda k:(g(f'f2{k}')+g(f'f3{k}')+g(f'f4{k}')+g(f'f5{k}'))/4
            B_('finga'+S,'hand'+S,mid(1),mid(2));B_('fingb'+S,'finga'+S,mid(2),mid(3));B_('fingc'+S,'fingb'+S,mid(3),mid(4));B_('thumba'+S,'hand'+S,g('f11'),g('f12'));B_('thumbb'+S,'thumba'+S,g('f12'),g('f14'))
            B_('thigh'+S,'hips',g('th'),g('kn'));B_('shin'+S,'thigh'+S,g('kn'),g('an'));B_('foot'+S,'shin'+S,g('an'),g('to'));B_('toe'+S,'foot'+S,g('to'),g('to')+V(0,-.01,.07));B_('eye'+S,'head',g('eye'),g('eye')+V(0,0,.03))
        m.j=j;m.s=j['hips'][1];m.wd=j['ua'][0]/(.178*m.s);return j
    def skin(s,idx):
        """weights of chosen vertices, for Model.add"""
        n=[k for k,a in s.W.items() if a[idx].max()>1e-3];w=np.stack([s.W[k][idx] for k in n],1);return n,w/w.sum(1,keepdims=True)
    def part(s,m,F,mat,**kw):
        """adds faces of the base mesh, with their own texture layout"""
        idx=np.array(sorted({c[0] for f in F for c in f}));at={int(i):k for k,i in enumerate(idx)}
        p=m.add((s.v[idx],[tuple(at[c[0]] for c in f) for f in F]),mat,s.skin(idx),**kw);p['fuv']=[tuple(s.vt[c[1]]*V(1,1)) for f in F for c in f];return p

def clothes(h,kind,name,obj=None):
    """a MakeHuman add-on (brows, lashes, eyes, hair) fitted to this person: vertices, faces, uv per corner, weights"""
    d=os.path.join(MH,kind,name);f=os.path.join(d,(obj or name));v=[];vt=[];F=[]
    for l in open(f+'.obj',encoding='utf-8',errors='ignore'):
        a=l.split()
        if not a: continue
        if a[0]=='v': v.append([float(x) for x in a[1:4]])
        elif a[0]=='vt': vt.append([float(x) for x in a[1:3]])
        elif a[0]=='f': F.append([tuple(int(y)-1 for y in x.split('/')[:2]) for x in a[1:]])
    sc=np.ones(3);I=[];W=[];O=[];on=False
    for l in open(f+'.mhclo',encoding='utf-8',errors='ignore'):
        a=l.split()
        if not a or a[0][0]=='#': continue
        if a[0][:2] in('x_','y_','z_') and a[0][2:]=='scale': i='xyz'.index(a[0][0]);sc[i]=abs(h.v[int(a[1]),i]-h.v[int(a[2]),i])/float(a[3])
        elif a[0]=='verts': on=True
        elif on and a[0].lstrip('-').isdigit():
            if len(a)>=9: I.append([int(x) for x in a[:3]]);W.append([float(x) for x in a[3:6]]);O.append([float(x) for x in a[6:9]])
            elif len(a)==1: I.append([int(a[0])]*3);W.append([1,0,0]);O.append([0,0,0])
        elif on and len(I): on=False
    I=np.array(I);W=np.array(W);O=np.array(O)*sc;P=(h.v[I]*W[...,None]).sum(1)+O
    n=[k for k,a in h.W.items() if a[I].max()>1e-3];w=np.stack([(h.W[k][I]*W).sum(1) for k in n],1).clip(0);w/=np.maximum(w.sum(1,keepdims=True),1e-9)
    return P,F,np.array(vt),(n,w)
def add_clothes(m,c,mat,keep=None,**kw):
    P,F,vt,sk=c;F=[f for f in F if keep is None or keep(f)];u=sorted({a for f in F for a,_ in f});at={i:k for k,i in enumerate(u)}
    p=m.add((P[u],[tuple(at[a] for a,_ in f) for f in F]),mat,(sk[0],sk[1][u]),**kw);p['fuv']=[tuple(vt[b]) for f in F for _,b in f];return p
def face(m,h,brow='eyebrow001',lash='eyelashes01'):
    """eyes, brows and lashes"""
    c=clothes(h,'eyes','high-poly');vt=c[2];r=lambda f:np.linalg.norm(np.mean([vt[b] for _,b in f],0)-.5)
    add_clothes(m,c,'eye',keep=lambda f:h_iris(vt,f))
    if brow: add_clothes(m,clothes(h,'eyebrows',brow),'brow')
    if lash: add_clothes(m,clothes(h,'eyelashes',lash),'lash')
_eye=None
def h_iris(vt,f):
    global _eye
    if _eye is None: _eye=pix(os.path.join(MH,'eyes','materials','brown_eye.png'))
    u=np.mean([vt[b] for _,b in f],0)%1;H,W=_eye.shape[:2];return _eye[int(u[1]*(H-1)),int(u[0]*(W-1)),3]>.9
# ---------- pictures
def pix(path):
    """rows from the bottom up, 0..1, colours left as they are in the file"""
    import bpy
    im=bpy.data.images.load(path);im.colorspace_settings.name='Non-Color';a=np.empty(im.size[0]*im.size[1]*4,np.float32);im.pixels.foreach_get(a);a=a.reshape(im.size[1],im.size[0],4);bpy.data.images.remove(im);return a
def save(path,a):
    import zlib,struct
    a=(np.clip(a[::-1],0,1)*255+.5).astype(np.uint8);H,W,C=a.shape;raw=np.concatenate([np.zeros((H,1),np.uint8),a.reshape(H,-1)],1).tobytes()
    ch=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d));open(path,'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',W,H,8,{1:0,3:2,4:6}[C],0,0,0))+ch(b'IDAT',zlib.compress(raw,6))+ch(b'IEND',b''))
def blur(a,r):
    """box blur, three times"""
    for _ in range(3):
        for ax in(0,1):
            k=2*r+1;p=np.concatenate([np.take(a,range(-r-1,0),ax),a,np.take(a,range(0,r),ax)],ax);c=np.cumsum(p,ax,dtype=np.float64);a=((np.take(c,range(k,c.shape[ax]),ax)-np.take(c,range(0,c.shape[ax]-k),ax))/k).astype(np.float32)
    return a
def paint(shape_,polys,val=1.0):
    """fills polygons given in uv"""
    H,W=shape_;o=np.zeros((H,W),np.float32)
    for P in polys:
        P=np.asarray(P)*[W,H];x0,y0=np.maximum(np.floor(P.min(0)).astype(int)-1,0);x1,y1=np.minimum(np.ceil(P.max(0)).astype(int)+2,[W,H])
        if x1<=x0 or y1<=y0: continue
        X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5);s=[(b[0]-a[0])*(Y-a[1])-(b[1]-a[1])*(X-a[0]) for a,b in zip(P,np.roll(P,-1,0))];i=np.all([q>=-1.5*np.linalg.norm(b-a) for q,a,b in zip(s,P,np.roll(P,-1,0))],0)|np.all([q<=1.5*np.linalg.norm(b-a) for q,a,b in zip(s,P,np.roll(P,-1,0))],0)
        o[y0:y1,x0:x1][i]=val
    return o
# ---------- solids
def field(v,F,lo=None,hi=None,h=.010,pad=.07,cache=None):
    """signed distance to a closed or open mesh, sampled on a grid, as a function usable with forge's sdf tools"""
    from mathutils.bvhtree import BVHTree
    v=np.asarray(v,float);u=sorted({i for f in F for i in f});lo=v[u].min(0)-pad if lo is None else np.asarray(lo,float);hi=v[u].max(0)+pad if hi is None else np.asarray(hi,float)
    T=BVHTree.FromPolygons(v.tolist(),[tuple(int(i) for i in f) for f in F]);ax=[np.arange(a,b+h,h) for a,b in zip(lo,hi)];n=tuple(map(len,ax));D=np.empty(n)
    def ev(P):
        o=np.empty(len(P))
        for k,p in enumerate(P):
            q,nn,_,d=T.find_nearest(p);o[k]=d if (p[0]-q[0])*nn[0]+(p[1]-q[1])*nn[1]+(p[2]-q[2])*nn[2]>=0 else -d
        return o
    P=np.stack(np.meshgrid(*[a[::3] for a in ax],indexing='ij'),-1);c=ev(P.reshape(-1,3).tolist()).reshape(P.shape[:3])  # coarse first, fine only near the surface
    G=np.stack(np.meshgrid(*[np.minimum(np.arange(k)/3,(len(range(0,k,3))-1)-1e-6) for k in n],indexing='ij'),-1).reshape(-1,3);D=_tri(c,G);near=np.abs(D)<h*4.5
    gi=np.argwhere(near.reshape(n));D[near]=ev(np.stack([ax[k][gi[:,k]] for k in range(3)],1).tolist());D=D.reshape(n)
    def f(p):
        p=np.asarray(p,float);g=(p-lo)/h;e=np.clip(g,0,np.array(n)-1.0001);return _tri(D,e)+np.linalg.norm((g-e)*h,axis=1)
    return f
def _tri(D,e):
    i=np.minimum(np.floor(e).astype(int),np.array(D.shape)-2);i=np.maximum(i,0);r=e-i;x,y,z=i.T;a,b,c=r.T
    return (((D[x,y,z]*(1-a)+D[x+1,y,z]*a)*(1-b)+(D[x,y+1,z]*(1-a)+D[x+1,y+1,z]*a)*b)*(1-c)+((D[x,y,z+1]*(1-a)+D[x+1,y,z+1]*a)*(1-b)+(D[x,y+1,z+1]*(1-a)+D[x+1,y+1,z+1]*a)*b)*c)
