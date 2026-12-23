import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from look import *
from kit import finish
# Shi Gu, the Grave Warden: a giant in burial wrappings, a broken cangue on the shoulders, rusted chains, spirit tablets at the belt
SC=1.13;LK=Look('warden');m,j,h,hc=LK.m,LK.j,LK.h,LK.hc;hs=LK.head;nk=j['neck'];rng=np.random.default_rng(11)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
ua,el,wr,th,kn_,an,to=(j[k] for k in('ua','el','wr','th','kn','an','to'));EX=j['eye'][0]
# ---- head: dark hollow face, wound in linen, eyes burning in the gap
def sku(p):
    q=p-hc;x=np.abs(q[:,0]);qq=np.stack([x,q[:,1],q[:,2]],1);d=hs(p)-.002
    d=smax(d,-ell(qq,(EX,.006,.098),(.021,.013,.030)),.008);return smax(d,-ell(qq,(.040,-.048,.070),(.018,.022,.014)),.012)
m.sdf(sku,hc+V(-.11,-.17,-.16),hc+V(.11,.14,.14),.0042,'void','head',tris=7000)
for x in(1,-1): m.add(dome(hc+V(EX*x,.006,.078),V(0,0,1),.0082,.7,14,5),'glow','head')
wind=lambda p:hs(p)-.006
loops=[(.128,.18,.0),(.108,-.12,.5),(.088,.16,1.),(.070,-.10,2.),(.052,.06,.5),(-.031,-.05,1.),(-.040,.14,2.),(-.060,-.13,3.),(-.082,.09,.7),(-.104,-.08,1.7),(-.126,.06,2.4)]
for i,(y,s_,ph) in enumerate(loops):
    ax=nrm(V(s_*.8,1,.10*math.sin(ph*3)));P,D=surf_loop(wind,hc+V(0,y,-.006),ax,(0,0,-1),56,off=.004+.0022*(i%3),rmax=.17,tilt=lambda a,ph=ph:.004*np.sin(2*a+ph));m.add(band(even(P,2),D,.030+.004*math.sin(ph),.0032,7,closed=True),'cloth_light' if i%4 else 'cloth_mid',SK if y<-.09 else 'head')
P,D=surf_loop(wind,hc+V(.062,.03,-.02),nrm(V(1,.12,.1)),(0,-1,0),56,off=.010,rmax=.19);m.add(band(even(P,2),D,.027,.0032,7,closed=True),'cloth_mid','head')
# bared teeth where the linen has torn
for i in range(9): x=(i-4)*.0068;m.add(tube([hc+V(x,-.055-.0012*abs(i-4),.098-.0018*abs(i-4)**1.5),hc+V(x,-.071-.0012*abs(i-4),.097-.0018*abs(i-4)**1.5)],[.0033,.0022],6),'bone','head')
# loose ends of linen
for k,(p0,d,l) in enumerate(((hc+V(.085,.02,-.06),V(.4,-1,-.5),.34),(hc+V(-.075,-.05,-.075),V(-.3,-1,-.6),.44),(hc+V(.02,.06,-.115),V(.05,-1,-.7),.30))):
    d=nrm(d);pts=[p0+d*l*f for f in(0,.33,.66,1)];b=m.chain(f'lin{k}','head',pts,kind='hair',stiff=.03);sd=nrm(np.cross(d,V(0,0,1)))
    S=lambda u,v,p0=p0,d=d,l=l,sd=sd,k=k:p0+d*(v*l*(1-.10*np.abs(u-.5)*np.sin(u*17+k)))[...,None]+sd*((u-.5)*.030*(1-.3*v))[...,None]+V(0,0,1)*(.006*np.sin(v*8+k))[...,None];m.add(shell(S,7,20,.0024,ref=p0+V(0,0,.3)),'cloth_light',b,k=.02)
