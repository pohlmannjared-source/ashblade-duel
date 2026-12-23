import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from scenery import *
# iron casting floor hung over a lake of molten metal, inside a mountain
disc(11.75,'plate',.006,(4.1,8.2,11.2))
for k in range(16): a=k*22.5;c=pol(a,9.7,.0);slab(c,(.07,.022,1.45),.012,a,'iron')
for r0 in(4.1,8.2,11.35): ring(r0,.30,.0,.02,'iron')
gs=[]
for r0,n in((4.1,24),(8.2,48),(11.35,64)): gs+= [dome(pol(k/n*360,r0,.012),V(0,1,0),.05,.7,8,2) for k in range(n)]
add(merge(gs),'iron')
# glowing seams: cast channels too thin to matter underfoot
for r0 in(3.05,7.1): ring(r0,.045,-.010,.012,'seam')
for k in range(8): a=k*45+22.5;slab(pol(a,5.1,-.004),(.018,.010,.95),.004,a,'seam')
ring(12.05,.55,-.12,.16,'iron');ring(12.35,.5,-.55,.2,'rock')
# low edge posts with chains, open where the bridges leave
posts=[]
for k in range(36):
    a=k*10+5
    if min(adiff(a,0),adiff(a,180))<12: posts.append(None);continue
    c=pol(a,12.05);slab(c+V(0,.40,0),(.10,.50,.10),.03,a,'iron');add(dome(c+V(0,.88,0),V(0,1,0),.13,1.1,10,4),'bronze');posts.append(c+V(0,.72,0))
for k in range(36):
    p,q=posts[k],posts[(k+1)%36]
    if p is None or q is None: continue
    t=np.linspace(.04,.96,17);chain(p+(q-p)*t[:,None]-V(0,1,0)*(4*t*(1-t))[:,None]*.22,.045)
# lake and shore
g=np.linspace(-52,52,30);X,Zz=np.meshgrid(g,g,indexing='ij');add((np.stack([X.ravel(),np.full(X.size,-1.7),Zz.ravel()],1),[tuple(q[::-1]) for q in gridfaces(30,30)],np.stack([X.ravel(),Zz.ravel()],1)),'lava')
lathe(V(0,0,0),[(-7,8.5),(-2.4,9.8),(-1.5,11.0),(-.9,12.0),(-.55,12.5)],48,'rock')
for i in range(34):
    a=i/34*360+rng.uniform(-4,4)
    p=pol(a,rng.uniform(21,29));s=rng.uniform(1.4,3.2);rk(V(p[0],-1.7+s*.1,p[2]),s,i,sq=(1,.62,.85),res=.12)
for i in range(18): p=pol(rng.uniform(0,360),rng.uniform(14.5,20));s=rng.uniform(.4,1.1);rk(V(p[0],-1.7,p[2]),s,60+i,sq=(1,.45,.8))
# cavern wall with an open crown
nn,mm=120,34;ph=rng.uniform(0,6.28,8);V_=[]
for t in np.linspace(0,1,mm):
    q=np.linspace(0,2*np.pi,nn);r=38-14*t**2.2+2.6*np.sin(q*3+ph[0]+t*3)+1.6*np.sin(q*8+ph[1]-t*6)+.9*np.sin(q*17+ph[2]+t*13)+.5*np.sin(q*31+t*29);V_.append(np.stack([np.sin(q)*r,-6+34*t+1.2*np.sin(q*9+t*7),np.cos(q)*r],1))
v=np.array(V_).transpose(1,0,2).reshape(-1,3);uv=np.stack([np.repeat(np.linspace(0,220,nn),mm),np.tile(np.linspace(0,40,mm),nn)],1);add((v,[tuple(q[::-1]) for q in gridfaces(nn,mm)],uv),'cave')
for i in range(26): a=rng.uniform(0,360);r=rng.uniform(17,30);h=rng.uniform(3,9);c=pol(a,r,rng.uniform(17,23));lathe(c,[(-h,.02),(-h*.7,.22),(-h*.35,.5),(0,1.0),(3,1.8)],9,'cave')
# bridges to north and south
for s in(1,-1):
    for i in range(16): slab(V(rng.uniform(-.02,.02),-.10,s*(12.3+i*.62)),(1.5,.07,.28),.02,0,'iron')
    for x in(-1.45,1.45):
        slab(V(x,-.26,s*17),(.12,.14,5.2),.03,0,'iron');chain(np.stack([np.full(60,x),.95-.25*np.abs(np.sin(np.linspace(0,3*np.pi,60))),s*np.linspace(12.2,21.9,60)],1),.05)
        for z in(12.2,15.4,18.6,21.8): slab(V(x,.42,s*z),(.08,.62,.08),.02,0,'iron')
    for x in(-1.3,1.3): column(V(x,-7,s*16),6.8,.28,'iron',10)
