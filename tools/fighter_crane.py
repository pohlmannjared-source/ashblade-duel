import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from look import *
L=Look('crane');m,j,h,hc=L.m,L.j,L.h,L.hc;hs=L.head;t0=L.body;nk=j['neck'];TOR=['hips','spine','chest']
# ---- the person
L.skin(('head','jaw','neck','eye'),.5);L.face(brow='eyebrow001')
# lacquer half mask
def msk(p):
    q=p-hc;x=np.abs(q[:,0]);o=.0075+.006*np.exp(-(x/.022)**2-((q[:,1]+.060)/.022)**2);d=np.abs(hs(p)-o)-.0021;top=-.014+.016*np.exp(-(x/.015)**2)+.22*np.maximum(x-.032,0)
    d=smax(d,q[:,1]-top,.002);d=smax(d,-(q[:,2]-(-.008+.35*np.maximum(-q[:,1]-.06,0))),.003);d=smax(d,-(q[:,1]+.128),.003)
    rd=sum(np.exp(-((q[:,1]+y0+k*x)/.0034)**2) for y0,k in((.050,.22),(.066,.31),(.082,.40)));return d-.0022*rd*ss(.055,.012,x)-.0020*np.exp(-((q[:,1]-top+.004)/.003)**2)
m.sdf(msk,hc+V(-.1,-.135,-.03),hc+V(.1,.025,.14),.0027,'lacquer','head',tris=11000)
for x in(1,-1):
    P,_=surf_loop(hs,hc+V(0,-.030,.012),(0,1,0),(x,0,0),3,off=.011);m.add(dome(P[0],V(x,0,.1),.008,.7,12,3),'gold','head')
# hair: a dark scalp, layers of locks swept back into a high tail
def on_head(P,o):
    for _ in range(4): P=P-(hs(P)-o)[:,None]*nrm(grad(hs,P))
    return P
def line(a): a=np.abs(a);return .062-.026*ss(.70,1.2,a)-.078*ss(1.95,2.45,a)   # height of the hairline by angle
def scalp(p): q=p-hc;a=np.arctan2(q[:,0],q[:,2]);return smax(hs(p)-.0035,line(a)+.004-q[:,1],.004)
m.sdf(scalp,hc+V(-.11,-.09,-.17),hc+V(.11,.15,.12),.0046,'scalp','head',tris=5000)
knot=hc+V(0,.098,-.095);cl=[];rg=np.random.default_rng(5)
for lay,(n,w,o) in enumerate(((64,.030,.0060),(70,.024,.0105),(46,.017,.0150))):
    for i in range(n):
        a=((i+.5)/n*2-1)*math.pi*.98+rg.normal()*.05;y=line(np.array(a))+rg.uniform(-.004,.010)+.022*lay*rg.random();st=hc+V(math.sin(a)*.12,y,math.cos(a)*.13);md=st*.42+knot*.58+V(math.sin(a)*.05,.045*max(0,math.cos(a))+.012,0);P=spline([st,st*.8+md*.2,md,knot],14);t=np.linspace(0,1,14)
        P=on_head(P,o*np.minimum(1,.25+t*4)+.004*np.sin(t*3.1)*rg.random());P[-3:]=lerp(P[-3:],knot+rg.normal(size=3)*.006,np.array([.35,.7,1])[:,None]);cl.append(lock(P,w*rg.uniform(.8,1.2),nrm(grad(hs,P)),rg.integers(0,3),.04,taper=.3,v1=.62))
