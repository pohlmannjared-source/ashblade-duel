"""Shared pieces for the maps. A map script does `from scenery import *`, adds parts, then calls done(name).
Every map keeps the same flat fighting circle (radius 11.6 m, floor at 0) and puts nothing solid inside 12 m."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/')
m=Model('Arena')
def add(g,mat): m.add(g,mat,'r')
def done(name,ao=1.6): export(m,A+name+'.glb',ao_dist=ao,skinned=False)
def pol(a,r,y=0): t=math.radians(a);return V(math.sin(t)*r,y,math.cos(t)*r)
def adiff(a,b): return abs((a-b+180)%360-180)
def slab(c,h,b=.03,yaw=0,mat='stone',tilt=0,jag=0,roll=0):
    """bevelled block"""
    c=np.asarray(c,float);hx,hy,hz=h;v=[]
    for y,i in((-hy,0),(hy-b,0),(hy,b)):
        for sx,sz in((-1,-1),(1,-1),(1,1),(-1,1)): v.append((sx*(hx-i),y,sz*(hz-i)))
    v=np.array(v)+rng.normal(size=(12,3))*jag;R=rot((0,1,0),yaw)@rot((1,0,0),tilt)@rot((0,0,1),roll);F=[]
    for r in(0,4):
        for i in range(4): F.append((r+i,r+(i+1)%4,r+4+(i+1)%4,r+4+i)[::-1])
    F.append((8,9,10,11)[::-1]);F.append((0,1,2,3));add((v@R.T+c,F),mat)
def disc(R0,mat,bump=.012,grooves=(),edge=.35,nr=60,na=160):
    R=np.concatenate([np.linspace(0,R0-.15,nr-1),[R0]]);v=[];uv=[];F=[]
    for i,r in enumerate(R):
        a=np.linspace(0,2*np.pi,na,endpoint=False);x=np.sin(a)*r;z=np.cos(a)*r;y=bump*np.sin(x*.9+1)*np.cos(z*1.1)+bump*.5*np.sin(x*2.3+z*1.7)
        for g in grooves: y=y-.05*np.exp(-((r-g)/.09)**2)
        if i==nr-1:y=y-edge
        v.append(np.stack([x,y,z],1));uv.append(np.stack([x,z],1))
    for i in range(nr-1):
        for j in range(na): a=i*na+j;b=i*na+(j+1)%na;F.append((a,a+na,b+na,b))
    add((np.concatenate(v),F,np.concatenate(uv)),mat)
def ring(r,w,y,th,mat,n=140):
    a=np.linspace(0,2*np.pi,n);add(band(np.stack([np.sin(a)*r,np.full(n,y),np.cos(a)*r],1),np.tile(V(0,1,0),(n,1)),w,th,3,closed=True),mat)
def land(h,mat,half=46,n=100):
    """ground from a height function h(x,z)"""
    g=np.linspace(-half,half,n);X,Z=np.meshgrid(g,g,indexing='ij');add((np.stack([X.ravel(),h(X,Z).ravel(),Z.ravel()],1),[tuple(q[::-1]) for q in gridfaces(n,n)],np.stack([X.ravel(),Z.ravel()],1)),mat)
def lathe(c,prof,n=16,mat='stone',a0=0.0):
    a=np.linspace(0,2*np.pi,n,endpoint=False)+a0;k=len(prof);v=np.concatenate([np.stack([np.sin(a)*r,np.full(n,y),np.cos(a)*r],1) for y,r in prof])+np.asarray(c,float)
    v=v.reshape(k,n,3).transpose(1,0,2).reshape(-1,3);L=np.array([y for y,_ in prof]);uv=np.stack([np.repeat(a*max(r for _,r in prof),k),np.tile(L,n)],1);add((v,[tuple(q) for q in gridfaces(n,k,True)],uv),mat)
def column(c,h,r,mat='redwood',n=16):
    y=np.array([0,.12,.16,.3,h-.2,h]);rr=np.array([1.5,1.5,1.25,1,.94,.9])*r;add(tube(np.stack([np.full(6,c[0]),c[1]+y,np.full(6,c[2])],1),rr,n,up=V(1,0,0)),mat)
def roof(c,w,d,h,yaw=0,lift=.5,mat='roof',beam='redwood',cap=None):
    """curved roof with tile ridges. cap: a second material lying on top, such as snow"""
    R=rot((0,1,0),yaw);c=np.asarray(c,float)
    for s in(1,-1):
        def S(u,v,s=s):
            x=(u-.5)*2*w*(.86+.14*v);z=s*d*v;y=h*np.maximum(1-v,0)**1.55+lift*np.abs((u-.5)*2)**4*np.maximum(v,0)**1.6;return np.stack([x,y,z],-1)@R.T+c
        add(shell(S,26,9,.10,ref=c-V(0,2,0)),mat);N=int(w*2/.26);gs=[]
        for i in range(N+1): P=S(np.full(9,i/N),np.linspace(0,1.0,9))+V(0,.09,0);gs.append(tube(P,.055,6));gs.append(dome(P[-1],(R@V(0,0,s)),.075,.4,8,2))
        add(merge(gs),mat)
        if cap: C=lambda u,v:S(u,v*.93)+V(0,1,0)*(.10+.13*np.sin(np.pi*np.clip(u,0,1))**.3*(1-.5*v)+.025*np.sin(u*37)*np.cos(v*9))[...,None];add(shell(C,30,10,.07,ref=c-V(0,2,0)),cap)
        P=S(np.linspace(0,1,26),np.full(26,1.0))-V(0,.10,0);add(tube(P,.07,6),beam)
        for i in range(int(w*2/.42)): P=S(np.full(3,(i+.5)/int(w*2/.42)),np.linspace(.62,.97,3))-V(0,.17,0);add(tube(P,.045,5),beam)
    P=np.stack([np.linspace(-w*.86,w*.86,20),h+.12+.28*np.abs(np.linspace(-1,1,20))**3,np.zeros(20)],1)@R.T+c;add(tube(P,.14,8),mat)
    for s in(1,-1): e=P[0 if s<0 else -1];add(tube(spline([e,e+R@V(s*.18,.25,0),e+R@V(s*.05,.55,0),e+R@V(-s*.18,.62,0)],10),np.linspace(.15,.03,10),8),mat)
def rk(c,s,seed,mat='rock',sq=(1,.8,.85),res=.13):
    c=np.asarray(c,float);f=lambda p:(ell((p-c)/s,(0,0,0),sq)-.16*wob(p/s,3.2,seed)-.05*wob(p/s,9,seed+1))*s*.6;e=np.array(sq)*s*1.45+.1;v,q=sdf_mesh(f,c-e,c+e,s*res,2);add((v,q),mat)
def peak(c,w,h,mat='peak',nn=28,mm=20):
    V_=[];ph=rng.uniform(0,6.28,4)
    for t in np.linspace(0,1,mm):
        g=np.linspace(0,6.283,nn,endpoint=False);rr=w*(1-t**1.35)**.72*(1+.25*np.sin(g*2+ph[0]+t*3)+.13*np.sin(g*5+ph[1]-t*5)+.07*np.sin(g*11+ph[2]+t*17))+.3;V_.append(np.stack([np.sin(g)*rr,np.full(nn,h*t)+1.6*np.sin(g*7+t*9),np.cos(g)*rr],1)+c)
    uv=np.stack([np.repeat(np.linspace(0,60,nn),mm),np.tile(np.linspace(0,h,mm),nn)],1)*.12;add((np.array(V_).transpose(1,0,2).reshape(-1,3),[tuple(q) for q in gridfaces(nn,mm,True)],uv),mat)
def crag(c,w,h,mat='peak',nn=52,mm=30):
    """a sharp mountain: ridges running down from an off-centre top"""
    V_=[];k=rng.integers(4,7);ra=np.sort(rng.uniform(0,6.283,k));rl=rng.uniform(.25,.65,k);off=rng.normal(size=2)*w*.18;ph=rng.uniform(0,6.28,5);g=np.linspace(0,6.283,nn,endpoint=False)
    for t in np.linspace(0,1,mm):
        tw=g+.35*np.sin(t*4+ph[3]);rd=sum(l*np.exp(-((np.angle(np.exp(1j*(tw-a)))/.30)**2)) for a,l in zip(ra,rl));rr=w*(1-t)**.92*(.62+rd+.10*np.sin(g*9+ph[0]+t*11)+.06*np.sin(g*17+ph[1]-t*23)+.04*np.sin(g*29+t*41))+.15
        y=h*t+h*.028*np.sin(g*7+t*19+ph[2])+h*.018*np.sin(g*15-t*31);V_.append(np.stack([np.sin(g)*rr+off[0]*t,y,np.cos(g)*rr+off[1]*t],1)+c)
    uv=np.stack([np.repeat(np.linspace(0,60,nn),mm),np.tile(np.linspace(0,h,mm),nn)],1)*.12;add((np.array(V_).transpose(1,0,2).reshape(-1,3),[tuple(q) for q in gridfaces(nn,mm,True)],uv),mat)
def cards(P,X,Y,mat):
    """flat textured quads: centres P, half axes X and Y"""
    P,X,Y=(np.asarray(q,float) for q in(P,X,Y));n=len(P);v=np.stack([P-X-Y,P+X-Y,P+X+Y,P-X+Y],1).reshape(-1,3);add((v,[(4*i,4*i+1,4*i+2,4*i+3) for i in range(n)],np.tile(np.array([(0,0),(1,0),(1,1),(0,1)],float),(n,1))),mat)
def lantern(c,yaw,glow='lamp',cap=None):
    """standing stone lantern, light about 2.4 above c"""
    c=np.asarray(c,float);slab(c+V(0,.1,0),(.62,.22,.62),.05,yaw);slab(c+V(0,.5,0),(.40,.20,.40),.05,yaw);lathe(c+V(0,.7,0),[(.0,.30),(.1,.22),(.7,.17),(1.2,.20),(1.3,.36),(1.42,.42),(1.45,.30)],8,'stone',.39)
    for q in range(4): t=math.radians(yaw+45+90*q);slab(c+V(math.sin(t)*.30,2.38,math.cos(t)*.30),(.05,.27,.05),.01,yaw+45)
    add(dome(c+V(0,2.16,0),V(0,1,0),.22,1.7,12,6),glow);lathe(c,[(2.60,.02),(2.62,.66),(2.70,.62),(2.86,.34),(3.02,.16),(3.12,.10),(3.2,.12),(3.32,.02)],8,'stone',.39)
    if cap: lathe(c,[(2.70,.64),(2.80,.60),(2.98,.34),(3.13,.16),(3.2,.02)],12,cap)
def flag(c,yaw,mat='banner',h=5.2,pole='redwood'):
    column(c,h,.06,pole);R=rot((0,1,0),yaw);S=lambda u,v:np.stack([.08+.75*u,h-.2-3.4*v-.12*np.sin(u*9)*(v>.97),.06*np.sin(u*4+v*7)*(.3+u)],-1)@R.T+c;add(shell(S,10,26,.006,ref=c-R@V(0,0,3)),mat);add(tube([c+V(0,h-.15,0),c+R@V(.9,h-.15,0)],.03,6),pole)
def chain(P,r,mat='iron'):
    """links along the points P"""
    P=np.asarray(P,float);T=nrm(np.gradient(P,axis=0));gs=[]
    for i,(p,t) in enumerate(zip(P,T)):
        x=nrm(np.cross(t,V(.3,.1,.95)));y=np.cross(t,x);s=x if i%2 else y;a=np.linspace(0,2*np.pi,13);gs.append(tube(p+t*np.cos(a)[:,None]*r*1.9+s*np.sin(a)[:,None]*r,r*.30,6,cap=False))
    add(merge(gs),mat)
