"""The second weapon of every fighter. Same rules as the first ones: +y away from the hand, the hand at y = 0."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/')
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'weapons.py')).read();exec(src[src.index('def blade('):src.index('# ---- jian')])
Z=V(0,0,1);TAU=6.2832
def tassel(m,c,l,r,mat,k=18): m.add(merge([tube([c,c+V(math.cos(a)*r*f,-.25*l,math.sin(a)*r*f),c+V(math.cos(a)*r*f*1.3,-l,math.sin(a)*r*f*1.3)],[.0022,.0027,.0008],4) for a in np.linspace(0,TAU,k) for f in(.45,1)]),mat,'r')
def wrap(m,a,b,r,mat,n=9,w=.0028,fl=.85):
    for s in(1,-1): t=np.linspace(0,TAU*n,n*20)*s;m.add(tube(np.stack([np.cos(t)*r,np.linspace(a,b,n*20),np.sin(t)*r*fl],1),w,5),mat,'r')
def ring(m,c,R,w,mat,ax='z'): m.add(tube([np.asarray(c,float)+(V(math.cos(a)*R,math.sin(a)*R,0) if ax=='z' else V(math.cos(a)*R,0,math.sin(a)*R)) for a in np.linspace(0,TAU,28)],w,8,cap=False),mat,'r')
def ribbon(m,P,w,mat):
    c=spline([np.asarray(p,float) for p in P],24);t=np.linspace(0,1,24);x=np.linspace(-1,1,7)
    v=np.concatenate([c+np.stack([q*w*1.7*(.45+.55*ss(0,.4,t))*(1+.15*np.sin(t*9)),0*t-abs(q)*.028*(t>.96),.006*np.sin(q*2.6+t*8)],1)+Z*e*.0009 for e in(1,-1) for q in x[::e]]);k=14
    m.add((v,[tuple(f)[::-1] for f in gridfaces(k,24,True)]+[tuple(np.arange(k)*24)[::-1],tuple(np.arange(k)*24+23)]),mat,'r')
def sweep(m,C,wo,wi,th,mat='blade'):
    """a flat blade along the planar curve C: wo metres of sharp edge on its left, wi of back on its right"""
    C=np.asarray(C,float);n=len(C);T=nrm(np.gradient(C,axis=0));N=np.stack([-T[:,1],T[:,0],0*T[:,0]],1);wo=np.broadcast_to(wo,n);wi=np.broadcast_to(wi,n);th=np.broadcast_to(th,n)
    prof=[(1,0),(.55,.55),(-.15,1),(-1,.6)];pts=prof+[(x,-z) for x,z in prof[::-1][:-1]];k=len(pts)
    v=np.concatenate([C+N*np.where(x>0,x*wo,x*wi)[:,None]+Z*(z*th)[:,None] for x,z in pts]);F=[tuple(f) for f in gridfaces(k,n,True)]+[tuple(np.arange(k)*n),tuple(np.arange(k)*n+n-1)[::-1]]
    i=n//2;a,b,c=v[i],v[i+1],v[n+i];f=next(f for f in F if i in f and i+1 in f);nn=np.cross(v[f[1]]-v[f[0]],v[f[2]]-v[f[0]]);mid=sum(v[list(f)])/len(f)
    if (mid-C[i])@nn<0: F=[f[::-1] for f in F]
    m.add((v,F),mat,'r')
def out(m,n): export(m,A+n+'.glb',ao_dist=.05,skinned=False);print(n,m.tris())
# ---- Wei Shan: heron spear, a slim leaf blade with a beak hooked off one side
m=Model('Qiang');yy=np.linspace(-.70,1.10,150);m.add(tube(np.stack([0*yy,yy,0*yy],1),.0142-.0018*(yy+.7)/1.8,14),'lacquer','r')
m.add(turned((0,-.76,0),(0,1,0),[(0,.002),(.03,.014),(.05,.019),(.060,.015),(.075,.018)],16),'gold','r')
for a,b in((-.16,.14),(.38,.58)): wrap(m,a,b,.0150,'cloth_red',10,.0026,1)
for y in(-.17,.15,.37,.59,.80): m.add(turned((0,y-.010,0),(0,1,0),[(0,.0148),(.005,.0175),(.015,.0175),(.020,.0148)],16),'gold','r')
for i in range(26): # feathers inlaid up the shaft
    a=i*2.4;y=.62+i*.0068;r=.0138;m.add(tube([V(math.cos(a)*r,y,math.sin(a)*r),V(math.cos(a+.25)*(r+.0016),y+.018,math.sin(a+.25)*(r+.0016)),V(math.cos(a+.3)*r,y+.036,math.sin(a+.3)*r)],[.0008,.0024,.0003],5,flat=.5),'steel','r')
def head(p):
    d=un(.012,rc(p,(0,1.08,0),(0,1.20,0),.0175,.0125),ell(p,(0,1.135,0),(.026,.030,.021)),rc(p,(0,1.14,0),(-.040,1.165,0),.012,.006));return d-.0011*np.sin(p[:,1]*420+p[:,0]*200)*np.exp(-((p[:,1]-1.135)/.05)**2)
v,q=sdf_mesh(head,(-.07,1.05,-.035),(.05,1.23,.035),.0026);m.add((v,q),'gold','r')
for s in(1,-1): m.add(dome(V(0,1.137,.0195*s),V(0,0,s),.0085,.8,14,4),'jade','r')
y=np.linspace(1.195,1.560,60);t=(y-1.195)/.365;w=(.0095+.0215*np.sin(np.clip(t*1.9,0,1)*np.pi*.60)**1.5)*np.sqrt(np.maximum(1-np.clip((t-.26)/.74,0,1)**1.5,.0003));m.add(blade(y,-w,w,.0062*(1-.6*t),double=True),'blade','r')
for s in(1,-1): m.add(tube([V(0,1.20,.0046*s),V(0,1.36,.0056*s),V(0,1.52,.0026*s)],[.0028,.0024,.0004],5),'gold','r')
t=np.linspace(0,1,34);sweep(m,np.stack([-.030-.105*np.sin(t*1.5),1.165+.030*np.sin(t*3.0)-.105*t**2.2,0*t],1),.004+.0165*np.sin(np.clip(t*1.6+.3,0,1.57))*(1-t**2.4),.004+.004*(1-t),.0046*(1-.7*t))
for i in range(4): a=i*TAU/4+.4;tassel(m,V(math.cos(a)*.012,1.085,math.sin(a)*.012),.16,.020,'cloth_light' if i%2 else 'cloth_red',11)
for s in(1,-1): ribbon(m,[V(.016*s,1.07,0),V(.05*s,1.02,.01),V(.045*s,.93,0),V(.08*s,.83,.01)],.0075,'cloth_light')
out(m,'qiang')
# ---- Tie Luo: tiger axe, one for each fist
m=Model('Axe');m.add(tube([V(0,-.15,0),V(0,.05,0),V(0,.30,0),V(0,.60,0)],[.0165,.0175,.0160,.0150],14,flat=.85),'lacquer','r');wrap(m,-.13,.09,.0178,'cord',9,.0034)
for y in(.12,.24,.36): m.add(turned((0,y-.012,0),(0,1,0),[(0,.0165),(.006,.021),(.018,.021),(.024,.0165)],16),'gold','r')
m.add(turned((0,-.185,0),(0,1,0),[(0,.004),(.010,.022),(.024,.026),(.036,.018)],16),'gold','r')
def tiger(p):
    q=np.stack([p[:,0],p[:,1],np.abs(p[:,2])],1);d=un(.014,rc(p,(0,.44,0),(0,.62,0),.027,.024),ell(p,(.040,.535,0),(.046,.050,.032)),ell(q,(.062,.565,.022),(.020,.016,.014)),ell(q,(.018,.585,.026),(.014,.020,.010)),rc(p,(-.02,.535,0),(-.085,.535,0),.022,.010))
    d=smax(d,-ell(q,(.090,.520,0),(.026,.013,.030)),.006);d=smax(d,-ell(q,(.068,.553,.034),(.008,.006,.008)),.003);return d-.0018*np.clip(np.sin(p[:,0]*230+q[:,2]*120),0,1)
v,q=sdf_mesh(tiger,(-.11,.40,-.05),(.11,.65,.05),.0036);m.add((v,q),'gold','r')
for s in(1,-1): m.add(dome(V(.068,.553,.0275*s),V(.3,0,s),.0065,.9,10,3),'glow','r')
a=np.radians(np.linspace(-74,66,60));t=np.linspace(0,1,60);R=.150+.012*np.sin(t*3.14)+.030*(1-t)**3
v=np.stack([.050+np.cos(a)*R*.92,.530+np.sin(a)*R,0*a],1);inn=np.stack([.052+.012*np.cos(a),.530+np.sin(a)*(.050+.055*np.abs(np.sin(a))**2),0*a],1)
def slab(o,i,th):
    n=len(o);L=[(i,1.),(lerp(i,o,.55),.92),(lerp(i,o,.82),.55),(o,0.),(lerp(i,o,.82),-.55),(lerp(i,o,.55),-.92),(i,-1.)];k=len(L);v=np.concatenate([p+Z*(z*th) for p,z in L]);F=[tuple(f) for f in gridfaces(k,n,True)]+[tuple(np.arange(k)*n),tuple(np.arange(k)*n+n-1)[::-1]]
    f=F[n//2];nn=np.cross(v[f[1]]-v[f[0]],v[f[2]]-v[f[0]]);mid=sum(v[list(f)])/len(f);c=lerp(i,o,.4)[n//2]
    return (v,F if (mid-c)@nn>0 else [f[::-1] for f in F])
o=v;o[:,0]+=rng.normal(size=60)*.0011;m.add(slab(o,inn,.0105),'blade','r')
for s in(1,-1):
    P=lerp(inn,o,.50)[5:55]+Z*.0102*s;m.add(tube(P,.0022,5,flat=.6),'gold','r')
    for i in range(6): c=lerp(inn,o,.66)[8+i*8]+Z*.0085*s;m.add(tube([c+V(-.012,-.009,0),c+V(.002,.010,0),c+V(.010,-.004,0)],.0017,4,flat=.6),'glow','r')
t=np.linspace(0,1,22);sweep(m,np.stack([-.075-.070*t,.535-.045*t**2,0*t],1),.020*(1-t**1.6)+.0006,.014*(1-t**1.6)+.0006,.011*(1-.8*t),'horn')
m.add(turned((0,.61,0),(0,1,0),[(0,.022),(.012,.026),(.028,.017),(.075,.0015)],14),'gold','r');ring(m,V(0,-.205,0),.020,.0050,'gold')
ribbon(m,[V(0,-.22,0),V(.03,-.28,.01),V(.01,-.36,0),V(.04,-.44,.01)],.012,'cloth_red')
out(m,'axe')
# ---- Yan Shuang: frost blade, as long as its owner is tall
m=Model('Changdao');y=np.linspace(.115,1.330,110);t=(y-.115)/1.215;bow=-.085*t**1.9+.020*np.sin(t*3.14);xe=bow+.0175+.004*np.sin(t*3.1)-.034*np.clip((t-.90)/.10,0,1)**1.8;xb=np.minimum(bow-.0150+.003*t,xe-.0016);m.add(blade(y,xb,xe,.0058*(1-.45*t),mid=.40),'blade','r')
for s in(1,-1):
    P=np.stack([lerp(xb,xe,.28),y,s*.0058*(1-.45*t)],1)[3:92];m.add(tube(P,.0014,5,flat=.6),'gold','r')
    for i in range(11): # frost creeping up from the guard
        k=5+i*6;L=.030*(1-i/13);c=np.array([lerp(xb[k],xe[k],.42),y[k],s*.0056*(1-.45*t[k])])
        for g in(-1,1): m.add(tube([c,c+V(.0045*g,L*.5,0),c+V(.0085*g,L,0)],[.0017,.0012,.0002],4,flat=.5),'glow','r')
        m.add(tube([c+V(0,-L*.6,0),c+V(0,L*1.1,0)],[.0016,.0003],4,flat=.5),'glow','r')
def snow(p):
    a=np.arctan2(p[:,2],p[:,0]);r=np.hypot(p[:,0],p[:,2]);R=.043+.0075*np.cos(a*6)+.003*np.cos(a*12);return np.maximum(r-R,np.abs(p[:,1]-.095)-.0055-.003*np.cos(r*150))*.8-.001*np.cos(a*18)*np.exp(-((r-.034)/.008)**2)
v,q=sdf_mesh(snow,(-.06,.075,-.06),(.06,.115,.06),.0026);m.add((v,q),'gold','r')
for i in range(6): a=i*TAU/6;m.add(dome(V(math.cos(a)*.031,.101,math.sin(a)*.031),V(0,1,0),.0050,.8,10,3),'jade','r')
m.add(turned((0,.100,0),(0,1,0),[(0,.021),(.012,.020),(.030,.015)],14),'gold','r')
m.add(tube([V(0,-.33,0),V(0,-.12,0),V(0,.09,0)],[.0135,.0148,.0142],14,flat=.8),'leather','r');wrap(m,-.31,.075,.0154,'cloth_teal',15,.0026,.82)
m.add(turned((0,-.375,0),(0,1,0),[(0,.003),(.010,.017),(.030,.019),(.044,.015)],16),'gold','r')
for i in range(5): c=V(.012+.004*i,-.38-.018*i,0);m.add(tube([c,c+V(.016,-.030,.004),c+V(.012,-.075,0)],[.0010,.0070,.0004],6,flat=.35,up=Z),'feather','r')
ribbon(m,[V(0,-.38,0),V(-.03,-.44,.01),V(-.01,-.53,0),V(-.05,-.64,.01)],.010,'cloth_teal')
out(m,'changdao')
# ---- Hei Yan: furnace hammer, an iron block with the fire still inside
m=Model('Hammer');m.add(tube([V(0,-.42,0),V(0,0,0),V(0,.45,0),V(0,.86,0)],[.0175,.0180,.0175,.0190],14,flat=.92),'iron','r');wrap(m,-.38,-.08,.0186,'leather',11,.0036);wrap(m,.10,.38,.0186,'leather',10,.0036)
for y in(-.41,-.06,.08,.40,.60): m.add(turned((0,y-.013,0),(0,1,0),[(0,.018),(.006,.0235),(.020,.0235),(.026,.018)],16),'bronze','r')
m.add(turned((0,-.475,0),(0,1,0),[(0,.004),(.014,.024),(.034,.027),(.055,.019)],16),'bronze','r')
def block(p):
    q=np.abs(p-V(0,.90,0));d=box(p,(0,.90,0),(.128,.066,.064),.012);d=np.minimum(d,smax(box(p,(0,.90,0),(.142,.074,.072),.010),-(q[:,0]-.098),.004));d=np.minimum(d,box(p,(0,.90,0),(.026,.082,.079),.010))
    return smax(d,-(ell(np.stack([q[:,0],q[:,1],q[:,2]],1),(.062,0,.066),(.026,.036,.018))),.006)+.0012*np.sin(p[:,0]*170+p[:,1]*90)*np.sin(p[:,1]*150+p[:,2]*130)
v,q=sdf_mesh(block,(-.17,.79,-.10),(.17,1.01,.10),.0052);m.add((v,q),'iron','r')
for sx in(1,-1):
    for s in(1,-1):
        m.add(dome(V(.062*sx,.900,.046*s),V(0,0,s),.024,.55,16,4),'glow','r')
        for i in range(4): m.add(tube([V(.062*sx-.020+.0133*i,.866,.064*s),V(.062*sx-.020+.0133*i,.900,.068*s),V(.062*sx-.020+.0133*i,.934,.064*s)],.0030,6),'bronze','r')
    for a in(-1,1):
        for b in(-1,1): m.add(dome(V(.130*sx,.90+.050*a,.050*b),V(sx,0,0),.0090,.7,10,3),'bronze','r')
f=lambda p:block(p)
for i,(c,d) in enumerate([((.10,.973,.03),(1,0,.2)),((-.09,.973,-.02),(-1,0,.4)),((.142,.90,.0),(0,1,.3)),((-.142,.89,.01),(0,1,-.3)),((.0,.982,0),(1,0,1))]): crack(m,f,onto(f,[c],0.)[0],d,'r',r=.0026,step=.014,n=8,seed=i+2,edge=None)
m.add(turned((0,.975,0),(0,1,0),[(0,.024),(.012,.028),(.030,.016),(.066,.0015)],14),'bronze','r')
for i in range(3): m.add(links([V(0,-.47,0),V(.02,-.53,.01),V(.005+.02*i,-.60-.02*i,.012*(i-1))],.026,.017,.0030),'iron','r')
ribbon(m,[V(.018,.80,0),V(.06,.74,.01),V(.05,.62,0),V(.09,.50,.01)],.013,'cloth_saffron');ribbon(m,[V(-.018,.80,0),V(-.05,.72,-.01),V(-.07,.63,0),V(-.06,.52,-.01)],.012,'cloth_saffron')
out(m,'hammer')
# ---- Bai He: willow sword, light and whippy, bamboo hilt, a paper charm tied to it
m=Model('Willow');y=np.concatenate([np.linspace(.080,.86,50),np.linspace(.87,.960,14)]);t=np.clip((y-.86)/.10,0,1);w=(.0165-.0045*(y-.08)/.78)*np.sqrt(np.maximum(1-t**1.6,.0004));m.add(blade(y,-w,w,.0040*(1-.6*t),double=True),'blade','r')
for s in(1,-1):
    for i in range(9): # willow leaves etched along the ridge
        k=5+i*5;g=1 if i%2 else -1;c=V(.0015*g,y[k],.0040*s);m.add(tube([c,c+V(.0060*g,.012,-.0006*s),c+V(.0050*g,.027,-.0008*s)],[.0006,.0021,.0003],5,flat=.5),'jade','r')
def guard(p):
    q=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);d=un(.007,ell(q,(0,.062,0),(.024,.018,.015)),rc(q,(0,.060,0),(.034,.050,0),.0095,.0080),rc(q,(.034,.050,0),(.052,.068,0),.0080,.0035));return d-.0010*np.sin(q[:,0]*340+q[:,1]*180)
v,q=sdf_mesh(guard,(-.07,.035,-.025),(.07,.09,.025),.0023);m.add((v,q),'jade','r')
yy=np.linspace(-.110,.050,60);m.add(tube(np.stack([0*yy,yy,0*yy],1),.0135+.0028*np.exp(-(((yy+.11)%.053-.026)/.0035)**2),14,flat=.88),'bamboo','r');wrap(m,-.060,.000,.0146,'cord',5,.0024,.88)
m.add(turned((0,-.140,0),(0,1,0),[(0,.004),(.008,.015),(.020,.017),(.034,.013)],16),'gold','r')
c=V(.004,-.145,0);m.add(rope(spline([c,c+V(.016,-.05,0),c+V(.004,-.10,.004)],22),.0030,3,6,5),'cloth_red','r');tassel(m,c+V(.004,-.10,.004),.15,.010,'cloth_jade',14)
m.add(shell(lambda u,v:np.stack([-.016-.020*v+(u-.5)*.030,-.150-.105*v+0*u,.004+.008*np.sin(v*4+u)],-1),6,14,.0008),'paper','r')
m.add(tube([V(-.022,-.175,.0095),V(-.026,-.200,.0125),V(-.030,-.225,.0125)],.0016,4),'ink','r')
out(m,'willow')
# ---- Mo Lian: widow's crescents, two crossed moons around the fist and a long fang ahead of it
m=Model('Crescent');t=np.linspace(-1,1,56);taper=np.sqrt(np.maximum(1-np.abs(t)**3,.0008))
for sg in(1,-1): a=t*1.45;C=np.stack([sg*(.150-.200*np.cos(a)*.62+.0),.02+np.sin(a)*.170,0*a],1);C=C if sg<0 else C[::-1];sweep(m,C+Z*.004*sg,.0165*taper+.0004,.0085*taper+.0004,.0052*taper+.0002)
t=np.linspace(0,1,50);C=np.stack([.030*np.sin(t*2.6)-.050*t**2,.110+.420*t,0*t],1);sweep(m,C,.010+.010*np.sin(np.clip(t*1.6,0,1)*3.14)*(1-t)-.0096*t**2.5,.0165*np.sqrt(np.maximum(1-t**2.4,.0008)),.0060*(1-.65*t))
for s in(1,-1):
    m.add(tube(C[2:38]+Z*(.0052*s),.0016,5,flat=.6),'glow','r');m.add(dome(V(.004,.105,.013*s),V(0,0,s),.0105,.8,14,4),'jade','r')
def yoke(p):
    q=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);d=un(.010,rc(q,(0,-.045,0),(0,.075,0),.0125),ell(p,(.004,.105,0),(.022,.026,.015)),rc(q,(0,.085,0),(.050,.110,0),.0085,.0055),rc(q,(0,-.050,0),(.048,-.080,0),.0085,.0050));return d-.0010*np.sin(p[:,1]*360+q[:,0]*200)
v,q=sdf_mesh(yoke,(-.07,-.10,-.025),(.07,.145,.025),.0025);m.add((v,q),'iron','r');wrap(m,-.040,.065,.0136,'cloth_violet',7,.0024,1)
ring(m,V(0,-.080,0),.014,.0040,'iron');ribbon(m,[V(0,-.09,0),V(.03,-.15,.01),V(.01,-.23,0),V(.05,-.32,.01)],.010,'cloth_violet');m.add(links([V(0,-.09,0),V(-.02,-.14,.005),V(-.012,-.20,0)],.022,.015,.0026),'iron','r')
out(m,'crescent')