groom(m,cl,'head')
tb=knot+V(0,.010,-.022);bn=[]
for k in range(4): bn.append(tube([knot+V(0,-.004,.004)+nrm(V(0,.4,-1))*(.008*k)+(V(1,0,0)*math.cos(a)+V(0,1,.4)*math.sin(a))*.0215 for a in np.linspace(0,6.283,30)],.0052,7,cap=False))
m.add(merge(bn),'cloth_red','head')
pin=[tb+V(x,.012*x/.09,.004) for x in np.linspace(-.095,.095,9)];m.add(tube(pin,[.0015,.0025,.003,.003,.003,.003,.0035,.005,.007],10),'gold','head');m.add(dome(pin[-1],V(1,.2,0),.011,1,14,5),'jade','head')
for i in range(3): p=pin[-1]+V(.004,-.004-.018*i,.0);m.add(ball(p+V(0,-.014,0),.0045,8,6),'jade' if i<2 else 'gold','head')
pt=[tb,tb+V(0,.004,-.060),tb+V(0,-.085,-.105),tb+V(0,-.21,-.118),tb+V(0,-.34,-.112),tb+V(0,-.48,-.100)];hb=m.chain('pony','head',pt,kind='hair',stiff=.05);cl=[]
for i in range(58):
    a=rg.uniform(0,6.28);r=math.sqrt(rg.random());P=spline(pt,18);t=np.linspace(0,1,18);sp=(.014+.026*np.sin(np.minimum(t*2.4,1.7))+.012*t)*r;tw=a+t*1.0;off=np.stack([np.cos(tw)*sp,np.sin(tw)*sp*.35,np.sin(tw)*sp*.8],1);P=P+off+rg.normal(size=(1,3))*.016*t[:,None]**2;P[:,1]+=rg.uniform(-.03,.10)*t**2
    cl.append(lock(P,rg.uniform(.020,.034),off+V(0,.3,-.4)*.004+V(1e-4,0,0),rg.integers(0,4),.3,taper=.35))
groom(m,cl,hb,k=.03)
for x in(1,-1):
    p0=hc+V(.058*x,.066,.066);lp=[p0,p0+V(.026*x,-.040,.026),p0+V(.034*x,-.115,.024),p0+V(.028*x,-.205,.018)];lb=m.chain('lock'+('L' if x>0 else 'R'),'head',lp,kind='hair',stiff=.12)
    groom(m,[lock(spline(lp,14)+rg.normal(size=(1,3))*.006*np.linspace(.2,1.6,14)[:,None],rg.uniform(.012,.020),V(x,0,.7),rg.integers(1,4),.3,taper=.3) for _ in range(6)],lb,k=.02)
fr=[]
for i in range(26):   # a loose parting: strands fall to both sides of the face
    sd=1 if i%2 else -1;k=rg.random();x=sd*(.006+.040*k);p0=on_head((hc+V(x,.080-.010*k,.09))[None],.007)[0];l=rg.uniform(.75,1.2)
    fr.append(lock(spline([p0,p0+V(sd*.010,.006,.016),p0+V(sd*(.022+.012*k),-.026*l,.022-.010*k),p0+V(sd*(.034+.014*k),-.072*l,.012-.026*k),p0+V(sd*(.036+.018*k),-.120*l,.006-.036*k)],14)+rg.normal(size=(1,3))*.003*np.linspace(0,1.5,14)[:,None],rg.uniform(.007,.015),V(sd*(.3+k),.2,1),rg.integers(1,4),.22,taper=.25))
