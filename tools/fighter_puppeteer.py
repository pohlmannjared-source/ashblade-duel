import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
# Mo Lian, the Hollow Puppeteer: cracked porcelain face, black and violet layers, a jointed wooden arm, a chain wound round the body
SC=1.055;W=.86;m=Model('Puppeteer');j=rig(m,1.0,W)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
ua,el,wr=(j[k] for k in('ua','el','wr'));MX=V(-1,1,1)
sk=Skirt(m,1.05,.93,.140,.120,.116,.150,stiff=.05)
# ---- head: darkness inside a porcelain face
h0,hc=head_sdf(j);hs=lambda p:h0((p-hc)*V(1.08,1.0,1.02)+hc)*.94
m.sdf(cut(hs,(V(0,1.50,0),V(0,-1,0))),(-.1,1.49,-.13),(.1,1.86,.13),.0038,'void',SK,tris=8000)
for x in(1,-1): e=hc+V(.0300*x,.004,.0735);m.add(dome(e,V(0,0,1),.0105,.9,14,6),'void','head');m.add(dome(e+V(0,0,.0070),V(0,0,1),.0052,.6,12,3),'glow','head')
def face(p):
    q=p-hc;x=np.abs(q[:,0]);qq=np.stack([x,q[:,1],q[:,2]],1);d=un(.024,hs(p),ell(qq,(0,-.018,.050),(.054,.086,.050)),ell(qq,(.034,-.030,.058),(.024,.024,.026)))
    d=smin(d,rc(qq,(0,.022,.093),(0,-.022,.110),.0050,.0075),.014);d=smin(d,ell(qq,(.0,-.0545,.1005),(.0150,.0042,.008)),.004);d=smin(d,ell(qq,(.0,-.0635,.0990),(.0120,.0048,.008)),.004);return smin(d,ell(qq,(0,-.090,.080),(.016,.012,.016)),.016)
def msk(p):
    q=p-hc;x=np.abs(q[:,0]);y=q[:,1];z=q[:,2];qq=np.stack([x,y,z],1);d=np.abs(face(p)-.0075)-.0026
    d=smax(d,y-.074-.0*x,.003);d=smax(d,-(z-(.010+.18*np.maximum(y,0))),.003);d=smax(d,-(y+.114),.003)
    d=smax(d,-ell(qq,(.0320,.0030,.095),(.0185,.0050,.05),rot((0,0,1),-9)),.0025);d=smax(d,-ell(qq,(0,-.0588,.11),(.0125,.0011,.05)),.0012)
    g=np.stack([q[:,0]-.047,y+.046,z*0],1);a=np.arctan2(g[:,1],g[:,0]);R=.0195+.0055*np.sign(np.sin(a*3.5+.6))*np.abs(np.sin(a*3.5+.6))**.5+.0035*np.sin(a*8)
    return smax(d,np.where(z>.0,R-np.hypot(g[:,0],g[:,1]),-1.),.0008)       # a shard is missing
m.sdf(msk,hc+V(-.09,-.13,-.02),hc+V(.09,.09,.14),.0023,'porcelain','head',tris=22000)
sm=lambda p:face(p)-.0101
for i,(c,d,n) in enumerate([((.032,-.026),(-.2,1,0),9),((.028,-.052),(-1,.1,0),7),((.062,-.024),(.5,1,0),6),((.040,-.070),(-.5,-1,0),4),((-.030,.070),(.3,-1,0),8),((-.060,.020),(1,-.7,0),6)]): crack(m,sm,onto(sm,[hc+V(*c,.11)],0)[0],d,'head',r=.00085,step=.0085,n=n,glow='ink',edge=None,seed=i+4,branch=.45)
def onF(pts,o,k=10): return onto(sm,spline([hc+V(a,b,.11) for a,b in pts],k),o)
for x in(1,-1):
    P=onF([(.012*x,.0085),(.030*x,.0140),(.051*x,.0040),(.060*x,-.004)],.0004,16);m.add(tube(P,.0019*np.sin(np.linspace(.3,3.0,16)),5,flat=.35,up=V(0,0,1)),'ink','head')
    P=onF([(.016*x,.031),(.030*x,.037),(.046*x,.030)],.0003,12);m.add(tube(P,.0036*np.sin(np.linspace(.2,3.0,12)),6,flat=.3,up=V(0,0,1)),'ink','head')
