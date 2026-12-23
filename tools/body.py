from forge import *
D45=nrm(V(.72,-.69,0));BK=nrm(V(.69,.72,0));Z=V(0,0,1)
AR=np.stack([D45,BK,Z],1)   # left hand frame: finger dir, back of hand, thumb side
def rig(m,s=1.0,wide=1.0):
    """s: overall height scale, wide: shoulder/hip width"""
    P=lambda x,y,z:V(x*s*wide,y*s,z*s)
    j=dict(hips=P(0,1.0,0),spine=P(0,1.12,0),chest=P(0,1.29,-.01),neck=P(0,1.52,-.02),head=P(0,1.61,-.005),top=P(0,1.84,0),
      sh=P(.03,1.46,0),ua=P(.178,1.465,-.02),th=P(.095,.95,0),kn=P(.112,.52,.018),an=P(.122,.095,-.02),to=P(.13,.028,.11),te=P(.135,.02,.19))
    j['el']=j['ua']+D45*.29*s;j['wr']=j['el']+nrm(D45+V(0,0,.07))*.262*s;j['fi']=j['wr']+D45*.1*s
    m.bone('hips',None,j['hips'],j['spine']);m.bone('spine','hips',j['spine'],j['chest']);m.bone('chest','spine',j['chest'],j['neck'])
    m.bone('neck','chest',j['neck'],j['head']);m.bone('head','neck',j['head'],j['top'])
    for S,f in(('L',V(1,1,1)),('R',V(-1,1,1))):
        g=lambda n:j[n]*f
        m.bone('clav.'+S,'chest',g('sh'),g('ua'));m.bone('uparm.'+S,'clav.'+S,g('ua'),g('el'));m.bone('foarm.'+S,'uparm.'+S,g('el'),g('wr'));m.bone('hand.'+S,'foarm.'+S,g('wr'),g('fi'))
        m.bone('thigh.'+S,'hips',g('th'),g('kn'));m.bone('shin.'+S,'thigh.'+S,g('kn'),g('an'));m.bone('foot.'+S,'shin.'+S,g('an'),g('to'));m.bone('toe.'+S,'foot.'+S,g('to'),g('te'))
    m.j=j;m.s=s;m.wd=wide;return j
def torso(j,s,w,o=0.0,bulk=1.0):
    def f(p):
        q=p/np.array([w*s,s,s])
        d=un(.06,ell(q,(0,.98,-.005),(.15,.12,.115)),ell(q,(0,1.12,.002),(.128,.14,.095)),ell(q,(0,1.32,-.008),(.158*bulk,.17,.115*bulk)),rc(q,(-.145,1.445,-.018),(.145,1.445,-.018),.058*bulk))
        d=un(.03,d,ell(q,(.068,1.355,.068),(.08,.06,.045*bulk)),ell(q,(-.068,1.355,.068),(.08,.06,.045*bulk)),ell(q,(.07,1.36,-.085),(.075,.1,.04)),ell(q,(-.07,1.36,-.085),(.075,.1,.04)))
        d=smin(d,rc(q,(0,1.45,-.02),(0,1.6,-.012),.062,.052),.05)
        return d*s*.95-o
    return f
def hand_sdf(j,s=1.0,o=0.0):
    w=j['wr']
    def f(p):
        q=((p-w)@AR)/s
        d=box(q,(.046,0,0),(.045,.016,.042),.014)
        for z in(.033,.011,-.011,-.032):
            sc=.0112 if z>-.03 else .0098;k=1-abs(z-.005)*2
            a=V(.088*k+.004,.005,z);b=V(.118*k,-.026,z);c=V(.094*k,-.056,z);e=V(.064,-.044,z)
            fd=np.minimum(np.minimum(rc(q,a,b,sc*1.08,sc),rc(q,b,c,sc,sc*.95)),rc(q,c,e,sc*.95,sc*.8));d=smin(d,fd,.006)
        t=np.minimum(rc(q,(.02,-.006,.036),(.06,-.03,.054),.0145,.0118),rc(q,(.06,-.03,.054),(.094,-.052,.038),.0118,.0095))
        d=smin(d,t,.008);d=smin(d,rc(q,(-.03,0,0),(.02,0,0),.027,.026),.02)
        return d*s-o
    return f