groom(m,fr,'head')
# ---- clothes: light shirt at the collar, dark coat with gathered sleeves
P,D=surf_loop(t0,nk+V(0,.018,.004),nrm(V(0,1,.28)),(0,0,-1),60,off=.006,rmax=.14);m.add(band(P,D,.046,.004,7,closed=True),'cloth_light',['neck','chest']);m.add(band(P+D*.003+V(0,.004,0),D,.040,.004,7,closed=True),'cloth_mid',['neck','chest'])
vx=lambda y:np.maximum((y-1.245)*.36,0)
sv,sF,(sn,sW)=L.jacket(None,None,ease=.004,sleeve=.004,cuff=.10,hem=1.16,belt=1.15,let_out=.02,frames=6,parts=1,puff=0)
sF=[f for f in sF if all(sv[i][2]>.03 and abs(sv[i][0])<vx(sv[i][1])+.035 and sv[i][1]>1.2 for i in f)];m.add((sv,sF,np.stack([sv[:,0],sv[:,1]],1)),'cloth_light',(sn,sW))
L.jacket('cloth_dark',None,ease=.016,sleeve=.018,puff=.012,cuff=.68,hem=.975,belt=1.075,let_out=.09,opening=lambda v:(v[:,2]>nk[2]-.01)&(np.abs(v[:,0])<vx(v[:,1])-.004)|(v[:,1]>nk[1]-.002))
robe=L.over()
for x in(1,-1):   # lapels, right over left
    ys=np.linspace(nk[1]-.020,1.05,34);xs=np.where(ys>1.245,vx(ys)+.006,(ys-1.245)*.60+.006)*x;P=np.stack([xs,ys,np.full(34,.32)],1)
    for _ in range(60): P[:,2]-=np.clip(robe(P)-(.006 if x>0 else .003),-.01,.02)*.9
    z=nk[2];back=[V(0,nk[1]+.012,z-.080),V(.040*x,nk[1]+.012,z-.066),V(.066*x,nk[1]+.006,z-.022),V(.072*x,nk[1]-.004,z+.018)];P=spline(np.concatenate([spline(np.array(back),9),P[2:]])[::3],70);N=nrm(grad(t0,P)*V(1,.4,1));m.add(band(P,N,.044,.0052,9),'trim',['chest','spine','hips','neck'],mask=1);m.add(band(P+N*.0036,N,.012,.0045,3),'cloth_red',['chest','spine','hips','neck'])
for i,(y,w,o) in enumerate(((1.105,.050,.014),(1.075,.052,.019),(1.045,.050,.015))):
    P,D=surf_loop(robe,(0,y,0),(0,1,0),(0,0,-1),96,off=o,tilt=lambda a,i=i:.007*np.sin(a*2+i*2));P=P+D*(.0022*np.sin(np.linspace(0,75,96)))[:,None];m.add(band(even(P,2),D,w,.006,11,closed=True),'cloth_red',['hips','spine'])
P,D=surf_loop(robe,(0,1.075,0),(0,1,0),(0,0,-1),96,off=.030);P=even(P,3);m.add(band(P,D,.026,.004,5,closed=True),'leather','spine')
for a in range(0,96,6): m.add(dome(P[a]+D[a]*.003,D[a],.0045,.7,8,3),'gold','spine')
bz=P[48][2];m.add(shell(lambda u,v:np.stack([(u-.5)*.066,1.075+(v-.5)*.05,bz+.006+.006*np.cos((u-.5)*3)],-1),13,9,.005,.003,ref=(0,1.075,0)),'gold','spine');m.add(dome(V(0,1.075,bz+.014),V(0,0,1),.013,.7,18,5),'jade','spine');m.add(tube([V(math.cos(a)*.017,1.075+math.sin(a)*.017,bz+.015) for a in np.linspace(0,6.283,24)],.0025,6,cap=False),'gold','spine')
P,D=surf_loop(robe,(0,1.265,0),nrm(V(.62,1,.0)),(0,0,-1),100,off=.010);P=even(P,14);m.add(band(P,D,.034,.005,5,closed=True),'leather',TOR);m.add(band(P+D*.002,D,.024,.0052,3,closed=True),'leather',TOR)
for a in range(0,100,5): m.add(dome(P[a]+D[a]*.006,D[a],.0038,.8,8,3),'gold',TOR)
c=P[45]+D[45]*.009;m.add(shell(lambda u,v:c+np.stack([(u-.5)*.05,(v-.5)*.044+(u-.5)*-.03,0*u],-1),9,7,.004,.003,ref=c-V(0,0,.1)),'steel','chest')
for a in(32,35,38):
    p=P[a]+D[a]*.012;m.add(tube([p+V(.012,.055,.0),p+V(0,.0,.002),p-V(.012,.055,0)],[.0035,.009,.001],8,flat=.3,up=D[a]),'steel','chest');m.add(rope([p+V(.012,.055,0)+V(math.cos(t)*.008,math.sin(t)*.008,0) for t in np.linspace(0,6.283,14)],.0025,2,4,5),'cloth_red','chest')