P=onF([(-.032,-.006),(-.033,-.026),(-.032,-.047),(-.033,-.080)],.0003,18);m.add(tube(P,.0030*(1-np.linspace(0,1,18))**.6+.0002,6,flat=.3,up=V(0,0,1)),'paint','head')
P=onF([(-.034,-.030),(-.033,-.040)],.0006,6);m.add(tube(P,[.0006,.0042,.0056,.0056,.0042,.0008],8,flat=.3,up=V(0,0,1)),'paint','head')
for y,r in((-.0540,.0040),(-.0645,.0038)): P=onF([(-.0125,y+.0010),(0,y),(.0125,y+.0010)],-.0008,14);m.add(tube(P,r*np.sin(np.linspace(.15,2.99,14)),7,flat=.5,up=V(0,0,1)),'paint','head')
for dy,r in((.052,.0050),(.063,.0030)): m.add(dome(onF([(0,dy),(0,dy-.001)],0,2)[0],V(0,.1,1),r,.25,12,2),'paint','head')
# ---- hair: straight fringe, long side locks, a black curtain down the back, topknot
def strand(P,r,n=5,e=3.): t=np.linspace(0,1,len(P));return tube(P,r*(1-t**e)+.0003,n,flat=.5)
def cap(p):
    q=p-hc;x=np.abs(q[:,0]);d=smin(hs(p),face(p),.01)-.014-.0022*np.sin(np.arctan2(q[:,0],q[:,1]+.03)*52+6*q[:,2]/.1);return smax(smax(d,(q[:,2]-.030)*.8-(q[:,1]-.030)*1.0,.006),-(q[:,1]+.085),.006)
m.sdf(cap,hc+V(-.11,-.095,-.14),hc+V(.11,.15,.12),.0038,'hair','head',tris=8000)
def lay(P,o):
    f=lambda p:smin(hs(p),face(p),.01)
    for _ in range(3): d=f(P);P=P+nrm(grad(f,P))*np.maximum(o-d,0)[:,None]
    return P
g=[]
for i in range(74):
    x=(i-36.5)/36.5;a=x*1.05;p0=hc+V(math.sin(a)*.030,.112,.012);e=hc+V(math.sin(a)*.088,.030+.004*math.sin(i*2.3)+.012*abs(x)**2,math.cos(a)*.108-.004);P=spline([p0,lerp(p0,e,.45)+V(math.sin(a)*.026,.026,math.cos(a)*.034),e+V(0,.014,.003),e],12);g.append(tube(lay(P,.0165+.002*(i%3)),.0034*np.array([.6,.9,1,1,1,1,1,1,1,.95,.85,.5]),5,flat=.5))
m.add(merge(g),'hair','head')
for x in(1,-1):
    p0=hc+V(.070*x,.066,.040);lp=[p0,p0+V(.020*x,-.05,.014),p0+V(.024*x,-.15,.018),p0+V(.022*x,-.27,.022),p0+V(.018*x,-.40,.024)];lb=m.chain('lock'+('L' if x>0 else 'R'),'head',lp,kind='hair',stiff=.07);g=[]
    for i in range(34): t=np.linspace(0,1,14)[:,None];P=spline(lp,14)+V(rng.normal()*.006,0,rng.normal()*.011)*(.5+.6*t);g.append(strand(P*V(1,1,1)+V(0,rng.uniform(0,.02),0)*t,.0038,5,9.))
    G=merge(g);m.add(G,'hair',lb,k=.02);m.add(rope([p0+V(.024*x,-.155,.018)+V(math.cos(a)*.013,0,math.sin(a)*.020) for a in np.linspace(0,6.283,22)],.0036,3,8,6),'cloth_violet',lb[1])