GRIP=V(.078,-.026,0)
def head_sdf(j,s=1.0,o=0.0,mask=False):
    c=j['head']+V(0,.112*s,.005*s)
    def f(p):
        q=(p-c)/s;x=np.abs(q[:,0]);q=np.stack([x,q[:,1],q[:,2]],1)
        d=un(.03,ell(q,(0,.036,-.014),(.0735,.079,.094)),ell(q,(0,-.022,.03),(.056,.084,.06)))
        d=un(.018,d,rc(q,(.05,-.045,0),(.018,-.09,.058),.013),ell(q,(0,-.09,.064),(.024,.018,.02)),ell(q,(.043,-.014,.056),(.021,.013,.022)))
        d=smin(d,ell(q,(.028,.0205,.080),(.027,.008,.0125),rot((0,0,1),11)),.012)
        d=smax(d,-ell(q,(.0315,.006,.099),(.019,.0105,.0175)),.01)
        if mask: return smin(d,rc(q,(0,.012,.080),(0,-.030,.094),.005,.007),.022)*s-o
        d=smin(d,rc(q,(0,.014,.083),(0,-.026,.104),.0062,.0105),.011);d=smin(d,ell(q,(.0105,-.031,.092),(.0075,.0065,.0095)),.005)
        lid=np.maximum(np.linalg.norm(q-V(.0315,.005,.0735),axis=1)-.0152,-ell(q,(.032,.0045,.092),(.0140,.0043,.04),rot((0,0,1),9)))
        d=smin(d,lid,.004)
        d=smin(d,ell(q,(.0765,-.002,-.01),(.008,.031,.019),rot((0,1,0),-18)),.006)
        d=smin(d,rc(q,(0,-.18,-.03),(0,-.05,-.022),.062,.056),.025)
        return d*s-o
    return f,c
def cut(f,*planes,k=.004):
    """planes: (point, normal) keep the side opposite to the normal"""
    def g(p):
        d=f(p)
        for a,n in planes: d=smax(d,(p-np.asarray(a,float))@nrm(np.asarray(n,float)),k)
        return d
    return g
def skirt_skin(m,names,angs,top,ln,axis=(0,0),njoint=4):
    """weights for cloth around the hips: blend between neighbouring chains (angle) and their joints (height)"""
    if len(names)==1: names=[names[0]]*2;angs=[angs[0]]*2;single=True
    else: single=False
    angs=np.asarray(angs,float);allb=[f"{n}_{i}" for n in names for i in range(njoint)]
    def fn(v):
        a=np.degrees(np.arctan2(v[:,0]-axis[0],v[:,2]-axis[1]));W=np.zeros((len(v),len(allb)+1))
        d=np.abs((a[:,None]-angs+180)%360-180);o=np.argsort(d,1)[:,:2];r=np.arange(len(v));d0,d1=d[r,o[:,0]],d[r,o[:,1]]
        wa=np.stack([d1,d0],1)/np.maximum(d0+d1,1e-6)[:,None]
        if single: o=np.zeros((len(v),2),int);wa=np.tile([1.,0.],(len(v),1))
        t=np.clip((top-v[:,1])/ln,0,1)*njoint-.5;i0=np.clip(np.floor(t).astype(int),-1,njoint-1);fr=np.clip(t-i0,0,1)
        for k in(0,1):
            for di,wt in((0,1-fr),(1,fr)):
                i=i0+di;hip=i<0;i=np.clip(i,0,njoint-1);np.add.at(W,(r,np.where(hip,len(allb),o[:,k]*njoint+i)),wa[:,k]*wt)
        return (allb[:njoint]+['hips'],np.concatenate([W[:,:njoint],W[:,-1:]],1)) if single else (allb+['hips'],W)
    return fn