# ---- coat skirts, short overskirts and front tab, all really draped
K=L.hang(1.055,.72,.21,stiff=.10)
K.panel(12,176,'cloth_dark','cloth_red',off=.012,full=.10,folds=.011,nu=76,nv=46,seed=1,hemf=lambda x:-.05*(x<-.7)*0+.03*x);K.panel(-176,-12,'cloth_dark','cloth_red',off=.012,full=.10,folds=.011,nu=76,nv=46,seed=2,hemf=lambda x:-.03*x)
K.panel(36,150,'cloth_mid','cloth_mid',v1=.50,off=.030,full=.08,folds=.007,nu=50,nv=24,seed=3,edge=(0,0,1));K.panel(-150,-36,'cloth_mid','cloth_mid',v1=.50,off=.030,full=.08,folds=.007,nu=50,nv=24,seed=4,edge=(0,0,1))
zt=lambda v:K.at(np.zeros(1),np.array([v]),.028)[0][2]
m.chain('tab','hips',[V(0,1.05-.56*v,zt(v*.78)) for v in np.linspace(0,1,4)],kind='skirt',stiff=.08);tk=['tab_0','tab_1','tab_2']
def tw(v): d=1.05-v[:,1];return tk+['hips'],np.stack([np.interp(d,[0,.093,.28,.467],[0,1,0,0]),np.interp(d,[.093,.28,.467],[0,1,0]),np.interp(d,[.28,.467],[0,1]),np.interp(d,[0,.093],[1,0])],1)
ZT=np.array([zt(v) for v in np.linspace(0,.8,30)])
def Tb(u,v): return np.stack([(u-.5)*(.125+.045*v)+.006*np.sin(v*5),1.05-.56*v-.02*np.cos((u-.5)*6)*(v>.96),np.interp(v*.78,np.linspace(0,.8,30),ZT)+.006*np.sin(u*13+v*2)*v],-1)
P,F,u,v=sheet(Tb,24,40);Q=soften(drape(P,F,L.solids,np.clip(1-v*39/2,0,1),30,.10),F,1,.3);uv=cloth_uv(Q,24,40);two_sided(m,Q,F,'cloth_red','cloth_red',tw(Q),uv,.003);n=normals(Q,F);q=Q.reshape(24,40,3);nn=n.reshape(24,40,3)
for sl in((slice(0,3),slice(None)),(slice(-3,None),slice(None)),(slice(None),slice(-6,None)),(slice(None),slice(-9,-7))):
    a,b=q[sl].shape[:2];x=q[sl].reshape(-1,3);G=[tuple(f)[::-1] for f in gridfaces(a,b)];m.add((x+nn[sl].reshape(-1,3)*.0032,G,cloth_uv(x,a,b)),'trim',tw(x),mask=1.)