# the great furnace: a horned mask whose mouth pours metal
F=V(0,-1.9,-28.5)
f=lambda p:smin(un(1.2,ell(p,F+V(0,7.6,0),(5.4,5.6,3.6)),ell(p,F+V(0,3.0,1.0),(4.6,3.6,3.4)),ell(p,F+V(0,9.0,2.6),(3.9,1.0,1.5)),ell(p,F+V(-3.2,6.2,2.2),(1.5,1.3,1.3)),ell(p,F+V(3.2,6.2,2.2),(1.5,1.3,1.3))),ell(p,F+V(0,6.9,3.5),(.95,1.5,1.1)),.5)
fm=lambda p:smax(smax(smax(f(p),-ell(p,F+V(0,3.6,4.2),(2.7,1.5,3.0)),.35),-ell(p,F+V(-1.9,7.9,3.6),(1.0,.52,1.2),rot((0,0,1),-14)),.2),-ell(p,F+V(1.9,7.9,3.6),(1.0,.52,1.2),rot((0,0,1),14)),.2)-.05*wob(p,1.4,5)
v,q=sdf_mesh(fm,F+V(-6.4,-.8,-4.2),F+V(6.4,14,6.4),.20,2);add((v,q),'bronze')
for s in(1,-1):
    add(tube(F+spline([V(s*3.4,11.0,.6),V(s*5.6,12.3,.9),V(s*7.4,14.4,1.0),V(s*7.2,17.2,.4),V(s*6.0,18.6,-.2)],30),np.linspace(1.05,.06,30)*(1+.05*(np.arange(30)%2)),14),'iron')
    add(dome(F+V(s*1.9,7.9,2.2),V(0,0,1),1.05,.5,14,4),'magma')
    for x,h in((.75,1.1),(1.6,1.5),(2.25,.9)): add(tube(F+np.stack([V(s*x,4.95,4.0),V(s*x,4.95-h*.6,4.25),V(s*x,4.95-h,4.2)]),[.22,.15,.02],8),'iron')
    for x,h in((1.15,.9),(1.95,1.3)): add(tube(F+np.stack([V(s*x,2.3,4.0),V(s*x,2.3+h*.6,4.25),V(s*x,2.3+h,4.2)]),[.22,.15,.02],8),'iron')
add(dome(F+V(0,3.6,1.0),V(0,0,1),2.9,.35,20,5),'magma')
S=lambda u,v:np.stack([(u-.5)*(2.6+.5*np.sin(v*5)),(3.0-3.2*np.maximum(v,0)**1.7)-.10*np.cos((u-.5)*6)*(v>.05),2.0+3.6*v],-1)+F
add(shell(S,16,20,.10,ref=F+V(0,-3,0)),'lava')
# crucibles on chains, pouring at the sides
for a,r,h in((58,18,5.2),(302,18,5.2),(122,19,7.0),(238,19,7.0)):
    c=pol(a,r,h-3.4);lathe(c,[(0,.05),(.05,.7),(.35,1.05),(1.0,1.28),(1.7,1.36),(1.78,1.50),(1.95,1.50),(1.95,1.30),(1.70,1.22)],22,'iron');add(dome(c+V(0,1.66,0),V(0,1,0),1.24,.06,20,3),'magma')
    for q in(0,1,2): e=c+pol(q*120+a,1.42,1.85);chain(np.linspace(e,c+V(0,4.6,0),18),.085)
    chain(np.linspace(c+V(0,4.7,0),V(c[0],25,c[2]),64),.15)
    d=-nrm(c*V(1,0,1));o=c+V(0,1.84,0)+d*1.42;P=spline([o,o+d*.45+V(0,-.5,0),o+d*.62+V(0,-2.2,0),V(o[0]+d[0]*.66,-1.7,o[2]+d[2]*.66)],16);add(tube(P,np.linspace(.17,.09,16),9),'magma')
for a in(40,140,220,320): # braziers on the rim
    c=pol(a,12.75,-.6);column(c,1.5,.13,'iron',10);lathe(c+V(0,1.45,0),[(0,.1),(.08,.34),(.3,.50),(.42,.52),(.42,.45),(.25,.38)],14,'iron');add(dome(c+V(0,1.70,0),V(0,1,0),.40,.5,14,4),'lamp')
    for q in range(5): t=q*72;add(tube([c+pol(t,.48,1.8),c+pol(t,.58,2.1),c+pol(t,.50,2.35)],[.035,.03,.006],6),'iron')
for a in(68,112,248,292): flag(pol(a,12.6,-.7),a+90,'banner',5.2,'iron')
done('crucible')