# paper charm hanging over the brow
c0=hc+V(.0,.092,.116);b=m.chain('charm','head',[c0,c0+V(0,-.030,.008),c0+V(.002,-.07,.008)],kind='hair',stiff=.2);tg=lambda u,v:c0+np.stack([(u-.5)*.040,-.074*v,.004+.007*np.sin(v*3)+.003*np.cos((u-.5)*3)],-1);m.add(shell(tg,8,12,.0014,ref=c0-V(0,0,.2)),'paper',b+['head'],k=.02)
for a_,b_ in(((.2,.12),(.8,.12)),((.5,.08),(.5,.62)),((.25,.30),(.75,.27)),((.3,.46),(.7,.44)),((.25,.66),(.75,.62)),((.30,.66),(.26,.88)),((.70,.62),(.76,.86)),((.3,.88),(.7,.86))): P=tg(np.linspace(a_[0],b_[0],6),np.linspace(a_[1],b_[1],6))+V(0,0,.0018);m.add(tube(P,.0019*np.array([.6,1,1,.9,.9,.5]),5,flat=.4,up=V(0,0,1)),'ink',b+['head'],k=.02)
# ---- hood of the shroud, thrown back over a hunched neck
def hood(u,v):
    v=np.maximum(v,0);a=np.radians(-134+268*u);f=ss(0,.42,v);r=.142*np.sqrt(np.clip(v/.36,0,1)+1e-6)+.105*ss(.40,1,v)+.007*np.sin(a*5+v*5)*f+.010*np.sin(a*9+2)*ss(.5,1,v)
    y=.172-.022*f-.33*np.maximum(v-.12,0)**1.12+.022*np.sin(a*9+1)*v**4+.012*np.sin(a*23)*v**6;z=lerp(.092,-.022,ss(0,.40,v)**.8)
    return hc+np.stack([np.sin(a+np.pi)*r,y,np.cos(a+np.pi)*r*(.92-.06*v)+z],-1)
g=shell(hood,60,30,.0060,.002,ref=hc-V(0,.05,0));m.add(g,"cloth_dark",["head","neck","chest","clav.L","clav.R"],k=.05)
for e_ in(0.,1.): m.add(tube(hood(np.full(24,e_),np.linspace(.01,.62,24)),.0072,7),'cloth_mid','head')
# ---- body under linen and rags
LK.jacket('cloth_mid',None,ease=.010,sleeve=.014,puff=.008,cuff=.50,hem=.985,belt=1.075,let_out=.10,crease=1.3);robe=LK.over();tors=lambda p:smax(robe(p),np.abs(p[:,0])-.225,.02);t0=lambda p:tors(p)-.010
for i,(y,tx,tz,mt) in enumerate(((1.40,.62,.05,0),(1.37,-.55,.08,0),(1.33,.48,-.05,1),(1.295,-.42,.05,0),(1.255,.30,.1,0),(1.215,-.26,-.06,1),(1.175,.18,.05,0),(1.135,-.14,.06,0))):
    P,D=surf_loop(tors,(0,y,0),nrm(V(tx,1,tz)),(0,0,-1),110,off=.007+.0025*(i%3),tilt=lambda a,i=i:.006*np.sin(a*3+i));m.add(band(even(P,3),D,.054,.0042,9,closed=True),'cloth_light' if not mt else 'cloth_mid',SHO)
# ---- the cangue: a prisoner's board, one corner broken away
CR=rot((1,0,0),13)@rot((0,0,1),-5);CC=nk+V(0,.018,.030)
def cang(p):
    q=(p-CC)@CR;x,y,z=q.T;d=box(q,(0,0,.01),(.262,.0175,.205),.012);d=smax(d,.094-np.hypot(x,z+.006),.004)
    n=nrm(V(.75,0,.66));cr=(q@n)-.248+.013*np.sin(z*55)+.007*np.sin(z*130+1);d=smax(d,cr,.003);d=smax(d,.0016-np.abs(x),.002)                    # the break, and the seam of the two halves
    return d+.0012*np.sin(x*62+3*np.sin(z*14))*np.exp(-((np.abs(y)-.0175)/.006)**2)
v,q=sdf_mesh(cang,CC-V(.31,.12,.27),CC+V(.31,.12,.27),.0062);v,q=decimate(v,q,.5);m.add((v,q),'wood','chest')
W_=lambda x,y,z:CC+CR@V(x,y,z)
for x in(-.17,.12):
    for s_ in(1,-1): m.add(shell(lambda u,v,x=x,s_=s_:np.stack([x+(u-.5)*.044,s_*.0195+0*u,-.185+.35*v*(1 if x<0 else .86)],-1)@CR.T+CC,4,10,.0040,.001,ref=W_(x,0,0)),'iron','chest')
    for z in(-.165,-.06,.05,.13): m.add(dome(W_(x,.0215,z),CR@V(0,1,0),.0105,.7,10,3),'iron','chest')