def lamellar(m,S,rows,cols,mat,cordmat,skin,th=.004,ref=None,gap=.1,bead=True):
    """rows of small overlapping plates laid over the surface S(u,v), v runs downward"""
    gs=[];cs=[]
    for r in range(rows):
        for c in range(cols):
            u0,u1=(c+gap/2)/cols,(c+1-gap/2)/cols;v0,v1=max(0,(r-.18)/rows),(r+1)/rows
            def T(u,v,u0=u0,u1=u1,v0=v0,v1=v1):
                vv=v0+(v1-v0)*v;uu=(u0+u1)/2+(u1-u0)*(u-.5)*(1-.35*ss(.72,1,v));P=S(uu,vv)
                e=1e-3;n=nrm(np.cross(S(uu+e,vv)-S(uu-e,vv),S(uu,vv+e)-S(uu,vv-e)))
                if ref is not None and ((P-ref)*n).sum()<0:n=-n
                return P+n*(v*th*1.6)[...,None]
            gs.append(shell(T,4,4,th,bulge=th*.9,ref=ref))
            if bead:
                for uu in(.32,.68):
                    P=T(np.array([uu,uu]),np.array([.22,.42]));n=nrm((P[0]-ref)*V(1,0.1,1)) if ref is not None else V(0,0,1)
                    cs.append(tube([P[0]+n*th*1.2,(P[0]+P[1])/2+n*th*2.6,P[1]+n*th*1.4],.0022,4,cap=False))
    g=merge(gs);m.add(g,mat,skin(g[0]) if callable(skin) else skin)
    if cs: g=merge(cs);m.add(g,cordmat,skin(g[0]) if callable(skin) else skin)
def limb_shell(m,a,b,t0,t1,a0,a1,rf,mat,skin,nu=16,nv=6,th=.004,rim=.0025,bulge=0,face=None,mask=0):
    """curved plate around the limb a->b. face: direction of plate centre; rf(t,ang) radius"""
    a=np.asarray(a,float);b=np.asarray(b,float);d=nrm(b-a);L=np.linalg.norm(b-a);x=nrm(np.asarray(face,float)-d*(np.asarray(face,float)@d));y=np.cross(d,x)
    def S(u,v):
        g=np.radians(lerp(a0,a1,u));t=lerp(t0,t1,v);r=rf(t,g);return a+d*(t*L)[...,None]+(np.cos(g)*r)[...,None]*x+(np.sin(g)*r)[...,None]*y
    return m.add(shell(S,nu,nv,th,rim,ref=a+d*L*(t0+t1)/2),mat,skin,mask=mask)

def ray_surface(f,y0,y1,off=0.0,na=72,ny=12,c=(0,0),rmax=.6):
    """returns S(a_deg,v): surface of the solid f seen from the vertical axis, sampled and interpolated"""
    A=np.linspace(-180,180,na+1);Y=np.linspace(y0,y1,ny);R=np.zeros((na+1,ny))
    for k,y in enumerate(Y):
        P,D=surf_loop(f,(c[0],y,c[1]),(0,1,0),(0,0,-1),na+1,off=off,rmax=rmax);R[:,k]=np.linalg.norm(P-V(c[0],y,c[1]),axis=1)
    def S(a,v):
        x=np.clip((np.asarray(a)+180)/360*na,0,na-1e-6);z=np.clip(v,0,1)*(ny-1);z=np.minimum(z,ny-1-1e-6);i=x.astype(int);k=z.astype(int);fx,fz=x-i,z-k
        r=(R[i,k]*(1-fx)+R[i+1,k]*fx)*(1-fz)+(R[i,k+1]*(1-fx)+R[i+1,k+1]*fx)*fz;g=np.radians(a);return np.stack([c[0]+np.sin(g)*r,lerp(y0,y1,v),c[1]+np.cos(g)*r],-1)
    return S
