import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/')
m=Model('Arena')
def add(g,mat): m.add(g,mat,'r')
def slab(c,h,b=.03,yaw=0,mat='stone',tilt=0,jag=0):
    """bevelled block"""
    c=np.asarray(c,float);hx,hy,hz=h;v=[]
    for y,i in((-hy,0),(hy-b,0),(hy,b)):
        for sx,sz in((-1,-1),(1,-1),(1,1),(-1,1)): v.append((sx*(hx-i),y,sz*(hz-i)))
    v=np.array(v)+rng.normal(size=(12,3))*jag;R=rot((0,1,0),yaw)@rot((1,0,0),tilt);F=[]
    for r in(0,4):
        for i in range(4): F.append((r+i,r+(i+1)%4,r+4+(i+1)%4,r+4+i)[::-1])
    F.append((8,9,10,11)[::-1]);F.append((0,1,2,3));add((v@R.T+c,F),mat)
def pol(a,r,y=0): t=math.radians(a);return V(math.sin(t)*r,y,math.cos(t)*r)
# floor disc: polar grid with gentle unevenness and sunken ring grooves
nr,na=70,180;R=np.concatenate([np.linspace(.0,11.6,nr-1),[11.75]]);v=[];uv=[]
for i,r in enumerate(R):
    a=np.linspace(0,2*np.pi,na,endpoint=False);x=np.sin(a)*r;z=np.cos(a)*r;y=.012*np.sin(x*.9+1)*np.cos(z*1.1)*(r<11);y=y-.05*np.exp(-((r-8.9)/.10)**2)-.05*np.exp(-((r-3.2)/.08)**2)
    if i==nr-1:y=y-.35
    v.append(np.stack([x,y,z],1));uv.append(np.stack([x,z],1))
v=np.concatenate(v);uv=np.concatenate(uv);F=[]
for i in range(nr-1):
    for j in range(na): a=i*na+j;b=i*na+(j+1)%na;F.append((a,a+na,b+na,b))
add((v,F,uv),'floor')
# inlaid ring + eight trigram-like bars
for r0,r1 in((3.45,3.62),(8.45,8.65)):
    a=np.linspace(0,2*np.pi,160);P=np.stack([np.sin(a)*(r0+r1)/2,np.full(160,.012),np.cos(a)*(r0+r1)/2],1);add(band(P,np.tile(V(0,1,0),(160,1)),r1-r0,.014,3,closed=True),'bronze')
for k in range(8):
    for i in range(3):
        c=pol(k*45,5.6+i*.42,.008);w=.62-.0*i
        parts=[(0,w)] if (k>>i)&1 else [(-w*.58,w*.42),(w*.58,w*.42)]
        for off,hw in parts: t=math.radians(k*45);d=V(math.cos(t),0,-math.sin(t));slab(c+d*off,(hw,.012,.10),.01,k*45,'bronze')
# lower ground ring and steps
for i in range(4):
    a=np.linspace(0,2*np.pi,120);r=12.2+i*.45;P=np.stack([np.sin(a)*r,np.full(120,-.14-.16*i),np.cos(a)*r],1);add(band(P,np.tile(V(0,1,0),(120,1)),.62,.10,3,closed=True),'stone')
n=100;gx=np.linspace(-46,46,n);X,Zz=np.meshgrid(gx,gx,indexing='ij');r=np.hypot(X,Zz);h=-.72+.35*np.sin(X*.23+1)*np.cos(Zz*.19)+.12*np.sin(X*.9)*np.sin(Zz*.8+1)-np.maximum(r-22,0)**1.35*.35;h=np.where(r<14.5,np.minimum(h,-.70),h)
v=np.stack([X.ravel(),h.ravel(),Zz.ravel()],1);add((v,[tuple(q[::-1]) for q in gridfaces(n,n)],np.stack([X.ravel(),Zz.ravel()],1)),'ground')
gy=lambda x,z:-.72+.35*math.sin(x*.23+1)*math.cos(z*.19)+.12*math.sin(x*.9)*math.sin(z*.8+1)-max(math.hypot(x,z)-22,0)**1.35*.35
# balustrade with gaps at N and S
for k in range(40):
    a=k*9+4.5
    if min(abs((a-0+180)%360-180),abs((a-180+180)%360-180))<17: continue
    c=pol(a,12.05);slab(c+V(0,.28,0),(.13,.62,.13),.03,a,'stone',jag=.006);add(dome(c+V(0,.90,0),V(0,1,0),.15,1.25,10,5),'stone')
    a2=a+9
    if min(abs((a2+180)%360-180),abs((a2)%360-180))<17: continue
    c=pol(a+4.5,12.02)
    if rng.random()<.14: slab(c+V(0,-.02,.0),(.7,.10,.09),.02,a+4.5+rng.uniform(-20,20),'stone',rng.uniform(-10,10),.02);continue
    slab(c+V(0,.62,0),(.80,.06,.085),.02,a+4.5,'stone',jag=.006);slab(c+V(0,.16,0),(.80,.055,.075),.02,a+4.5,'stone')
    for o in(-.5,-.17,.17,.5): t=math.radians(a+4.5);slab(c+V(math.cos(t),0,-math.sin(t))*o+V(0,.38,0),(.055,.18,.045),.015,a+4.5,'stone')
