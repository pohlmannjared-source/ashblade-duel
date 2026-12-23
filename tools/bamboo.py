import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from scenery import *
# trodden earth court with a broken ring of flat stones and a stream of stepping stones
disc(11.75,'earth',.022,edge=.3)
for k in range(46):
    a=k/46*360+rng.uniform(-2,2);
    if rng.random()<.1: continue
    slab(pol(a,11.1+rng.uniform(-.12,.12),-.005),(rng.uniform(.42,.62),.045,rng.uniform(.28,.42)),.03,a,'stone',jag=.006)
for k in range(30): r=math.sqrt(rng.random())*9.5;slab(pol(rng.uniform(0,360),r,-.022),(rng.uniform(.3,.7),.04,rng.uniform(.25,.5)),.03,rng.uniform(0,180),'stone',jag=.004)
for r0 in(4.2,): ring(r0,.22,-.012,.03,'stone')
H=lambda x,z:np.where(np.hypot(x,z)<13,-.12,-.12+.9*ss(13,24,np.hypot(x,z))*(1+.5*np.sin(x*.21+1)*np.cos(z*.17))+.10*np.sin(x*.8)*np.sin(z*.7+1))
land(H,'ground',44,110);gy=lambda x,z:float(H(np.array(x),np.array(z)))
# stalks: thick near ones with real nodes, thinner behind; leaves in drooping sprays
# a low bank of undergrowth closes the view between the stalks
for i in range(40): a=i*9+rng.uniform(-3,3);p=pol(a,rng.uniform(33,40));rk(V(p[0],gy(p[0],p[2])+.2,p[2]),rng.uniform(3.2,5.5),300+i,'hedge',(1.2,.75,1.0),.16)
lp=[];lx=[];ly=[];groups=[[],[]]
def stalk(x,z,r,h,n,near):
    y0=gy(x,z)-.2;lean=rng.normal(size=2)*.05*h;k=int(h/(.42 if near else .8));ts=[];rs=[]
    for i in range(k+1):
        t=i/k
        if near: ts+= [t-.012,t,t+.012];rs+= [1,1.16,1]
        else: ts.append(t);rs.append(1.0)
    t=np.clip(np.array(ts),0,1);t=t+np.arange(len(t))*1e-5;P=np.stack([x+lean[0]*t**2.2,y0+h*t,z+lean[1]*t**2.2],1);groups[int(near)].append(tube(P,np.array(rs)*r*(1-.72*t),n,cap=False,up=V(1,0,0)))
    for _ in range(9 if near else 12):
        u=rng.uniform(.42,1.0);p=V(x+lean[0]*u**2.2,y0+h*u,z+lean[1]*u**2.2);a=rng.uniform(0,6.28);d=V(math.cos(a),rng.uniform(-.1,.45),math.sin(a));L=rng.uniform(.5,1.25)
        if near: groups[1].append(tube(spline([p,p+d*L*.6,p+d*L+V(0,-.12,0)],5),[.014,.011,.009,.007,.004],4,cap=False))
        for j in range(7 if near else 5):
            q=p+d*L*rng.uniform(.4,1.05)+rng.normal(size=3)*.12;e=nrm(d*V(1,0,1)+rng.normal(size=3)*.55+V(0,-.65,0));w=nrm(np.cross(e,rng.normal(size=3)));s=rng.uniform(.20,.34)*(1 if near else 1.7);lp.append(q);lx.append(w*s*.55);ly.append(e*s)
for i in range(150):
    a=rng.uniform(0,360);r=rng.uniform(13.2,18.5)
    if adiff(a,180)<13 or adiff(a,0)<11: continue
    p=pol(a,r);stalk(p[0],p[2],rng.uniform(.055,.095),rng.uniform(9,14),9,True)
for i in range(600):
    a=rng.uniform(0,360);r=rng.uniform(18.5,40)
    if adiff(a,180)<7 and r<30: continue
    p=pol(a,r);stalk(p[0],p[2],rng.uniform(.06,.10),rng.uniform(10,16),5,False)