hp=[hc+V(0,.02,-.108),hc+V(0,-.10,-.130),hc+V(0,-.24,-.150),hc+V(0,-.38,-.155),hc+V(0,-.52,-.155),hc+V(0,-.66,-.15),hc+V(0,-.78,-.145)];hb=m.chain('mane','head',hp,kind='hair',stiff=.04);g=[]
for i in range(190):
    a=rng.uniform(-1,1);t=np.linspace(0,1,20)[:,None];P=spline(hp,20)+V(a*.086,0,.052*abs(a)**1.6)*(1-.30*t)+rng.normal(size=(1,3))*V(.012,0,.010)*t+V(0,.10,0)*rng.random()**2*t;g.append(strand(P,.0062*rng.uniform(.7,1.2),5,5.))
G=merge(g);m.add(G,'hair',hb+['head'],k=.03)
kn=hc+V(0,.135,-.052);g=[]
for i in range(12): a=i/12*6.283;g.append(tube([kn+V(math.cos(a+.6*t)*.034*math.sin(.35+t*2.5),-.018+.066*t,math.sin(a+.6*t)*.030*math.sin(.35+t*2.5)) for t in np.linspace(0,1,9)],[.006,.010,.012,.013,.013,.012,.010,.008,.004],6))
m.add(merge(g),'hair','head');m.add(rope([kn+V(math.cos(a)*.026,-.014,math.sin(a)*.023) for a in np.linspace(0,6.283,24)],.0055,3,9,6),'cloth_violet','head')
# the control bars of a puppet, worn as hairpins, strings still hanging
bars=[(kn+V(-.150,.022,.006),kn+V(.150,.036,-.006)),(kn+V(-.095,.050,.050),kn+V(.095,.010,-.055))]
for a,b in bars: m.add(tube(np.linspace(a,b,9),[.0052,.0072,.0062,.0062,.0070,.0062,.0062,.0072,.0052],8),'wood','head');[m.add(ball(e,.0092,10,6),'gold','head') for e in(a,b)]
for k,(a,l) in enumerate(((bars[0][0],.27),(bars[0][1],.34),(bars[1][0],.20),(bars[1][1],.24))):
    pts=[a+V(0,-l*f,0) for f in(0,.33,.66,1)];b=m.chain(f'str{k}','head',pts,kind='scarf',stiff=.02);m.add(tube(spline(pts,18),.0014,4),'cord',b,k=.02);e=pts[-1]
    m.add(shell(lambda u,v,e=e:e+np.stack([(u-.5)*.022,-.060*v,0*u],-1),5,8,.0014,ref=e-V(0,0,.1)),'paper',b[-1])
    for yy in(.012,.024,.036,.047): m.add(tube([e+V(-.006,-yy,.0022),e+V(.006,-yy-.003,.0022)],.0013,4,flat=.4,up=V(0,0,1)),'ink',b[-1])
# ---- narrow torso, high collar, crossing lapels
t0=torso(j,1.0,W,.0,.92)
def fold(p):
    a=np.arctan2(p[:,0],p[:,2]);y=p[:,1];return .0038*np.sin(y*64+3.0*a+2.2*np.sin(y*17+a*2))*ss(1.40,1.18,y)*ss(.95,1.05,y)+.003*np.sin(a*9+y*24)*ss(1.22,1.08,y)+.002*wob(p,34,3)
def arm(p):
    h,a,L=limb_uv(p,ua,el);s=h/L;d=smin(rc(p,ua-D45*.02,el,.058,.052),rc(p,el,wr-D45*.10,.052,.060),.02);return d-.0048*np.sin(s*26+2.0*np.sin(a*2)+a)*ss(.2,1.0,s)-.003*np.sin(a*4+s*9)
def robe(p):
    R=arm(p*MX);Lf=smax(rc(p,ua-D45*.03,ua+D45*.055,.062,.064)-.004*np.sin(np.arctan2(p[:,2],p[:,1]-1.44)*7),(p-ua-D45*.045)@nrm(D45+V(.10,.05,.0)),.005);return un(.034,t0(p)-.012-fold(p),R,Lf)