# stone lanterns / braziers
LT=[]
for a in(45,135,225,315):
    c=pol(a,13.6,-.6);slab(c+V(0,.1,0),(.62,.22,.62),.05,a);slab(c+V(0,.5,0),(.40,.20,.40),.05,a);prof=[(.0,.30),(.1,.22),(.7,.17),(1.2,.20),(1.3,.36),(1.42,.42),(1.45,.30)]
    v=np.concatenate([np.stack([np.sin(np.linspace(0,6.283,8,endpoint=False)+.39)*r,np.full(8,y),np.cos(np.linspace(0,6.283,8,endpoint=False)+.39)*r],1) for y,r in prof])+c+V(0,.7,0);v=v.reshape(7,8,3).transpose(1,0,2).reshape(-1,3);add((v,[tuple(q) for q in gridfaces(8,7,True)]),'stone')
    for q in range(4): t=math.radians(a+45+90*q);slab(c+V(math.sin(t)*.30,2.38,math.cos(t)*.30),(.05,.27,.05),.01,a+45)
    add(dome(c+V(0,2.16,0),V(0,1,0),.22,1.7,12,6),'lamp');LT.append(c+V(0,2.4,0))
    rf=[]
    for i,(y,r) in enumerate(((2.64,.66),(2.70,.62),(2.86,.34),(3.02,.16),(3.12,.10),(3.2,.12),(3.32,.02))): rf.append(np.stack([np.sin(np.linspace(0,6.283,8,endpoint=False)+.39)*r,np.full(8,y)+(.07*(np.arange(8)%2) if i<2 else 0),np.cos(np.linspace(0,6.283,8,endpoint=False)+.39)*r],1)+c)
    v=np.array(rf).transpose(1,0,2).reshape(-1,3);add((v,[tuple(q) for q in gridfaces(8,7,True)]),'roof');add((np.array(rf[0]),[tuple(range(8))[::-1]]),'stone')
def column(c,h,r,mat='redwood'):
    y=np.array([0,.12,.16,.3,h-.2,h]);rr=np.array([1.5,1.5,1.25,1,.94,.9])*r;add(tube(np.stack([np.full(6,c[0]),c[1]+y,np.full(6,c[2])],1),rr,16,up=V(1,0,0)),mat)
def roof(c,w,d,h,yaw=0,over=.35,tiles=True,lift=.5):
    """curved hip-and-gable style roof with real tile ridges"""
    R=rot((0,1,0),yaw);c=np.asarray(c,float)
    for s in(1,-1):
        def S(u,v,s=s):
            x=(u-.5)*2*w*(.86+.14*v);z=s*d*v;y=h*np.maximum(1-v,0)**1.55+lift*np.abs((u-.5)*2)**4*np.maximum(v,0)**1.6;return np.stack([x,y,z],-1)@R.T+c
        add(shell(S,26,9,.10,ref=c-V(0,2,0)),'roof')
        if tiles:
            N=int(w*2/.26);gs=[]
            for i in range(N+1): P=S(np.full(9,i/N),np.linspace(0,1.0,9))+V(0,.09,0);gs.append(tube(P,.055,6));gs.append(dome(P[-1],(R@V(0,0,s)),.075,.4,8,2))
            add(merge(gs),'roof')
        P=S(np.linspace(0,1,26),np.full(26,1.0))-V(0,.10,0);add(tube(P,.07,6),'redwood')
        # rafters
        for i in range(int(w*2/.42)): P=S(np.full(3,(i+.5)/int(w*2/.42)),np.linspace(.62,.97,3))-V(0,.17,0);add(tube(P,.045,5),'redwood')
    P=np.stack([np.linspace(-w*.86,w*.86,20),h+.12+.28*np.abs(np.linspace(-1,1,20))**3,np.zeros(20)],1)@R.T+c;add(tube(P,.14,8),'roof')
    for s in(1,-1): e=P[0 if s<0 else -1];add(tube(spline([e,e+R@V(s*.18,.25,0),e+R@V(s*.05,.55,0),e+R@V(-s*.18,.62,0)],10),np.linspace(.15,.03,10),8),'roof')