m.add(shell(lambda u,v:np.stack([(u-.5)*.075,.0205+0*u,-.155+.07*v],-1)@CR.T+CC,4,4,.010,.002,ref=W_(0,-.1,-.12)),'iron','chest');m.add(tube([W_(.030*math.cos(a),.038+.024*math.sin(a),-.120) for a in np.linspace(-.3,3.44,16)],.0055,8),'iron','chest')
for k,(x,z) in enumerate(((-.075,.150),(-.030,.158),(.040,.152),(-.215,.06),(-.215,-.02),(-.215,-.10))): # carved and painted characters
    for a_,b_ in(((-.013,.014),(.013,.014)),((0,.02),(0,-.018)),((-.012,-.002),(.012,-.001)),((-.004,-.006),(-.014,-.018)),((.004,-.006),(.014,-.018)))[:5-k%2]: m.add(tube([W_(x+a_[0],.0182,z-a_[1]),W_(x+b_[0],.0182,z-b_[1])],[.0024,.0014],5,flat=.5),'ink','chest')
# ---- chains: round the chest, from the cangue, and dragging behind
for ax_,c_,o in((V(.92,1,0),1.315,.022),(V(-.85,1,.05),1.300,.030)): P,D=surf_loop(tors,(0,c_,0),nrm(ax_),(0,0,-1),130,off=o);P=even(P,6);m.add(links(P,.062,.042,.0078,up=D),'iron',SHO)
P,D=surf_loop(tors,(0,1.315,0),nrm(V(.92,1,0)),(0,0,-1),130,off=.03);c=P[65];m.add(tube([c+V(math.cos(a)*.040,math.sin(a)*.040,.020) for a in np.linspace(0,6.283,26)],.0095,8,cap=False),'iron','chest')
for k,(x,z,l) in enumerate(((-.235,.13,.36),(.235,-.10,.48),(-.20,-.17,.62))):
    p0=W_(x,-.015,z);pts=[p0+V(0,-l*f,0) for f in(0,.25,.5,.75,1)];b=m.chain(f'chn{k}','chest',pts,kind='scarf',stiff=.03);m.add(links(spline(pts,40),.056,.038,.0070),'iron',b,k=.02)
    if k<2: e=pts[-1];m.add(turned(e+V(0,-.004,0),(0,-1,0),[(0,.007),(.010,.020),(.030,.026),(.052,.036),(.060,.038),(.061,.030)],16),'gold',b[-1]);m.add(ball(e+V(0,-.066,0),.010,10,6),'iron',b[-1])
# ---- waist: rope, belt, spirit tablets, a soul lantern
for i,(y,o) in enumerate(((1.105,.016),(1.070,.020),(1.035,.016))): P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),84,off=o,tilt=lambda a,i=i:.010*np.sin(a*2+i*2));m.add(band(P,D,.044,.0062,9,closed=True),'cloth_dark',['hips','spine'])
P,D=surf_loop(t0,(0,1.075,0),(0,1,0),(0,0,-1),120,off=.036,tilt=lambda a:.012*np.sin(a+1));m.add(rope(P,.0175,3,20,8),'rope','hips');fz=P[60][2]
m.add(rope(spline([V(-.05+math.cos(a)*.046,1.075+math.sin(a*2)*.026,fz+.016+.012*math.cos(a*3)) for a in np.linspace(0,6.283,14)],70),.0140,3,8,8),'rope','hips')
K=LK.hang(1.06,.80,.24,stiff=.07);SKW=K.W
for sg in(1,-1):
    K.panel(*sorted((10*sg,179*sg)),'cloth_dark','cloth_dark',off=.012,full=.08,folds=.012,nu=76,nv=48,rag=.05,seed=sg+2,trim=None,hemf=lambda x:.05*np.sin(x*21)+.035*np.sin(x*57+1))
    K.panel(*sorted((22*sg,150*sg)),'cloth_mid','cloth_mid',off=.030,full=.07,folds=.009,nu=60,nv=28,v1=.60,rag=.05,seed=sg+6,trim=None,taper=6,hemf=lambda x:.06*np.sin(x*17+2)+.04*np.sin(x*49))
