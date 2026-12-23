import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from scenery import *
# old duelling terrace on a mountain top: flagstones under drifted snow, open sky on every side
disc(11.75,'flag',.012,(3.2,8.9));ring(3.55,.17,.0,.014,'bronze');ring(8.55,.2,.0,.014,'bronze')
for k in range(12):
    a=k*30;c=pol(a,6.05,.004);t=math.radians(a);slab(c,(.06,.012,2.1),.01,a,'bronze')
for i in range(3): ring(12.15+i*.5,.66,-.15-.17*i,.11,'stone')
def H(x,z):
    r=np.hypot(x,z);h=-.62+.30*np.sin(x*.31+1)*np.cos(z*.27)+.10*np.sin(x*1.1)*np.sin(z*.9);return np.where(r<13.4,np.minimum(h,-.60),h)-np.maximum(r-19,0)**1.5*.55
land(H,'snow',44,110);gy=lambda x,z:float(H(np.array(x),np.array(z)))
# wind-packed drifts against the terrace edge
for i in range(44): a=rng.uniform(0,360);p=pol(a,rng.uniform(12.7,16.5));rk(V(p[0],-.62,p[2]),rng.uniform(.9,2.0),200+i,'snow',(1,.34,.8),.10)
# broken colonnade
for k in range(12):
    a=k*30+15;c=pol(a,13.7,-.7);full=k in(1,4,5,6,7,10);h=5.4 if full else rng.uniform(1.0,3.4)
    slab(c+V(0,.25,0),(.62,.28,.62),.05,a);n=18;y=np.linspace(0,h,14);rr=.36*(1-.10*y/5.4);g=np.linspace(0,2*np.pi,n,endpoint=False);prof=np.stack([np.stack([np.sin(g)*(r-.022*(np.arange(n)%2)),np.full(n,q),np.cos(g)*(r-.022*(np.arange(n)%2))],1) for q,r in zip(y,rr)])
    if not full: prof[-1][:,1]+=rng.normal(size=n)*.16+.25*np.sin(g+k)
    v=(prof+c+V(0,.5,0)).transpose(1,0,2).reshape(-1,3);add((v,[tuple(q) for q in gridfaces(n,14,True)]),'stone')
    top=c+V(0,.5+h,0);add(dome(top-V(0,.08,0),V(0,1,0),.36,.55,14,4),'snow')
    if full: slab(top+V(0,.14,0),(.55,.14,.55),.04,a);slab(top+V(0,.33,0),(.50,.07,.50),.06,a,'snow',jag=.02)
    else:
        q=pol(a+rng.uniform(-9,9),15.6,-.45);d=rng.uniform(0,3.14);L=rng.uniform(.8,1.5);D=V(math.cos(d),0,math.sin(d));add(tube([q-D*L,q-D*L*.3,q+D*L*.4,q+D*L],[.33,.34,.35,.34],16),'stone');add(tube([q-D*L*.95+V(0,.10,0),q+V(0,.14,0),q+D*L*.95+V(0,.10,0)],[.24,.29,.24],10),'snow')
for a0,a1 in((135,165),(195,225)): # lintels that still stand
    p,q=pol(a0,13.7,5.62),pol(a1,13.7,5.62);d=q-p;yaw=math.degrees(math.atan2(-d[2],d[0]));slab((p+q)/2,(np.linalg.norm(d)/2+.5,.24,.36),.05,yaw);slab((p+q)/2+V(0,.29,0),(np.linalg.norm(d)/2+.45,.08,.33),.07,yaw,'snow',jag=.015)
# colossal sword driven into the summit
W=V(0,-1.2,-20.5);R=rot((0,0,1),4)@rot((1,0,0),-6);y=np.linspace(0,7.6,24);w=np.where(y<1,1.0,1.0)*1.02;v=[]
for q in y:
    for x,z in((-1.02,0),(-.55,.17),(-.12,.20),(0,.12),(.12,.20),(.55,.17),(1.02,0),(.55,-.17),(0,-.20),(-.55,-.17)): v.append(V(x+rng.normal()*.012,q,z))