m.sdf(cut(robe,(V(0,.985,0),V(0,-1,0)),(V(0,1.552,0),V(0,1,0))),(-.52,.97,-.19),(.36,1.57,.19),.0064,'cloth_dark',SHO+['foarm.R'],tris=32000,k=.024)
for i,(y,o,mt,w) in enumerate(((1.555,.014,'cloth_violet',.060),(1.583,.020,'trim',.012),(1.535,.021,'cloth_dark',.034))): P,D=surf_loop(t0,(0,y,-.014),(0,1,0),(0,0,1),60,off=o,tilt=lambda a:.012*np.cos(a));m.add(band(P,D,w,.005,7,closed=True),mt,['neck','chest'],mask=float(i==1))
for x,o in((1,.0205),(-1,.0165)):
    ys=np.linspace(1.535,1.10,30);P=np.stack([x*(.030-.115*(1.535-ys)/.435*1.0),ys,0*ys],1);z=np.full(30,.3)
    for _ in range(50): z=z-np.clip(t0(np.stack([P[:,0],P[:,1],z],1))-o,-.02,.02)*.8
    P[:,2]=z;P=spline(P[::2],60);N=nrm(grad(t0,P)*V(1,.4,1));m.add(band(P,N,.052,.006,7),'cloth_violet',TOR+['neck']);m.add(band(P+N*.002+V(.019*x,0,0),N,.014,.0068,5),'trim',TOR+['neck'],mask=1)
# broad sash, cord and clasp
for i,(y,o) in enumerate(((1.175,.019),(1.140,.021),(1.105,.023),(1.070,.022),(1.035,.018))): P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),84,off=o);m.add(band(even(P,2),D,.044,.0060,7,closed=True),'cloth_violet',['hips','spine'])
for y in(1.198,1.012): P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),84,off=.024);m.add(band(P,D,.014,.0066,5,closed=True),'trim',['hips','spine'],mask=1)
P,D=surf_loop(t0,(0,1.105,0),(0,1,0),(0,0,-1),100,off=.034);m.add(rope(P,.0100,3,22,7),'cord','spine');c=P[50]+V(0,0,.010);m.add(turned(c,(0,0,1),[(0,.032),(.006,.032),(.009,.026),(.006,.020),(.012,.014)],20),'gold','spine');m.add(dome(c+V(0,0,.006),V(0,0,1),.014,.9,14,5),'jade','spine')
# ---- the chain, wound over one shoulder and round the ribs
tors=lambda p:smax(smin(robe(p),t0(p)-.020,.01),np.abs(p[:,0])-.180,.02)
for ax_,c_,o in((V(.95,1,0),1.300,.014),(V(.80,1,.12),1.262,.016),(V(-.70,1,0),1.290,.024)): P,D=surf_loop(tors,(0,c_,0),nrm(ax_),(0,0,-1),130,off=o);P=even(P,5);m.add(links(P,.040,.027,.0050,up=D),'iron',SHO)
pts=[V(-.10,1.06,.135),V(-.13,.96,.170),V(-.14,.84,.190),V(-.14,.70,.195)];b=m.chain('loose','hips',pts,kind='scarf',stiff=.03);m.add(links(spline(pts,40),.040,.027,.0050),'iron',b,k=.02);m.add(turned(pts[-1],(0,-1,0),[(0,.006),(.012,.015),(.030,.018),(.055,.012),(.085,.001)],12),'iron',b[-1])
# ---- layered robes to the ankle
for sg,o in((1,.030),(-1,.022)):
    sk.cloth(sk.panel(16,177,sg,o,1.0,rag=.018),66,34,'cloth_dark','cloth_violet');sk.cloth(sk.panel(26,140,sg,o+.014,.62,rag=.012,taper=14),44,20,'cloth_violet','cloth_mid');sk.cloth(sk.panel(40,150,sg,o+.026,.30,rag=.008,taper=6),36,12,'cloth_dark','cloth_mid')