K.panel(-15,15,'cloth_red','cloth_dark',off=.036,full=.06,folds=.005,nu=22,nv=44,v1=.86,rag=.04,seed=9,trim='trim',trim_w=.022,hemf=lambda x:.03*np.sin(x*13))
for n,a in enumerate((-66,-44,-25,27,48,70)):   # wooden tablets with the names of the dead
    L=.30+.03*math.sin(n*2.1);y0=.085
    def T(u,v,a=a,L=L): return K.at(a+(u-.5)*13.5,y0+v*L/K.n*.98,.046+.012*np.asarray(v))
    g=shell(T,6,10,.013,.0035,ref=(0,.85,0));m.add(g,'wood',SKW(g[0]))
    q=T(np.array([.5]),np.array([0.]))[0];N=nrm(q*V(1,0,1));m.add(tube([q+V(0,.045,0)-N*.012,q+N*.006,q-V(0,.018,0)+N*.008],.0042,6),'cord','hips')
    for vv,w in((.16,.5),(.28,.7),(.40,.45),(.52,.7),(.66,.55),(.80,.7)):
        P=T(np.linspace(.5-w/2,.5+w/2,5),np.full(5,vv)+.01*np.sin(n+vv*9))+N*.0150;g=tube(P,.0034,5,flat=.5,up=N);m.add(g,'paper',SKW(g[0]))
    P=T(np.full(8,.5+.04*math.sin(n)),np.linspace(.12,.86,8))+N*.0150;g=tube(P,.0034,5,flat=.5,up=N);m.add(g,'paper',SKW(g[0]))
p0=V(.245,1.045,.045);pts=[p0,p0+V(.030,-.06,.01),p0+V(.036,-.13,.012),p0+V(.036,-.26,.012)];b=m.chain('lamp','hips',pts,kind='scarf',stiff=.10);m.add(links(spline(pts[:3],14),.030,.020,.0040),'iron',b[0]);c=pts[2]
m.add(turned(c,(0,-1,0),[(0,.008),(.012,.040),(.020,.052),(.026,.046)],6),'iron',b[2]);m.add(turned(c+V(0,-.028,0),(0,-1,0),[(0,.034),(.040,.040),(.085,.033)],12),'glow',b[2]);m.add(turned(c+V(0,-.110,0),(0,-1,0),[(0,.046),(.008,.052),(.018,.040),(.030,.010)],6),'iron',b[2])
for i in range(6): a=i/6*6.283;m.add(tube([c+V(math.cos(a)*.048,-.022,math.sin(a)*.048),c+V(math.cos(a)*.052,-.066,math.sin(a)*.052),c+V(math.cos(a)*.048,-.114,math.sin(a)*.048)],.0042,6),'iron',b[2])
# strips of linen that came undone
for k,(a,l) in enumerate(((95,.62),(-100,.70),(160,.82),(-150,.60),(128,.50))):
    p0=K.at(np.array([a]),np.array([.02]),.045)[0];o=nrm(p0*V(1,0,1));pts=[p0+V(0,-l*f,0)+o*.10*f for f in(0,.25,.5,.75,1)];b=m.chain(f'strip{k}','hips',pts,kind='scarf',stiff=.02);SP=spline(pts,40);sd=np.cross(o,V(0,1,0))
    S=lambda u,v,SP=SP,sd=sd,o=o,k=k:np.stack([np.interp(np.clip(v,0,1)*39,np.arange(40),SP[:,c]) for c in range(3)],-1)+sd*((u-.5)*.046*(1-.25*v))[...,None]+o*(.008*np.sin(v*9+k+u*2))[...,None]+V(0,1,0)*(.035*np.abs(u-.4)*(v>.97))[...,None];m.add(shell(S,7,26,.0026,ref=(0,.7,0)),'cloth_light',b,k=.03)
# ---- arms, left then mirrored
LK.trousers('cloth_dark',ease=.014,puff=.018,end=.40);legpart=m.parts.pop();st=len(m.parts)
LK.hands('cloth_light',off=.0032);armax=lambda t:lerp(el,wr,t);bf=LK.body
for i in range(9):     # forearm and hand wound tight
    t=.02+.115*i;P,D=surf_loop(bf,armax(t),nrm(D45+V(0,0,.16*(-1)**i)),(0,0,1),32,off=.007+.002*(i%2),rmax=.10);m.add(band(P,D,.034,.0036,6,closed=True),'cloth_light' if i%3 else 'cloth_mid','fotw.L' if i>1 else 'foarm.L')
