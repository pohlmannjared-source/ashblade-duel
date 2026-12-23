"""Pieces shared by the newer fighters: skirts, legs, chains of links, beads, patches, cracks."""
from body import *
def ball(c,r,seg=12,k=8,sq=1.0):
    a=np.linspace(.06,np.pi-.06,k);c=np.asarray(c,float);return tube(np.stack([c[0]+0*a,c[1]-np.cos(a)*r*sq,c[2]+0*a],1),np.sin(a)*r,seg)
def turned(c,axis,prof,seg=20):
    n=nrm(np.asarray(axis,float));P=[np.asarray(c,float)+n*h for h,_ in prof];return tube(P,[r for _,r in prof],seg)
def arclen(P): return np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))])
def at(P,L,s): return np.array([np.interp(s,L,P[:,k]) for k in range(3)])
def links(path,L=.036,W=.024,r=.0044,up=None,n=12,seg=6):
    """a chain of alternating links along a path"""
    P=np.asarray(path,float);C=arclen(P);k=max(2,int(C[-1]/(L*.70)));out=[]
    for i in range(k):
        s=(i+.5)/k*C[-1];c=at(P,C,s);t=nrm(at(P,C,min(s+.006,C[-1]))-at(P,C,max(s-.006,0)));u=V(0,0,1) if up is None else (up[min(len(up)-1,int(np.searchsorted(C,s)))] if np.ndim(up)==2 else np.asarray(up,float))
        b=np.cross(t,u);b=nrm(b) if np.linalg.norm(b)>.05 else nrm(np.cross(t,V(1,0,.2)));b=b if i%2 else nrm(np.cross(t,b));a=np.linspace(0,6.2832,n+1)
        out.append(tube(c+t*(np.cos(a)*L/2)[:,None]+b*(np.sin(a)*W/2)[:,None],r,seg,cap=False))
    return merge(out)
def onto(f,P,o,it=10):
    P=np.asarray(P,float)
    for _ in range(it): P=P-((f(P)-o)[:,None]*nrm(grad(f,P)))*.9
    return P