v=(np.array(v).reshape(24,10,3).transpose(1,0,2).reshape(-1,3))@R.T+W;add((v,[tuple(q) for q in gridfaces(10,24,True)]),'iron')
def onsword(P): return np.asarray(P,float)@R.T+W
for s in(1,-1): add(tube(onsword(spline([V(0,7.8,0),V(s*1.1,7.75,0),V(s*2.0,8.05,0),V(s*2.35,8.6,0)],14)),np.linspace(.42,.14,14),12),'bronze');add(tube(onsword(spline([V(0,8.12,0),V(s*1.1,8.08,0),V(s*1.9,8.3,0)],10)),np.linspace(.30,.10,10),8),'snow')
add(tube(onsword([V(0,q,0) for q in np.linspace(7.7,11.1,12)]),np.array([.36,.30,.29,.31,.29,.31,.29,.31,.29,.31,.30,.36]),14),'redwood');add(dome(onsword(V(0,11.1,0)),R@V(0,1,0),.62,.8,16,5),'bronze');add(dome(onsword(V(0,11.35,0)),V(0,1,0),.52,.75,14,4),'snow')
for s,x in((1,9.5),(-1,-9.5)): chain(spline([onsword(V(s*1.0,6.6,0)),V(x*.55,2.4,-18.2),V(x,.2,-15.8)],46),.17)
for i in range(16): a=rng.uniform(0,360);q=W+pol(a,rng.uniform(1.0,3.0));rk(V(q[0],-.8,q[2]),rng.uniform(.6,1.5),40+i)
# prayer flags between two poles and the colonnade
for a,b,h0,h1 in((40,75,5.4,5.2),(285,320,5.2,5.4),(75,105,5.2,5.0),(255,285,5.0,5.2)):
    p,q=pol(a,14.6,h0-.7),pol(b,14.6,h1-.7);t=np.linspace(0,1,30);P=p+(q-p)*t[:,None]-V(0,1,0)*(4*t*(1-t))[:,None]*.8;add(tube(P,.014,5),'straw')
    for i in range(1,29):
        c=P[i];d=nrm(q-p);mt=('banner','cloth_w','cloth_b','cloth_y')[i%4];n0=np.cross(d,V(0,1,0));S=lambda u,v,c=c,d=d,n0=n0,i=i:c+d*((u-.5)*.30)[...,None]-V(0,1,0)*(v*.40)[...,None]+n0*(.07*np.sin(v*3+i)*v)[...,None];add(shell(S,4,5,.004,ref=c-n0),mt)
for a in(40,75,105,255,285,320): column(pol(a,14.6,-.9),5.7 if a not in(105,255) else 5.3,.055,'darkwood',8)
# snow-laden pines clinging to the rim
pp=[];px=[];py=[]
for a,r,h in((52,17.4,7.5),(63,19,9),(118,18,8),(128,16.8,6),(236,17.2,7),(247,18.6,9.5),(301,18.2,8.5),(312,16.9,6.5),(22,18.4,8),(338,18.8,8.6)):
    p=pol(a,r);b=V(p[0],gy(p[0],p[2])-.4,p[2]);add(tube([b+V(0,h*t,0) for t in np.linspace(0,1,8)],np.linspace(.20,.03,8),9),'bark')
    for j in range(int(h*2.4)):
        t=.16+.82*j/(h*2.4);L=(1-t)*h*.30+.15;n=9
        for k in range(n):
            g=k/n*6.283+j*.7+rng.normal()*.1;d=V(math.cos(g),-.30-.1*rng.random(),math.sin(g));o=b+V(0,h*t,0);side=nrm(np.cross(d,V(0,1,0)));pp.append(o+d*L*.5);px.append(side*L*.42);py.append(nrm(d)*L*.56)
            if rng.random()<.55: add(dome(o+d*L*.62+V(0,.02,0),V(0,1,0)+d*.3,L*.24,.42,7,2),'snow')
cards(pp,px,py,'needle')
for a in(30,150,210,330): lantern(pol(a,12.95,-.62)*V(1,1,1),a,'lamp','snow')
for i in range(22):
    a=rng.uniform(0,360);r=rng.uniform(15.5,23)
    if adiff(a,180)<14: continue
    p=pol(a,r);s=rng.uniform(.6,2.0);rk(V(p[0],gy(p[0],p[2])+s*.1,p[2]),s,i)
for i in range(22): a=i/22*360+rng.uniform(-6,6);crag(pol(a,rng.uniform(75,150),-48),rng.uniform(30,52),rng.uniform(48,92))
done('summit')