pp=np.array([K.at(np.array([40.]),np.array([v]),.052+.008*math.sin(v*9))[0] for v in np.linspace(.02,.27,24)]);g=rope(pp,.0042,3,16,6);m.add(g,'cloth_red',K.W(g[0]));q=pp[-1]+V(0,-.022,0);pa=math.radians(40)
g=tube([q+V(math.cos(a)*.023*math.cos(pa),math.sin(a)*.023,-math.cos(a)*.023*math.sin(pa)) for a in np.linspace(0,6.283,30)],.0068,10,cap=False);m.add(g,'jade',K.W(g[0]));g=merge([tube([q+V(math.cos(a)*.006,-.026,math.sin(a)*.006),q+V(math.cos(a)*.010,-.07,math.sin(a)*.01),q+V(math.cos(a)*.013,-.14,math.sin(a)*.013)],[.003,.003,.001],4) for a in np.linspace(0,6.283,20)]);m.add(g,'cloth_red',K.W(g[0]))
# ---- scarf: three loose turns, two long tails
def scarf(p):
    q=p-nk-V(0,.006,.004);a=np.arctan2(q[:,0],q[:,2]);r=np.hypot(q[:,0],q[:,2]*.96);d=1e9
    for i,(y,R,t) in enumerate(((-.018,.098,.027),(.018,.084,.024),(-.046,.116,.024))):
        yy=q[:,1]-y+.012*np.sin(a*2+i*1.9)+.030*np.cos(a);w=np.hypot(r-R,yy*.80)-t;w=w-.0040*np.sin(a*3+q[:,1]*150+i*2+2.0*np.sin(a*2+i))-.0016*np.sin(q[:,1]*260-a*5+i);d=smin(d,w,.005)
    return d*.75
m.sdf(scarf,nk+V(-.17,-.12,-.17),nk+V(.17,.09,.17),.0050,'cloth_red',['chest','neck'],tris=20000)
for k,(x,l) in enumerate(((.035,.64),(-.03,.52))):
    zb=nk[2]-.105;pts=[V(x,1.51,zb),V(x*1.4,1.43,zb-.055),V(x*1.8,1.43-.27*l,zb-.075),V(x*2.1,1.43-.52*l,zb-.08),V(x*2.3,1.43-.77*l,zb-.08),V(x*2.4,1.43-l,zb-.075)];bs=m.chain(f'scarf{k}','chest',pts,kind='scarf',stiff=.02);C=spline(pts,64)
    S=lambda u,v:np.stack([np.interp(np.clip(v,0,1),np.linspace(0,1,64),C[:,i]) for i in range(3)],-1)+np.stack([(u-.5)*(.07+.075*v),0*u,.011*np.sin(u*12+v*6+k)*(1-.3*v)+.006*np.sin(u*25+v*11)],-1)
    P,F,u,v=sheet(S,18,44);uv=cloth_uv(P,18,44);two_sided(m,P,F,'cloth_red','cloth_red',m.auto(P,bs,.03),uv,.003);x_=P.reshape(18,44,3)[:,-7:].reshape(-1,3)
    for s_ in(1,-1): m.add((x_+V(0,0,.0022*s_),[f[::s_] for f in [tuple(f) for f in gridfaces(18,7)]],cloth_uv(x_,18,7)),'trim',m.auto(x_,bs,.03),mask=1.)
    fr=[tube([p,p+V(rg.normal()*.004,-.018,0),p+V(rg.normal()*.008,-.040,0)],[.0016,.0014,.0006],4) for p in P.reshape(18,44,3)[:,-1]];g=merge(fr);m.add(g,'cloth_red',m.auto(g[0],bs,.03))
# ---- arms
st=len(m.parts);ua,el,wr=j['ua'],j['el'],j['wr'];HA=lambda x,y,z:wr+AR@V(x,y,z)
L.skin(('hand',)+FING+('fotw',),.5,'leather',.0016,'.L')
fr=lambda t,g:lerp(.050,.036,(t-.3)/.7)+.0006*np.cos(g*9)
P=[el+(wr-el)*t for t in np.linspace(.26,.99,10)];m.add(tube(P,[float(fr(t,0))+.0012+.0018*(k%2) for k,t in enumerate(np.linspace(.26,.99,10))],26,cap=False,up=BK),'leather','fotw.L')
limb_shell(m,el,wr,.34,.95,-62,62,lambda t,g:fr(t,g)+.004,'steel','fotw.L',20,10,.0045,.003,face=BK);limb_shell(m,el,wr,.40,.89,-14,14,lambda t,g:fr(t,g)+.0095-.02*np.abs(g)**1.5,'gold','fotw.L',8,12,.003,.0015,face=BK,mask=1)
for t in(.38,.52,.66,.80,.92):
    P=[el+(wr-el)*t+(fr(np.array(t),0)+.0035)*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,30)];N=nrm(np.array(P)-(el+(wr-el)*t));m.add(band(P,N,.011,.0042,3,closed=True),'leather','fotw.L');m.add(dome(P[15]+N[15]*.004,N[15],.005,.7,8,3),'gold','fotw.L')