for i in range(4): t=.44+.13*i;P,D=surf_loop(bf,lerp(ua,el,t),nrm(D45+V(0,0,.14*(-1)**i)),(0,0,1),34,off=.011+.002*(i%2),rmax=.12);m.add(band(P,D,.038,.0038,6,closed=True),'cloth_light' if i%2 else 'cloth_mid','uparm.L')
for i in range(3): P,D=surf_loop(LK.handfield(),wr+D45*(.030+.022*i),nrm(D45+V(0,0,.25*(-1)**i)),(0,0,1),30,off=.004,rmax=.075);m.add(band(P,D,.024,.003,5,closed=True),'cloth_light' if i!=1 else 'cloth_mid','hand.L')
P,D=surf_loop(bf,armax(.80),D45,(0,0,1),36,off=.018,rmax=.11);m.add(band(P,D,.062,.0110,7,closed=True),'iron','fotw.L')   # shackle
for s_ in(-1,1): m.add(tube(P+D45*.031*s_+D*.004,.0066,7,cap=False),'iron','fotw.L')
for i in range(0,36,6): m.add(dome(P[i]+D[i]*.010,D[i],.0085,.7,9,3),'iron','fotw.L')
q0=P[18]+D[18]*.012;pts=[q0,q0+nrm(V(.1,-1,-.1))*.09,q0+nrm(V(.1,-1,-.1))*.18,q0+nrm(V(.1,-1,-.1))*.27];b=m.chain('cuffL','fotw.L',pts,kind='scarf',stiff=.03);cuff=(links(spline(pts,24),.044,.030,.0056),b)
# a slab of old grave timber over the shoulder
F_=nrm(V(.66,.75,0))
for i in range(3): limb_shell(m,ua+V(.012,-.006,0),el+V(.012,-.006,0),-.34+.24*i,-.02+.24*i,-74+4*i,74-4*i,lambda t,g,i=i:.112-.008*i+.030*(t-(-.34+.24*i))+.006*np.cos(g*2),'wood' if i!=1 else 'iron','uparm.L',18,6,.0110,.003,face=F_)
yy=np.cross(D45,F_)
for a in(-58,-20,20,58): n=F_*math.cos(math.radians(a))+yy*math.sin(math.radians(a));m.add(tube([ua+D45*.02+n*.118,ua+D45*.02+n*.146-D45*.004,ua+D45*.018+n*.185-D45*.012],[.0095,.0070,.0008],8),'iron','uparm.L')
LK.legstart=len(m.parts);f=LK.boots('cloth_mid','leather',.44,fat=.012);LK.wraps(f,'cloth_light',np.linspace(.41,.15,9),w=.036,tilt=.020)
for t in(.12,.36,.60,.82): P,D=surf_loop(f,an+(to-an)*t+V(0,.004,.005),(0,.25,1),(0,-1,0),40,off=.003,rmax=.13);m.add(band(P,D,.028,.004,5,closed=True),'cloth_light','foot.L')
P,D=surf_loop(f,LK.shin(.165),(0,1,0),(0,0,-1),40,off=.014,rmax=.15);m.add(band(P,D,.056,.010,7,closed=True),'iron','shin.L');[m.add(dome(P[i]+D[i]*.009,D[i],.008,.7,9,3),'iron','shin.L') for i in range(0,40,8)]
for i,y in enumerate((.80,.74)): P,D=surf_loop(bf,lerp(th,kn_,(th[1]-y)/(th[1]-kn_[1])),(0,1,.1*(-1)**i),(0,0,-1),44,off=.026,rmax=.17);m.add(band(P,D,.042,.004,6,closed=True),'cloth_mid','thigh.L')
m.mirror(st)
m.add(cuff[0],'iron',cuff[1],k=.02);MX=V(-1,1,1);b=m.chain('cuffR','fotw.R',[p*MX for p in pts],kind='scarf',stiff=.03);v,F,*u=cuff[0];m.add((v*MX,[tuple(f_[::-1]) for f_ in F],*u),'iron',b,k=.02)
m.parts.append(legpart)
finish(m,SC,'warden')