def crack(m,f,start,dirs,skin,r=.0022,step=.013,n=9,o=.0,glow='glow',edge='char',seed=0,branch=.35):
    """a jagged glowing crack wandering over the surface f"""
    rg=np.random.default_rng(seed);todo=[(np.asarray(start,float),nrm(np.asarray(dirs,float)),n,r)]
    while todo:
        p,d,k,w=todo.pop();pts=[p]
        for i in range(k):
            g=nrm(grad(f,p[None]))[0];d=nrm(d-g*(d@g)+.75*np.cross(g,d)*rg.uniform(-1,1));p=p+d*step*rg.uniform(.6,1.3);pts.append(p)
            if rg.random()<branch and k-i>3: s=rg.choice([-1,1]);todo.append((p,nrm(d+1.1*s*np.cross(g,d)),(k-i)//2+1,w*.75))
        if len(pts)<3: continue
        Q=onto(f,np.concatenate([lerp(np.array(pts[i]),np.array(pts[i+1]),np.linspace(0,1,3,endpoint=False)[:,None]) for i in range(len(pts)-1)]),o);t=np.linspace(0,1,len(Q));N=nrm(grad(f,Q))
        if edge: m.add(tube(Q-N*.0006,w*2.6*(1-t*.75),6,flat=.42,up=N[0]),edge,skin)
        m.add(tube(Q+N*.0004,w*(1-t*.8),5),glow,skin)
def patch(m,f,c,nor,up,w,h,mat,skin,o=.004,stitch='cord',nu=9,nv=9,rag=.0):
    n=nrm(np.asarray(nor,float));y=nrm(np.asarray(up,float)-n*(np.asarray(up,float)@n));x=np.cross(y,n);c=np.asarray(c,float)
    def S(u,v):
        u=np.asarray(u,float);v=np.asarray(v,float);P=c+x*((u-.5)*w*(1+.08*np.sin(v*7)))[...,None]+y*((v-.5)*h*(1+.07*np.sin(u*6+1)))[...,None]+n*.05
        return onto(f,P.reshape(-1,3),o,8).reshape(P.shape)
    g=shell(S,nu,nv,.0026,.0006,ref=c-n*.2);m.add(g,mat,skin(g[0]) if callable(skin) else skin)
    if stitch:
        st=[]
        for a in np.linspace(.08,.92,max(3,int(w/.016))):
            for v0,v1 in((-.06,.07),(.93,1.06)): q=S(np.array([a,a]),np.array([v0,v1]));st.append(tube([q[0],(q[0]+q[1])/2+n*.0026,q[1]],.0011,4))
        for a in np.linspace(.08,.92,max(3,int(h/.016))):
            for u0,u1 in((-.06,.07),(.93,1.06)): q=S(np.array([u0,u1]),np.array([a,a]));st.append(tube([q[0],(q[0]+q[1])/2+n*.0026,q[1]],.0011,4))
        g=merge(st);m.add(g,stitch,skin(g[0]) if callable(skin) else skin)
def eyes(m,hc,glow=False):
    for x in(1,-1):
        e=hc+V(.0315*x,.005,.0735);m.add(dome(e-V(0,0,.004),V(0,0,1),.0135,1.15,16,8),'eye','head',mask=0.0);m.add(dome(e+V(0,0,.0106),V(0,0,1),.0062,.5,14,3),'glow' if glow else 'eye','head',mask=.5)
        if not glow: m.add(dome(e+V(0,0,.0128),V(0,0,1),.0030,.6,10,2),'eye','head',mask=1.0)
def even(P,k=4):
    P=np.array(P)
    for _ in range(k): Q=P[:-1];Q=(np.roll(Q,1,0)+2*Q+np.roll(Q,-1,0))/4;P=np.concatenate([Q,Q[:1]])
    return P
class Skirt:
    """cloth hung from the hips: r(angle, 0..1 down) sets its cut"""
    def __init__(s,m,TOP,LN,x0,x1,z0,z1,stiff=.07,CA=(24,68,112,158,-158,-112,-68,-24),nj=4):
        s.m=m;s.T=TOP;s.L=LN;s.k=(x0,x1,z0,z1);CN=['sk'+c for c in 'ABCDEFGHIJ'[:len(CA)]]
        for n,a in zip(CN,CA):
            r=math.radians(a);m.chain(n,'hips',[V(math.sin(r),0,math.cos(r))*float(s.rad(r,v,.012))+V(0,TOP-LN*v,0) for v in np.linspace(0,1,nj+1)],kind='skirt',stiff=stiff)
        s.W=skirt_skin(m,CN,CA,TOP,LN,njoint=nj)
    def rad(s,a,v,o=0):
        v=np.maximum(v,0);x0,x1,z0,z1=s.k;return 1/np.sqrt((np.sin(a)/(x0+x1*v**.8))**2+(np.cos(a)/(z0+z1*v**.85))**2)+o
    def at(s,a,v,o): r=s.rad(a,v,o);return np.stack([np.sin(a)*r,s.T-s.L*v,np.cos(a)*r],-1)
    def panel(s,a0,a1,sg,off,v1=1.,v0=0.,rag=.03,folds=1.,taper=0.):
        def S(u,v):
            a=np.radians(lerp(a0+taper*v,a1-taper*v,u))*sg;vv=lerp(v0,v1,v)+rag*(np.sin(a*7+1)+.7*np.sin(a*19)+.5*np.sin(a*37+2))*ss(.75,1,v)
            f=(.004+.017*vv)*(np.sin(a*8.5+.8*np.sin(vv*4))+.35*np.sin(a*19+1))*folds;return s.at(a,vv,off+f)
        return S
    def cloth(s,S,nu,nv,out,inn,trim='trim',th=.0034,edge=(1,1,1)):
        g=shell(S,nu,nv,th,ref=(0,.8,0));n=nu*nv;m=s.m
        m.add((g[0][:n],[f for f in g[1] if max(f)<n],g[2][:n]),out,s.W(g[0][:n]));m.add((g[0][n:],[tuple(i-n for i in f) for f in g[1] if min(f)>=n],g[2][n:]),inn,s.W(g[0][n:]))
        for on,(T,a,b) in zip(edge,((lambda u,v:S(u*.05,v),4,nv),(lambda u,v:S(.95+.05*u,v),4,nv),(lambda u,v:S(u,.955+.045*v),nu,4))):
            if on and trim: H=shell(T,a,b,th*1.75,.0008,ref=(0,.8,0));m.add(H,trim,s.W(H[0]),mask=float(trim=='trim'))
def legs(m,j,trou='cloth_mid',boot_='leather',wrap='cloth_teal',bag=0.0,sole_='lacquer',stud='gold'):
    """left leg: trousers, wrapped boots. Returns the boot solid"""
    th,kn_,an,to=(j[k] for k in('th','kn','an','to'))
    def leg(p):
        h,a,L=limb_uv(p,th,kn_);d=smin(rc(p,th+V(-.004,.02,0),kn_,.090+bag*.4,.060+bag),rc(p,kn_,kn_+(an-kn_)*.34,.062+bag,.056+bag*.7),.03);y=p[:,1];return d-(.0046+bag*.12)*np.sin(a*5+y*24+1.6*np.sin(y*15))*ss(.98,.8,y)-.005*np.sin(y*92+a*1.4+np.sin(a*3))*ss(.60,.46,y)
    m.sdf(cut(leg,(V(0,1.03,0),V(0,1,0)),(V(-.004,.9,0),V(-1,0,0))),(-.02,.28,-.16),(.25,1.05,.16),.0082,trou,['hips','thigh.L','shin.L'],tris=11000,k=.03)
    def boot(p):
        d=smin(rc(p,kn_+(an-kn_)*.10,kn_+(an-kn_)*.55,.058,.052),rc(p,kn_+(an-kn_)*.55,an,.052,.039),.03);f=un(.03,rc(p,an+V(0,-.035,-.03),to+V(0,.010,-.03),.038,.033),rc(p,to+V(0,.006,-.03),to+V(.002,-.004,.074),.033,.017),ell(p,an+V(0,-.04,-.032),(.035,.045,.040)));d=smin(d,f,.03)
        y=p[:,1];a=np.arctan2(p[:,0]-an[0],p[:,2]-an[2]);d=d-.0026*np.sin(y*120+a*1.5)*ss(.22,.12,y)*ss(.07,.1,y);return smax(d,-(y-.012),.006)
    m.sdf(cut(boot,(V(0,.49,-.03),V(0,1,-.2))),(.02,0,-.12),(.23,.60,.22),.0057,boot_,['shin.L','foot.L','toe.L'],tris=8500,k=.02)
    so=[(math.cos(a),math.sin(a)) for a in np.linspace(0,6.283,40,endpoint=False)];cx=an[0]+.004
    ctr=np.array([[cx+x*(.039 if z>0 else .032)*(1-.12*z),0,.055+z*.137] for x,z in so]);v=np.concatenate([ctr,ctr+V(0,.020,0)]);m.add((v,[(i,(i+1)%40,40+(i+1)%40,40+i)[::-1] for i in range(40)]+[tuple(range(40)),tuple(range(40,80))[::-1]]),sole_,['foot.L','toe.L'])
    sh=lambda y:kn_+(an-kn_)*((kn_[1]-y)/(kn_[1]-an[1]))
    for k,y in enumerate(np.linspace(.465,.15,9)):   # criss-crossed wrapping
        P,D=surf_loop(boot,sh(y),(0,1,0),(0,0,-1),40,off=.0025+.001*(k%2),rmax=.12,tilt=lambda a,k=k:.016*np.sin(a+k*np.pi));m.add(band(P,D,.030,.0036,5,closed=True),wrap,'shin.L')
    for t in(.12,.38,.64):
        P,D=surf_loop(boot,an+(to-an)*t+V(0,-.005,.01),(0,.25,1),(0,-1,0),40,off=.003,rmax=.12);m.add(band(P,D,.020,.004,5,closed=True),wrap,'foot.L')
    if stud: 
        P,D=surf_loop(boot,sh(.485),(0,1,0),(0,0,-1),40,off=.006,rmax=.14);m.add(band(P,D,.018,.005,5,closed=True),'leather','shin.L')
        for i in range(0,40,5): m.add(dome(P[i]+D[i]*.004,D[i],.0052,.7,8,3),stud,'shin.L')
    return leg,boot
def finish(m,SC,name):
    for p in m.parts: p['v']=p['v']*SC
    for n,(a,b,c) in list(m.bones.items()): m.bones[n]=(a,b*SC,c*SC)
    for c in m.chains: c['tip']=[q*SC for q in c['tip']]
    for i,p in enumerate(m.parts):
        if not np.isfinite(p['v']).all(): print('Error NaN part',i,p['mat'])
    print('tris',m.tris());export(m,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/%s.glb'%name),ao=not os.environ.get('DRAFT'))