def bracket(c,yaw):
    for i in range(3): t=math.radians(yaw);slab(c+V(0,.11*i,0),(.16+.15*i,.05,.10),.01,yaw,'redwood');slab(c+V(0,.11*i,0),(.10,.05,.16+.13*i),.01,yaw,'redwood')
# great gate (behind default spawn: +Z = south) and main hall (-Z)
G=V(0,-.72,15.6)
for x in(-4.6,-2.1,2.1,4.6):
    h=5.6 if abs(x)<3 else 4.4;column(G+V(x,.45,0),h,.24);slab(G+V(x,.22,0),(.48,.30,.62),.06)
for y,w in((4.75,2.5),(5.45,2.6)): slab(G+V(0,y,0),(w,.16,.16),.03,0,'redwood')
for s in(1,-1):
    for y in(3.7,4.35): slab(G+V(s*3.35,y,0),(1.45,.13,.13),.03,0,'redwood')
    roof(G+V(s*3.5,5.0,0),1.75,1.1,.75,0,lift=.35)
slab(G+V(0,5.1,0),(1.1,.22,.09),.02,0,'gilt')
for x in(-2.1,-.7,.7,2.1): bracket(G+V(x,5.75,0),0)
roof(G+V(0,6.15,0),3.2,1.45,1.05,0,lift=.5)
H=V(0,-.72,-21)
slab(H+V(0,.45,0),(9.5,.55,5.2),.08)
for i in range(5): slab(H+V(0,.12+.0*i-.02+.2*(4-i)*.0+.2*i,6.6-.32*i),(2.6,.12,.36),.03)
for x in np.linspace(-7.8,7.8,7):
    column(H+V(x,1.0,4.2),4.6,.27);bracket(H+V(x,5.7,4.2),0)
slab(H+V(0,5.45,4.2),(8.3,.18,.18),.03,0,'redwood');slab(H+V(0,3.3,1.9),(8.2,2.3,.12),.03,0,'wood')
for i in range(6):   # lattice doors, lit from inside
    x=-6.5+2.6*i;slab(H+V(x,3.0,2.05),(.98,1.7,.03),.01,0,'paper')
    for k in range(5): slab(H+V(x-.8+.4*k,3.0,2.10),(.028,1.7,.03),.005,0,'redwood')
    for k in range(8): slab(H+V(x,1.45+.44*k,2.10),(.98,.024,.03),.005,0,'redwood')
roof(H+V(0,6.1,0),10.2,6.0,3.0,0,lift=1.0);roof(H+V(0,9.0,0),6.4,3.2,2.2,0,lift=.8)
slab(H+V(0,9.2,0),(4.8,.9,1.6),.05,0,'redwood')
# banner poles
def flag(c,yaw):
    column(c,5.2,.06,'redwood');R=rot((0,1,0),yaw);S=lambda u,v:np.stack([.08+.75*u,5.0-3.4*v-.12*np.sin(u*9)*(v>.97),.06*np.sin(u*4+v*7)*(.3+u)],-1)@R.T+c;add(shell(S,10,26,.006,ref=c-R@V(0,0,3)),'banner');add(tube([c+V(0,5.05,0),c+R@V(.9,5.05,0)],.03,6),'redwood')
for a in(62,118,242,298): flag(pol(a,13.5,-.7),a+90)
# hanging lanterns on gate and hall
for p in [G+V(x,4.1,.0) for x in(-1.2,1.2)]+[H+V(x,4.9,4.6) for x in(-5.2,-2.6,2.6,5.2)]:
    add(tube([p+V(0,.55,0),p+V(0,.3,0)],.012,5),'redwood');add(tube([p+V(0,y,0) for y in(.3,.27,.15,0,-.15,-.27,-.3)],[.10,.17,.25,.28,.25,.17,.10],14),'lamp_red');add(tube([p+V(0,.33,0),p+V(0,.27,0)],.12,10),'gilt');add(tube([p+V(0,-.27,0),p+V(0,-.33,0)],.12,10),'gilt');add(merge([tube([p+V(math.cos(t)*.03,-.33,math.sin(t)*.03),p+V(math.cos(t)*.04,-.62,math.sin(t)*.04)],[.008,.004],4) for t in np.linspace(0,6.28,9)]),'banner')
