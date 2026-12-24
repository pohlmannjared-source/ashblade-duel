"""The Ashen Fortress. South (+Z) to north: the field, the gatehouse, the courtyard, the keep.
fortress.glb is what never changes. fort_2 closes the west side for two against two, fort_3 opens the breach and lays out two rings
for three against three, fort_block is the barricade that holds the way to the breach until the gate falls.
Where people can walk is set in scripts/siege.gd; keep the two in step."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from scenery import *
import scenery
def flat(x0,x1,z0,z1,mat,step=.6,bump=.010,y=0,drop=0):
    nx=max(2,int((x1-x0)/step)+1);nz=max(2,int((z1-z0)/step)+1);X,Z=np.meshgrid(np.linspace(x0,x1,nx),np.linspace(z0,z1,nz),indexing='ij');Y=y+bump*np.sin(X*1.3+1)*np.cos(Z*1.1)+bump*.6*np.sin(X*2.9+Z*2.3)
    add((np.stack([X.ravel(),Y.ravel(),Z.ravel()],1),[tuple(q[::-1]) for q in gridfaces(nx,nz)],np.stack([X.ravel(),Z.ravel()],1)),mat)
def wall(a,b,h,th,y0=-.6,mat='stone',bw=1.15,bh=.62,crown=True):
    """courses of stone from a to b (x,z), th thick"""
    a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;yaw=math.degrees(math.atan2(-d[1],d[0]));P=lambda s,y:V(a[0]+d[0]*s,y,a[1]+d[1]*s)
    slab(P(L/2,y0+h/2),(L/2-.05,h/2-.05,th/2-.12),.02,yaw,'rock');n=int(math.ceil(h/bh))
    for r in range(n):
        s=-(r%2)*bw*.5
        while s<L-.02:
            w=bw*rng.uniform(.8,1.2);s0=max(s,0);s1=min(s+w,L)
            if L-s1<.3: s1=L;w=L-s
            if s1-s0>.12: slab(P((s0+s1)/2,y0+(r+.5)*bh),((s1-s0)/2-.012,bh/2-.012,th/2+rng.uniform(-.035,.035)),.035,yaw,mat,jag=.008)
            s+=w
    if crown:
        y=y0+n*bh;slab(P(L/2,y+.09),(L/2,.10,th/2+.16),.04,yaw,mat)
        for k in range(int(L/1.7)):
            for o in((-1,1) if th>1.5 else (0,)):
                if rng.random()<.10: continue
                p=P((k+.5)*L/int(L/1.7),y+.62)+V(-d[1],0,d[0])*o*(th/2-.12);slab(p,(.52,.46,.24),.06,yaw,mat,jag=.02)
def arch(z0,z1,w,h,mat='stone'):
    """a vaulted passage through a wall, centred on x=0"""
    for z in np.arange(z0+.35,z1,.72):
        for i in range(11):
            t=math.pi*i/10;slab(V(math.cos(t)*(w+.28),h+math.sin(t)*(w*.62+.28),z),(.33,.30,.35),.04,0,mat,roll=math.degrees(t)-90 if False else 0,jag=.012)
def stakes(a,b,h=3.2):
    a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);gs=[]
    for s in np.arange(0,L,.36):
        p=a+(b-a)*s/L+rng.normal(size=2)*.04;t=rng.normal(size=2)*.10;H=h*rng.uniform(.85,1.1);c=V(p[0],-.5,p[1]);e=V(p[0]+t[0],H,p[1]+t[1]);gs.append(tube([c,lerp(c,e,.5),lerp(c,e,.92),e],[.17,.16,.14,.02],7))
    add(merge(gs),'wood')
    for y in(.9,2.1): add(tube([V(a[0],y,a[1]),V(b[0],y,b[1])],.09,6),'wood')
def brazier(c,s=1.0,glow='lamp'):
    c=np.asarray(c,float)
    for q in range(3): t=q*2.094;add(tube([c+V(math.sin(t)*.42,0,math.cos(t)*.42)*s,c+V(math.sin(t)*.12,.55,math.cos(t)*.12)*s,c+V(math.sin(t)*.34,1.05,math.cos(t)*.34)*s],.035*s,6),'iron')
    lathe(c,[(.78*s,.06*s),(.82*s,.26*s),(1.0*s,.42*s),(1.16*s,.47*s),(1.17*s,.41*s),(1.02*s,.34*s)],14,'iron');add(dome(c+V(0,.98*s,0),V(0,1,0),.36*s,.55,14,5),glow)
def rubble(c,w,h,n,seed=0):
    for i in range(n):
        a=rng.uniform(0,6.283);r=rng.random()**.6;p=np.asarray(c,float)+V(math.cos(a)*r*w[0],0,math.sin(a)*r*w[1]);s=rng.uniform(.22,.62);slab(p+V(0,h*(1-r)*rng.uniform(.5,1),0),(s,s*rng.uniform(.5,.8),s*rng.uniform(.6,1)),.05,rng.uniform(0,360),'stone',rng.uniform(-35,35),.03,rng.uniform(-35,35))
LAYERS={0:scenery.m,2:Model('Two'),3:Model('Three'),9:Model('Block')}
def on(k): scenery.m=LAYERS[k]
def hills(X,Z): return -.06+.05*np.sin(X*.5+1)*np.cos(Z*.4)*(np.abs(X)>9)+np.where((np.abs(X)>10.5)|(Z>39.5),np.minimum(1.6,.35*np.maximum(np.abs(X)-10.5,Z-39.5)),0)*(Z>16)-np.where(Z<14,.6,0)
def open_hills(X,Z):   # the way round to the breach is level
    k=np.clip(np.minimum(np.minimum(X+22.5,-9-X),np.minimum(Z+7,23.0-Z))/1.5,0,1);return hills(X,Z)*(1-k)-.10*k
if __name__=='__main__':
    # --- the field before the walls
    on(2);land(hills,'ground',half=60,n=110);on(3);land(open_hills,'ground',half=60,n=130);on(0)
    flat(-10.5,10.5,16.0,40,'earth',.7,.022);flat(-1.7,1.7,16.0,39,'floor',.6,.014,.012)
    for s in(1,-1): stakes((s*9.7,21.6),(s*9.7,36.5));stakes((s*9.7,36.5),(s*5.5,39.2),2.6)
    stakes((9.7,17.2),(9.7,21.6));on(2);stakes((-9.7,17.2),(-9.7,21.6));on(0)
    for s in(1,-1):  # the attackers' camp and wrecks along the sides
        for z in(21.5,29.0): brazier(V(s*8.7,0,z),1.05)
        flag(V(s*4.6,-.1,38.6),0 if s>0 else 180);flag(V(s*9.2,-.1,25),90*s)
    for i in range(16):
        s=rng.choice([-1,1]);k=rng.uniform(.5,1.6);x,z=s*rng.uniform(10.8,15),rng.uniform(17,40);on(2 if x<0 and z<25 else 0);rk(V(x,k*.2,z),k,i);on(0)
    for x,z in((-8.6,33.0),(8.7,34.4)):   # spiked barricades
        for k in range(5): p=V(x,0,z+k*.42);add(tube([p+V(-.5,0,0),p+V(.45,1.25,0)],[.07,.02],6),'wood');add(tube([p+V(.5,0,.1),p+V(-.45,1.25,.1)],[.07,.02],6),'wood')
        add(tube([V(x,.62,z-.3),V(x,.62,z+2.0)],.08,6),'wood')
    # --- the front wall and gatehouse
    ZF=14.1
    for s in(1,-1):
        wall((s*2.75,ZF),(s*14.6,ZF),8.4,4.2)
        if s>0: wall((14.6,ZF),(24,ZF),8.4,4.2)
        lathe(V(s*4.9,0,16.0),[(-.6,1.55),(8.6,1.45)],14,'rock');lathe(V(s*4.9,0,16.0),[(8.6,1.50),(8.8,1.9),(9.7,1.95)],14,'stone')
        for r in range(15):   # courses of curved stone
            y=-.3+r*.62;R0=1.78-.018*r;n=9
            for k in range(n):
                a=(k+.5*(r%2))*2*math.pi/n
                if math.cos(a)<-.75: continue
                slab(V(s*4.9+math.sin(a)*(R0-.16),y,16.0+math.cos(a)*(R0-.16)),(R0*math.pi/n-.035,.298,.22+rng.uniform(0,.03)),.05,math.degrees(a),'stone',jag=.012)
        for k in range(7): a=k*2*np.pi/7;slab(V(s*4.9+math.sin(a)*1.72,10.1,16.0+math.cos(a)*1.72),(.42,.45,.20),.05,math.degrees(a),'stone')
        x=s*7.6;slab(V(x,1.35,16.18),(.95,1.55,.10),.05,0,'stone');slab(V(x,1.15,16.27),(.70,1.25,.06),.02,0,'darkwood')  # a sally port
        for y in(.4,1.9): slab(V(x,y,16.34),(.68,.06,.02),.01,0,'iron')
        S=lambda u,v,s=s:np.stack([s*7.6+(u-.5)*1.7,7.6-4.0*v-.18*np.abs(u-.5)*(v>.96),16.55+.05*np.sin(u*8+v*5)],-1);add(shell(S,10,22,.008,ref=V(s*7.6,5,12)),'banner')
        slab(V(s*2.9,1.7,ZF),(.42,2.4,2.2),.05,0,'stone')
    arch(12.0,16.3,2.35,3.3);flat(-2.9,2.9,11.2,16.4,'floor',.6,.012,.006)
    wall((-3.2,ZF),(3.2,ZF),2.5,4.2,5.35,crown=False)
    slab(V(0,8.9,ZF),(4.6,.9,1.9),.05,0,'redwood')
    for x in np.linspace(-4.2,4.2,7): column(V(x,7.9,16.1),2.1,.13)
    for i in range(6): slab(V(-3.5+1.4*i,8.95,16.04),(.55,.62,.03),.01,0,'paper')
    roof(V(0,10.0,ZF),5.6,3.3,1.9,0,lift=.7);slab(V(0,7.35,16.38),(1.35,.38,.10),.03,0,'gilt')
    # --- the courtyard
    flat(-13,13,-12.4,12.4,'floor',.55,.014)
    on(2);ring(4.5,.20,.012,.014,'bronze',90);ring(1.6,.12,.012,.014,'bronze',60)
    for k in range(4): slab(pol(k*90,3.05,.004),(.10,.012,1.25),.01,k*90,'bronze')
    on(3)
    for s in(1,-1):
        c=V(s*6.4,0,0)
        for r,w in((3.4,.18),(1.2,.10)): a=np.linspace(0,2*np.pi,90);add(band(np.stack([np.sin(a)*r+c[0],np.full(90,.012),np.cos(a)*r],1),np.tile(V(0,1,0),(90,1)),w,.014,3,closed=True),'bronze')
        for k in range(4): slab(c+pol(k*90+45,2.3,.004),(.09,.012,.95),.01,k*90+45,'bronze')
    on(0)
    for s in(1,-1):
        for a,b in(((-12.0),(-3.2)),((3.2),(12.0))): wall((s*13.4,a),(s*13.4,b),6.2,1.3)
        if s>0: wall((13.4,-3.2),(13.4,3.2),6.2,1.3)
        for z in(-9.3,9.9): lantern(V(s*10.4,-.05,z),45)
        for z in(-4.2,4.2): flag(V(s*12.2,-.1,z),90*s if s<0 else 270)
    on(2);wall((-14.6,ZF),(-24,ZF),8.4,4.2);wall((-13.4,-3.2),(-13.4,3.2),2.2,1.3,crown=False);rubble(V(-12.9,.1,0),(1.1,3.2),2.3,90)   # the breach, choked with stone
    for z in(-1.6,0,1.5): add(tube([V(-12.2,0,z+.3),V(-13.6,3.2,z-.2)],.11,7),'wood')
    on(3)   # the same breach cleared, and the way round to it from the field
    flat(-21.5,-9.0,16.0,22.2,'earth',.7,.03,-.012);flat(-21.5,-13.9,-6.4,16.6,'earth',.7,.03,-.012);flat(-14.4,-12.4,-3.4,3.4,'floor',.5,.03,.004)
    wall((-20.2,ZF),(-24,ZF),7.2,4.2)
    for s in(1,-1):   # torn edges, stepping down towards the gap
        for h,a,b in((1.9,2.55,3.2),): wall((-13.4,s*a),(-13.4,s*b),h,1.3,crown=False)
        rubble(V(-14.2,.05,s*3.35),(1.0,.55),.75,16);rubble(V(-12.6,.05,s*3.4),(.55,.5),.5,9)
    wall((-14.6,ZF),(-15.0,ZF),5.4,4.0,crown=False);wall((-19.8,ZF),(-20.2,ZF),4.6,4.0,crown=False)
    for z in(12.6,15.6): rubble(V(-14.75,.05,z),(.35,1.0),.9,14);rubble(V(-20.0,.05,z),(.35,1.0),.8,14)
    for x0,z0,h in((-15.1,13.2,1.0),(-19.7,15.0,.8)): add(tube([V(x0,0,z0),V(x0-.2,3.1,z0-1.1)],.12,7),'wood')
    stakes((-20.6,-5.6),(-20.6,12.0));stakes((-20.6,16.4),(-20.6,21.6));stakes((-20.6,21.6),(-9.7,21.6));stakes((-20.6,-5.6),(-14.2,-5.6))
    brazier(V(-19.7,0,7.0),1.05);brazier(V(-19.7,0,-4.6),1.05);flag(V(-20.1,-.1,2.0),-90);flag(V(-20.1,-.1,19.0),-90)
    for i,(x,z,k) in enumerate(((-23,3,1.8),(-23.5,-4,1.4),(-24,10,2.0),(-22.6,24,1.5),(-15.5,24.2,1.3),(-17,-8,1.7))): rk(V(x,k*.2,z),k,40+i)
    for z in(5.6,8.2): slab(V(-14.45,.42,z),(.34,.42,.55),.03,rng.uniform(-9,9),'wood')
    on(9)   # spikes across the way round
    for k in range(9): z=.25+k*.45;add(tube([V(-.55,0,z),V(.55,1.75,z+.05)],[.09,.02],6),'wood');add(tube([V(.55,0,z+.2),V(-.55,1.75,z+.15)],[.09,.02],6),'wood')
    for y in(.55,.95): add(tube([V(0,y,-.1),V(0,y,4.3)],.10,7),'wood')
    on(0)
    slab(V(12.62,2.6,0),(.12,2.6,1.9),.03,0,'darkwood')   # a drawbridge, hauled up
    for z in(-1.6,1.6): chain([V(12.5,y,z) for y in np.linspace(5.2,6.6,10)],.05)
    for y in(.8,2.6,4.4): slab(V(12.48,y,0),(.03,.08,1.9),.01,0,'iron')
    for x,z in((11.4,7.6),(-11.4,7.4),(11.4,-6.9)):   # stores
        for q in range(3): lathe(V(x+.75*(q%2)-.3,0,z+.7*(q//2)),[(0,.28),(.1,.31),(.45,.36),(.8,.31),(.9,.28),(.9,.02)],12,'wood')
    # --- the keep
    ZK=-14.0
    for s in(1,-1):
        wall((s*2.45,ZK),(s*14,ZK),5.6,4.0,crown=False);slab(V(s*2.55,1.6,ZK),(.36,2.3,2.1),.05,0,'redwood')
        for x in(3.4,6.2,9.0,11.8): column(V(s*x,0,-11.4),5.2,.24)
        for x in(4.8,7.6,10.4):
            slab(V(s*x,2.9,-11.9),(1.02,1.2,.03),.01,0,'paper')
            for k in range(5): slab(V(s*x-.8+.4*k,2.9,-11.86),(.028,1.2,.03),.005,0,'redwood')
            for k in range(6): slab(V(s*x,1.9+.4*k,-11.86),(1.02,.024,.03),.005,0,'redwood')
    slab(V(0,4.55,ZK),(2.6,.55,2.1),.04,0,'redwood');slab(V(0,4.6,-11.8),(1.5,.36,.08),.02,0,'gilt');flat(-2.6,2.6,-17,-11.4,'floor',.6,.012,.006)
    slab(V(0,5.35,-11.4),(13,.17,.17),.03,0,'redwood')
    roof(V(0,5.5,-14.2),14.4,3.6,1.7,0,lift=.9)
    HZ=-26.4   # the hall behind it
    flat(-8.6,8.6,-37.4,-16.0,'floor',.6,.008);flat(-1.5,1.5,-34.2,-16.4,'banner',.5,.004,.016)
    for s in(1,-1):
        wall((s*9.0,-37),(s*9.0,-16),6.4,1.0,crown=False)
        for z in(-20,-25,-30): column(V(s*5.4,0,z),6.4,.34);slab(V(s*5.4,.12,z),(.55,.14,.55),.05)
        for z in(-18,-22.5,-27.5,-32.5):
            slab(V(s*8.42,3.3,z),(.03,1.3,1.1),.01,0,'paper')
            for k in range(5): slab(V(s*8.37,3.3,z-.88+.44*k),(.03,1.3,.03),.005,0,'redwood')
            for k in range(6): slab(V(s*8.37,2.2+.44*k,z),(.03,.024,1.1),.005,0,'redwood')
        for z in(-22.5,-27.5): brazier(V(s*7.2,0,z),.95)
        for z in(-20,-25,-30): S=lambda u,v,z=z,s=s:np.stack([s*(5.4-.42)+0*u+.03*np.sin(v*6+u*5),5.6-2.8*v,z+(u-.5)*.7],-1);add(shell(S,6,16,.008,ref=V(s*9,4,z)),'banner')
    wall((-9.4,-37.4),(9.4,-37.4),6.4,1.0,crown=False)
    for z in(-17.5,-20,-22.5,-25,-27.5,-30,-32.5,-35): slab(V(0,6.15,z),(8.8,.20,.17),.03,0,'redwood')
    for x in(-5.4,0,5.4): slab(V(x,6.45,HZ),(.16,.16,10.6),.03,0,'redwood')
    slab(V(0,6.85,HZ),(9.4,.12,11.0),.02,0,'darkwood')
    slab(V(0,.16,-35.6),(3.4,.20,1.4),.05);slab(V(0,.95,-36.3),(.95,.65,.45),.05,0,'darkwood');slab(V(0,2.3,-36.6),(1.0,1.5,.12),.05,0,'redwood')   # the seat of the keep
    for s in(1,-1): slab(V(s*.95,1.35,-36.0),(.12,.45,.55),.03,0,'gilt');brazier(V(s*2.6,.36,-35.6),.9)
    ring_=[V(math.sin(a)*1.0,3.0+math.cos(a)*1.0,-36.42) for a in np.linspace(0,6.283,24)];add(tube(ring_,.07,7,cap=False),'gilt')
    roof(V(0,7.0,HZ),10.8,0.1+11.6,3.4,90 if False else 0,lift=.8);slab(V(0,9.6,HZ),(6.0,1.1,3.6),.05,0,'redwood');roof(V(0,10.6,HZ),7.6,4.8,2.6,0,lift=1.0)
    # --- beyond the walls
    for i in range(18):
        a=i/18*360+rng.uniform(-7,7);crag(pol(a,rng.uniform(85,135),-26),rng.uniform(18,30),rng.uniform(34,78))
    for k,n in((0,'fortress'),(2,'fort_2'),(3,'fort_3'),(9,'fort_block')): on(k);done(n,1.4)