hf=field(h.v,[f for f in L.F if h.v[f[0],0]>wr[0]-.05],h=.005,pad=.03)
def plate(u,v):
    P=np.stack([.016+.066*v,.05+0*u,(u-.5)*(.060+.018*v)],-1).reshape(-1,3)@AR.T+wr
    for _ in range(30): P=P-BK*(np.clip(hf(P)-.006,-.01,.02)*.8)[:,None]
    return P.reshape(np.shape(u)+(3,))
m.add(shell(plate,9,8,.0035,.002,ref=wr),'steel','hand.L')
for f in(2,3,4,5): m.add(dome(j[f'f{f}1']+BK*.012,BK*.8+D45*.4,.0095,.7,10,4),'steel','hand.L')
# ---- legs
L.trousers('cloth_mid',end=.40,puff=.020,let_out=.16);boot=L.boots(top=.43)
kn,an,to=j['kn'],j['an'],j['to']
L.wraps(boot,'cloth_light',np.linspace(.40,.15,11))
for y in(.385,.27,.165):
    P,D=surf_loop(boot,L.shin(y),(0,1,0),(0,0,-1),40,off=.007,rmax=.14);m.add(band(P,D,.016,.004,5,closed=True),'leather','shin.L');m.add(shell(lambda u,v:P[10]+np.stack([.004+0*u,(v-.5)*.024,(u-.5)*.026],-1),6,6,.003,.002,ref=L.shin(y)),'gold','shin.L')
for t in(.2,.55): P,D=surf_loop(boot,an+(to-an)*t+V(0,.004,.005),(0,.25,1),(0,-1,0),40,off=.003,rmax=.12);m.add(band(P,D,.015,.004,5,closed=True),'leather','foot.L')
limb_shell(m,kn,an,-.13,.12,-60,60,lambda t,g:.080-.25*(t)**2+.010*np.cos(g),'steel','shin.L',18,9,.0045,.003,face=V(0,0,1));limb_shell(m,kn,an,.13,.64,-46,46,lambda t,g:lerp(.066,.056,t)+.007*np.cos(g*2),'steel','shin.L',18,12,.0042,.003,face=V(0,0,1));limb_shell(m,kn,an,.17,.59,-9,9,lambda t,g:lerp(.066,.056,t)+.0125,'gold','shin.L',6,12,.003,.0015,face=V(0,0,1),mask=1)
tr=[p for p in m.parts[st:] if p['mat']=='cloth_mid'];m.parts=[p for p in m.parts if not any(p is q for q in tr)];m.mirror(st);m.parts+=tr
# ---- one steel shoulder
for i in range(5):
    t0_,r0=-.20+i*.15,.090-.004*i;limb_shell(m,ua,el,t0_,t0_+.20,-84,84,lambda t,g,t0_=t0_,r0=r0:r0+.012*(t-t0_)/.2,'steel' if i else 'gold','uptw.L',28,5,.004,.003,face=nrm(V(.7,.72,.0)),mask=1 if i==0 else 0)
    for a in(-70,-35,0,35,70): f=nrm(V(.7,.72,0));y=np.cross(D45,f);n=f*math.cos(math.radians(a))+y*math.sin(math.radians(a));m.add(dome(ua+D45*(t0_+.17)*.264+n*(r0+.014),n,.0042,.8,8,3),'gold','uptw.L')
finish2(m,'crane')