sk.cloth(sk.panel(-60,60,1,.006,.94,rag=.02),44,30,'cloth_mid','cloth_mid',None)
F=lambda u,v:sk.at(np.radians((u-.5)*2*(11+3*v)),.0+v*.84,.040+.006*np.sin(u*9)*v);sk.cloth(F,15,24,'cloth_violet','cloth_mid')
# ---- a bow of ribbons behind
for k,(x,l) in enumerate(((.05,.85),(-.06,.70))):
    pts=[V(x*.4,1.10,-.150),V(x*1.2,1.03,-.215)]+[V(x*(1.4+.5*f),1.03-l*f,-.235) for f in(.25,.5,.75,1)];bs=m.chain(f'bow{k}','hips',pts,kind='scarf',stiff=.015);SP=spline(pts,64)
    S=lambda u,v,SP=SP:np.stack([np.interp(np.clip(v,0,1)*63,np.arange(64),SP[:,c]) for c in range(3)],-1)+np.stack([(u-.5)*(.045+.035*v),0*u,.007*np.sin(u*11+v*6)],-1);m.add(shell(S,9,34,.0028,ref=(x,.9,0)),'cloth_violet',bs,k=.03)
    m.add(tube(spline([V(0,1.105,-.140),V(.070*np.sign(x),1.160,-.165),V(.110*np.sign(x),1.11,-.175),V(.060*np.sign(x),1.075,-.165),V(0,1.105,-.150)],26),.0210,10,flat=.45,up=V(0,0,1)),'cloth_violet','hips')
m.add(dome(V(0,1.105,-.158),V(0,0,-1),.026,.8,14,5),'cloth_dark','hips')
# ---- the hanging right sleeve
A0=lerp(el,wr,-.10)*MX;A1=lerp(el,wr,.97)*MX;mid=(A0+A1)/2;dn=nrm(V(-.25,-1,-.12))
pts=[mid+dn*(.03+.42*f) for f in(0,.33,.66,1)];bs=m.chain('sleeve','foarm.R',pts,kind='scarf',stiff=.05)
for z,mt in((.050,'cloth_dark'),(-.050,'cloth_dark'),(.036,'cloth_violet'),(-.036,'cloth_violet')):
    w=1. if abs(z)>.04 else .93
    def S(u,v,z=z,w=w): b=lerp(A0,A1,np.asarray(u)[...,None]);return b+dn*(v*(.46 if w==1 else .485)*(1-.18*(1-u)))[...,None]+V(0,0,1)*(z*(1-.75*v**2)+.008*np.sin(u*8+v*4)*v)[...,None]
    g=shell(S,22,22,.0030,ref=mid+dn*.2);d=np.clip((g[0]-mid)@dn/.45,0,1);wt=np.stack([ss(.16,.0,d),ss(.0,.16,d)*ss(.52,.24,d),ss(.24,.52,d)*ss(.86,.56,d),ss(.56,.86,d)],1);wt/=np.maximum(wt.sum(1,keepdims=True),1e-6);sw=(['foarm.R']+bs,wt);m.add(g,mt,sw)
    if w==1:
        H=shell(lambda u,v,S=S:S(u,.94+.06*v),22,4,.0048,.0008,ref=mid+dn*.2);d=np.clip((H[0]-mid)@dn/.45,0,1);wt=np.stack([ss(.16,.0,d),ss(.0,.16,d)*ss(.52,.24,d),ss(.24,.52,d)*ss(.86,.56,d),ss(.56,.86,d)],1);wt/=np.maximum(wt.sum(1,keepdims=True),1e-6);m.add(H,'trim',(['foarm.R']+bs,wt),mask=1)