add(merge(groups[1]),'bamboo');add(merge(groups[0]),'bamboo');cards(lp,lx,ly,'blade')
# low ferns and grass at the edge of the court
gp=[];gx=[];gyv=[]
for i in range(2600):
    a=rng.uniform(0,360);r=12.0+9.5*rng.random()**1.5
    if adiff(a,180)<8: continue
    p=pol(a,r);p[1]=gy(p[0],p[2]);t=rng.uniform(0,6.28);s=rng.uniform(.18,.52);e=nrm(V(math.cos(t)*.6,1,math.sin(t)*.6));w=nrm(np.cross(e,V(math.cos(t+1),0,math.sin(t+1))));gp.append(p+e*s*.8);gx.append(w*s*.5);gyv.append(e*s)
cards(gp,gx,gyv,'blade')
# wayside shrine at the far end, with a path of old steps and a gate of dark timber
S=V(0,.35,-20.5)
for i in range(9): z=-12.7-i*.72;slab(V(rng.uniform(-.12,.12),-.10+.055*i,z),(1.35+rng.uniform(-.1,.1),.09,.30),.03,rng.uniform(-4,4),'stone',jag=.02)
slab(S+V(0,.25,0),(2.9,.5,2.3),.07)
for x in(-2.1,2.1):
    for z in(-1.5,1.5): column(S+V(x,.7,z),3.0,.17,'darkwood')
for z in(-1.5,1.5): slab(S+V(0,3.55,z),(2.5,.13,.12),.02,0,'darkwood')
slab(S+V(0,2.1,-1.5),(2.0,1.4,.07),.02,0,'darkwood');roof(S+V(0,3.8,0),3.3,2.7,1.5,0,.55,beam='darkwood')
slab(S+V(0,1.1,-.6),(.8,.4,.5),.05);lathe(S+V(0,1.5,-.6),[(0,.40),(.08,.46),(.3,.42),(.55,.30),(.75,.33),(.95,.24),(1.1,.14),(1.18,.17),(1.32,.17),(1.42,.08),(1.46,.01)],18,'bronze')
G=V(0,-.1,-13.6)
for x in(-2.2,2.2): column(G+V(x,0,0),3.9,.16,'darkwood');slab(G+V(x,.1,0),(.34,.22,.34),.05)
slab(G+V(0,3.95,0),(3.1,.13,.17),.03,0,'darkwood');slab(G+V(0,4.13,0),(3.35,.07,.24),.03,0,'darkwood');slab(G+V(0,3.35,0),(2.6,.10,.10),.02,0,'darkwood')
P=np.stack([np.linspace(-2.1,2.1,40),3.18-.35*(1-np.linspace(-1,1,40)**2),np.full(40,-13.42)],1);add(rope(P,.075,3,16),'straw')
for x in(-1.2,-.4,.4,1.2): c=V(x,2.72-.02*abs(x),-13.42);add(merge([tube([c+V(math.cos(t)*.03,.12,math.sin(t)*.03),c+V(math.cos(t)*.07,-.35,math.sin(t)*.07)],[.018,.006],4) for t in np.linspace(0,6.28,9)]),'straw')
for a in(38,142,218,322): p=pol(a,12.9);lantern(V(p[0],-.16,p[2]),a)
for i in range(30):
    a=rng.uniform(0,360);r=rng.uniform(12.7,21)
    if adiff(a,180)<14: continue
    p=pol(a,r);s=rng.uniform(.25,1.0);rk(V(p[0],gy(p[0],p[2])+s*.12,p[2]),s,i)
for i in range(9): a=i*40+rng.uniform(-9,9);crag(pol(a,rng.uniform(70,110),-20),rng.uniform(20,32),rng.uniform(40,75))
print('leaf cards',len(lp)+len(gp));done('bamboo')
