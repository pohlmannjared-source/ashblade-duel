import sys,os,re;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/')
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'weapons.py')).read();exec(src[src.index('def blade('):src.index('# ---- jian')])
def tassel(m,c,n,l,r,mat,k=18): m.add(merge([tube([c,c+V(math.cos(a)*r*f,-.25*l,math.sin(a)*r*f),c+V(math.cos(a)*r*f*1.3,-l,math.sin(a)*r*f*1.3)],[.0022,.0027,.0008],4) for a in np.linspace(0,6.283,k) for f in(.45,1)]),mat,'r')
# ---- bamboo spear. The hand holds it at y = 0, near the butt
m=Model('Spear');y=[-.56];k=0
prof=[];yy=np.linspace(-.56,1.20,150);r=.0150-.0022*(yy+.56)/1.76+.0030*np.exp(-(((yy+.56)%.196-.098)/.0055)**2)-.0016*np.exp(-(((yy+.56)%.196-.110)/.004)**2);m.add(tube(np.stack([.004*np.sin(yy*3.1),yy,.003*np.cos(yy*2.3)],1),r,12),'bamboo','r')
m.add(turned((0,-.60,0),(0,1,0),[(0,.004),(.012,.016),(.030,.021),(.050,.017),(.070,.019),(.085,.016)],14),'gold','r')
for a,b in((-.10,.10),(.42,.62)):
    for s in(1,-1): t=np.linspace(0,6.283*9,190)*s;m.add(tube(np.stack([np.cos(t)*.0162,np.linspace(a,b,190),np.sin(t)*.0162],1),.0028,5),'cord','r')
m.add(turned((0,1.145,0),(0,1,0),[(0,.017),(.010,.023),(.020,.018),(.060,.016),(.070,.021),(.085,.020),(.100,.011)],16),'gold','r')
y=np.linspace(1.225,1.520,46);t=(y-1.225)/.295;w=(.012+.030*np.sin(np.clip(t*1.75,0,1)*np.pi*.62)**1.4)*np.sqrt(np.maximum(1-np.clip((t-.30)/.70,0,1)**1.55,.0003));m.add(blade(y,-w,w,.0068*(1-.65*t),double=True),'blade','r')
for s in(1,-1): m.add(tube([V(0,1.23,.0050*s),V(0,1.36,.0058*s),V(0,1.49,.0026*s)],[.0030,.0026,.0004],5),'gold','r')
for i in range(5): a=i*.9;tassel(m,V(math.cos(a)*.012,1.150,math.sin(a)*.012),0,.17,.022,'cloth_red',12)
for s in(1,-1): m.add(tube(spline([V(.016*s,1.13,0),V(.05*s,1.09,.01),V(.055*s,.99,.0),V(.075*s,.90,.01)],18),.0068,8,flat=.3,up=V(0,0,1)),'cloth_red','r')
export(m,A+'spear.glb',ao_dist=.05,skinned=False);print('spear',m.tris())
# ---- the flask that is drunk from; held by the neck at y = 0, mouth up
m=Model('Flask');q=np.array([(-.150,.008),(-.147,.030),(-.130,.052),(-.100,.063),(-.068,.058),(-.042,.040),(-.026,.030),(-.004,.034),(.018,.038),(.040,.032),(.056,.018),(.075,.012),(.092,.013)]);S=spline(q,40);m.add(turned((0,0,0),(0,1,0),[(a,b) for a,b in S],24),'gourd','r')
for h,rr in((-.028,.031),(-.020,.031)): a=np.linspace(0,6.283,30);m.add(rope(np.stack([np.cos(a)*rr,h+0*a,np.sin(a)*rr],1),.0044,3,10,6),'cloth_red','r')
c=V(.034,-.03,0);m.add(rope(spline([c,c+V(.02,-.05,0),c+V(.015,-.11,0)],18),.0032,3,5,5),'cloth_red','r');tassel(m,c+V(.015,-.11,0),0,.09,.010,'cloth_red',9);m.add(turned((0,.088,0),(0,1,0),[(0,.0145),(.008,.0155),(.012,.012)],14),'glow','r')
export(m,A+'flask.glb',ao_dist=.05,skinned=False);print('flask',m.tris())
# ---- sickle at the end of Mo Lian's chain. y = 0 is where the chain is tied, +y points away from the hand
m=Model('Kama');t=np.linspace(0,1,54);a=np.radians(lerp(100,-62,t));cx,cy,Rr=.045,.108,.150;C=np.stack([cx+np.cos(a)*Rr*1.06-.02,cy+np.sin(a)*Rr*.95,0*a],1);T=nrm(np.gradient(C,axis=0));N=np.stack([T[:,1],-T[:,0],0*a],1);wd=.030*np.sin(np.clip(t*1.9+.35,0,1.57))*(1-t**2.6)+.0008;th=.0062*(1-.75*t)
prof=[(-1.,0.),(-.35,.8),(.45,1.),(1.,.45)];pts=prof+[(x,-z) for x,z in prof[::-1][:-1]];k=len(pts);v=np.concatenate([C-N*(x*wd)[:,None]*-1+V(0,0,1)*(z*th)[:,None] for x,z in pts]);F=[tuple(f) for f in gridfaces(k,54,True)]+[tuple(np.arange(k)*54),tuple(np.arange(k)*54+53)[::-1]]
f=F[0];n=np.cross(v[f[1]]-v[f[0]],v[f[2]]-v[f[0]]);F=F if (v[f[0]]-C[0])@n>0 else [f[::-1] for f in F];m.add((v,F),'blade','r')
for s in(1,-1): P=C[2:44]+V(0,0,1)*(s*th[2:44]*.95)[:,None];m.add(tube(P,.0018,5,flat=.6),'glow','r')
def hub(p):
    d=un(.010,rc(p,(0,-.010,0),(.004,.150,0),.0135,.0120),ell(p,(.006,.215,0),(.026,.044,.018)),rc(p,(.004,.15,0),(-.050,.235,0),.012,.004),rc(p,(0,.06,0),(-.046,.040,0),.010,.004));return d-.0012*np.sin(p[:,1]*330+p[:,0]*150)
v,q=sdf_mesh(hub,(-.08,-.04,-.03),(.06,.29,.03),.0028);m.add((v,q),'iron','r')
for s in(1,-1): m.add(dome(V(.006,.215,.016*s),V(0,0,s),.011,.8,14,4),'jade','r')
for s in(1,-1): t=np.linspace(0,6.283*7,140)*s;m.add(tube(np.stack([np.cos(t)*.0148,np.linspace(.012,.130,140),np.sin(t)*.0148],1),.0024,5),'cloth_violet','r')
m.add(tube([V(math.cos(a)*.020,-.030+math.sin(a)*.020,0) for a in np.linspace(0,6.283,26)],.0058,8,cap=False),'iron','r')
m.add(tube(spline([V(-.01,.13,0),V(-.05,.09,.01),V(-.045,.0,0),V(-.07,-.08,.01)],18),.0085,8,flat=.25,up=V(0,0,1)),'cloth_violet','r')
export(m,A+'kama.glb',ao_dist=.05,skinned=False);print('kama',m.tris())