P=[A1-D45*MX*.004+(np.array([0,math.cos(a)*.066,math.sin(a)*.056])) for a in np.linspace(0,6.283,36)];m.add(tube(P,.0068,7,cap=False),'cloth_violet','foarm.R')
hf=hand_sdf(j,.96,.0008);o=(wr+V(-.06,-.14,-.07))*MX;m.sdf(lambda p:cut(hf,(wr-D45*.03,-D45))(p*MX),o-V(.19,0,0),o+V(0,.20,.16),.0032,'leather',['hand.R'],tris=6500)
def fa(p): q=p*MX;h,a,L=limb_uv(q,el,wr);return smax(rc(q,el,wr,.040,.029)-.0022*np.sin(h*170+a),np.maximum(.10-h,h-L*1.0),.004)
m.sdf(fa,np.minimum(el*MX,wr*MX)-.06,np.maximum(el*MX,wr*MX)+.06,.0044,'cloth_light','foarm.R',tris=3000)
# ---- the wooden left arm
def seg(a,b,prof,bone,n=22): L=np.linalg.norm(b-a);q=spline(np.array([(h*L,r) for h,r in prof]),44);m.add(turned(a,b-a,[(h,r) for h,r in q],n),'wood',bone)
sh=ua+D45*.030;m.add(ball(sh,.0500,24,14),'wood','uparm.L')
seg(ua,el,[(.16,.030),(.22,.043),(.36,.0485),(.55,.0440),(.74,.0350),(.80,.0310),(.835,.0370),(.875,.0355),(.90,.022)],'uparm.L')
m.add(ball(el,.0410,22,12),'wood','foarm.L');m.add(turned(el-V(0,0,.050),(0,0,1),[(0,.010),(.004,.017),(.010,.018),(.090,.018),(.096,.017),(.100,.010)],16),'iron','foarm.L')
seg(el,wr,[(.10,.022),(.13,.036),(.18,.0425),(.36,.0440),(.60,.0370),(.82,.0290),(.86,.0320),(.90,.0310),(.92,.018)],'foarm.L');m.add(ball(wr,.0255,18,10),'iron','hand.L')
for a,b,t,r,bn in((ua,el,.27,.0465,'uparm.L'),(ua,el,.70,.0375,'uparm.L'),(el,wr,.24,.0455,'foarm.L'),(el,wr,.74,.0330,'foarm.L')):
    c=lerp(a,b,t);R=lambda k,r=r,c=c:[c+r*(AR@V(0,math.cos(x),math.sin(x))) for x in np.linspace(0,6.283,k)];P=R(32);N=nrm(np.array(P)-c);m.add(band(P,N,.017,.0040,5,closed=True),'iron',bn);[m.add(dome(P[i]+N[i]*.0036,N[i],.0036,.8,8,3),'gold',bn) for i in range(0,31,4)]
for k in range(3):     # carved grooves that glow, and a talisman
    x=-.9+k*.9;P=[lerp(el,wr,t)+(.0452-.0085*np.clip((t-.36)/.34,0,1)**1.3)*(AR@V(0,math.cos(x+.35*math.sin(t*14)),math.sin(x+.35*math.sin(t*14)))) for t in np.linspace(.30,.68,18)];m.add(tube(P,.0014,5),'glow','foarm.L')
c=lerp(ua,el,.50);tg=lambda u,v:c+D45*((v-.5)*.095)[...,None]+((np.stack([0*u,np.cos((u-.5)*1.0),np.sin((u-.5)*1.0)],-1)*.0480)@AR.T);m.add(shell(tg,8,8,.0016,ref=c),'paper','uparm.L')
for v0,v1,u0,u1 in((.15,.15,.25,.75),(.35,.32,.3,.7),(.55,.60,.25,.75),(.12,.88,.5,.5),(.80,.76,.3,.7)): P=tg(np.linspace(u0,u1,5),np.linspace(v0,v1,5));P=P+nrm(P-c)*.0022;m.add(tube(P,.0019,5,flat=.4,up=nrm(P-c)[0]),'ink','uparm.L')
m.sdf(cut(hand_sdf(j,1.0,-.0012),(wr+D45*.004,-D45)),wr+V(-.06,-.15,-.07),wr+V(.14,.06,.08),.0030,'wood',['hand.L'],tris=8000)
for z in(.033,.011,-.011,-.032):
    k=1-abs(z-.005)*2
    for x_,y_ in((.088*k+.004,.006),(.120*k,-.026)): m.add(ball(wr+AR@V(x_,y_,z),.0120,12,7),'iron','hand.L')
st=len(m.parts);legs(m,j,'cloth_mid','leather','cloth_violet',bag=.0,sole_='lacquer',stud='gold');m.mirror(st)
finish(m,SC,'puppeteer')