# rocks
def rk(c,s,seed):
    c=np.asarray(c,float);f=lambda p:(ell((p-c)/s,(0,0,0),(1,.8,.85))-.16*wob(p/s,3.2,seed)-.05*wob(p/s,9,seed+1))*s*.6;v,q=sdf_mesh(f,c-V(1,1,1)*s*1.4,c+V(1,1,1)*s*1.4,s*.13,2);add((v,q),'rock')
for i in range(26):
    a=rng.uniform(0,360);r=rng.uniform(15.2,24)
    if min(abs((a+180)%360-180),abs(a-180))<24: continue
    p=pol(a,r);s=rng.uniform(.4,1.6);rk(V(p[0],gy(p[0],p[2])+s*.15,p[2]),s,i)
# distant peaks
for i in range(17):
    a=i/17*360+rng.uniform(-7,7);r=rng.uniform(75,135);w=rng.uniform(13,26);h=rng.uniform(42,95)*(.75 if abs((a-180+180)%360-180)>150 else 1);c=pol(a,r,-34);nn,mm=28,20;V_=[]
    ph=rng.uniform(0,6.28,4)
    for t in np.linspace(0,1,mm):
        g=np.linspace(0,6.283,nn,endpoint=False);rr=w*(1-t**1.35)**.72*(1+.25*np.sin(g*2+ph[0]+t*3)+.13*np.sin(g*5+ph[1]-t*5)+.07*np.sin(g*11+ph[2]+t*17))+.3;V_.append(np.stack([np.sin(g)*rr,np.full(nn,h*t)+1.6*np.sin(g*7+t*9),np.cos(g)*rr],1)+c)
    v=np.array(V_).transpose(1,0,2).reshape(-1,3);uv=np.stack([np.repeat(np.linspace(0,60,nn),mm),np.tile(np.linspace(0,h,mm),nn)],1)*.12;add((v,[tuple(q) for q in gridfaces(nn,mm,True)],uv),'peak')
# gnarled maples
lv=[];
def branch(p,d,L,r,dep):
    n=7;P=[p];
    for i in range(n-1): d=nrm(d+rng.normal(size=3)*.20+V(0,.05 if dep<2 else -.03,0));P.append(P[-1]+d*L/(n-1))
    P=np.array(P);add(tube(spline(P,12 if dep<2 else 7),np.linspace(r,r*.58,12 if dep<2 else 7),9 if dep<2 else 5),'bark')
    if dep>=2:
        for q in P[2:]:
            for _ in range(9): lv.append(q+rng.normal(size=3)*V(.42,.24,.42))
    if dep<3:
        for k in range(3 if dep else 4): i=n-1 if k==0 else rng.integers(3,n);branch(P[i],nrm(d+rng.normal(size=3)*.75+V(0,.12,0)),L*rng.uniform(.58,.78),r*.55,dep+1)
for a,r in((38,16.6),(148,17.0),(212,16.2),(322,17.4)): p=pol(a,r);branch(V(p[0],gy(p[0],p[2])-.2,p[2]),nrm(V(-p[0]*.02,1,-p[2]*.02)),2.6,.30,0)
lv=np.array(lv);n=len(lv);v=[];F=[];uv=[]
for i,c in enumerate(lv):
    x=nrm(rng.normal(size=3)*V(1,.45,1));y=nrm(np.cross(x,rng.normal(size=3)));s=rng.uniform(.10,.17)
    v+=[c-x*s-y*s,c+x*s-y*s,c+x*s+y*s,c-x*s+y*s];F.append((4*i,4*i+1,4*i+2,4*i+3));uv+=[(0,0),(1,0),(1,1),(0,1)]
add((np.array(v),F,np.array(uv,float)),'leaf')
print('leaves',n,'lamps',[x.round(2).tolist() for x in LT]);export(m,A+'arena.glb',ao_dist=1.6,skinned=False)
