import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from look import *
from kit import finish
# Qing Luo, the Jade Viper: snakeskin armour, a jade half-mask with fangs, sleeves to the ground, a living snake round the left arm
SC=1.0;LK=Look('viper');m,j,h,hc=LK.m,LK.j,LK.h,LK.hc;hs=LK.head;nk=j['neck'];rng=np.random.default_rng(23)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
ua,el,wr,th,kn_,an,to=(j[k] for k in('ua','el','wr','th','kn','an','to'));EX=j['eye'][0];MX=V(-1,1,1)
LK.skin(('head','jaw','neck','eye'),.5);LK.face(brow='eyebrow009')
# ---- half-mask over nose and mouth, a serpent's jaw
def face(p):
    q=p-hc;x=np.abs(q[:,0]);qq=np.stack([x,q[:,1],q[:,2]],1);d=un(.018,hs(p),ell(qq,(0,-.050,.062),(.046,.052,.050)),rc(qq,(0,-.012,.104),(0,-.040,.122),.0075,.0135));return smin(d,rc(qq,(.018,-.042,.108),(.052,-.034,.066),.010,.006),.012)
def msk(p):
    q=p-hc;x=np.abs(q[:,0]);y=q[:,1];z=q[:,2];qq=np.stack([x,y,z],1);d=np.abs(face(p)-.0065)-.0027
    d=smax(d,y+.008-.012*np.exp(-(x/.012)**2)-.42*np.maximum(x-.038,0),.003);d=smax(d,-(z-(.012-.10*np.maximum(-y-.05,0))),.003);d=smax(d,-(y+.120),.003)
    my=-.066+.10*x-.7*np.maximum(x-.030,0)**1.0*.5;d=smax(d,-np.maximum(np.abs(y-my)-.0036*(1-(x/.052)**2),x-.050),.002)                           # the mouth, drawn back into a smile
    sc=np.sin(x*190)*np.sin((y+.03*z)*210);return d-.0007*np.clip(sc,-.2,1)*ss(.022,.034,x)-.0022*np.exp(-((y-my-.0085)/.0025)**2)*(x<.052)-.0016*np.exp(-((y-my+.0085)/.0025)**2)*(x<.050)-.0018*np.exp(-((x-.008-.18*np.maximum(y+.045,0))/.0022)**2)*(y>-.052)
m.sdf(msk,hc+V(-.09,-.135,-.01),hc+V(.09,.03,.15),.0023,'jade','head',tris=22000)
inn=lambda p:smax(face(p)-.0040,np.abs(p[:,1]-hc[1]+.066)-.010,.003);m.sdf(inn,hc+V(-.06,-.085,.04),hc+V(.06,-.045,.14),.0032,'lacquer','head',tris=1500)
sm=lambda p:face(p)-.0092
for x in(1,-1):
    for a,l,r in((.0125,.026,.0036),(.0245,.013,.0022)): p=onto(sm,[hc+V(a*x,-.060,.12)],-.001)[0];m.add(tube(spline([p,p+V(.001*x,-l*.5,.0045),p+V(-.001*x,-l,.002)],8),r*(1-np.linspace(0,1,8))**.7+.0003,8),'bone','head')
    p=onto(sm,[hc+V(.015*x,-.075,.115)],0)[0];m.add(tube([p,p+V(0,.012,.003)],[.0026,.0003],7),'bone','head')
    P=onto(sm,spline([hc+V((a)*x,b,.10) for a,b in((.010,-.018),(.024,-.022),(.040,-.018),(.056,-.004),(.066,.008))],22),.0008);m.add(tube(P,.0017*np.sin(np.linspace(.4,3.0,22))+.0004,6),'gold','head')
    P=onto(sm,spline([hc+V(a*x,b,.09) for a,b in((.050,-.060),(.056,-.076),(.046,-.094),(.026,-.106))],18),.0008);m.add(tube(P,.0015*np.sin(np.linspace(.4,3.0,18))+.0004,6),'gold','head')
    P=spline([hc+V(.062*x,.000,.052),hc+V(.077*x,.008,.012),hc+V(.070*x,.012,-.05),hc+V(.0*x,.010,-.108)],26);P=onto(hs,P,.004);m.add(tube(P,.0030,6,flat=.6),'gold','head')
    m.add(tube([onto(sm,[hc+V(.0065*x,-.041,.13)],.0004)[0],onto(sm,[hc+V(.0045*x,-.046,.13)],.0004)[0]],[.0024,.0016],6),'lacquer','head')
# green paint sweeping from the eyes
for x in(1,-1): P=onto(hs,spline([hc+V((EX+a)*x,b,.10) for a,b in((-.014,.012),(.004,.018),(.022,.018),(.036,.027))],16),.0012);m.add(tube(P,.0020*np.sin(np.linspace(.25,3.05,16))+.0002,5,flat=.3,up=V(0,0,1)),'cloth_jade','head')
# ---- hair: swept to a high tail bound in gold, three plaits, long strands at the face
knot=hc+V(0,.118,-.072);line=lambda a:.066-.030*ss(.75,1.25,np.abs(a))-.090*ss(1.9,2.45,np.abs(a));LK.scalp(line);LK.swept(line,knot)
hp=[knot,knot+V(0,.030,-.050),knot+V(0,-.03,-.115),knot+V(0,-.17,-.140),knot+V(0,-.32,-.140),knot+V(0,-.47,-.135),knot+V(0,-.62,-.13),knot+V(0,-.76,-.125)];hb=m.chain('tail','head',hp,kind='hair',stiff=.035);g=[]
for i in range(62):
    a=rng.uniform(0,6.283);r=math.sqrt(rng.random());t=np.linspace(0,1,22)[:,None];w=.012+.030*np.sin(np.clip(t*2.6,0,1.9));P=spline(hp,22)+V(math.cos(a),0,.7*math.sin(a))*r*w*(1-.4*t)+V(0,.16,0)*rng.random()**2*t;g.append(lock(P,.019*rng.uniform(.7,1.2),V(math.cos(a),.2,math.sin(a)-.4),rng.integers(0,3),.3,taper=.35))
groom(m,g,hb,k=.03);P=spline(hp,150)
for s_,(ox,oz) in enumerate(((-.022,-.024),(.024,-.022),(.0,-.036))):    # plaits with gold rings and jade ends
    t=np.linspace(0,1,96)*(.86-.10*s_);Q=np.stack([np.interp(t,np.linspace(0,1,150),P[:,c]) for c in range(3)],1)+np.stack([ox*ss(0,.15,t),0*t,oz*ss(0,.15,t)],1);T=nrm(np.gradient(Q,axis=0));X=V(1,0,0);Y=nrm(np.cross(T,X));g=[]
    for q in range(3): f=t*62+q*2.094;g.append(plait(Q+X*(np.sin(f)*.0068)[:,None]+Y*(np.sin(2*f)*.0036)[:,None],.0056,7,(q,q+1),flat=.75))
    m.add(merge(g),'scalp',hb,k=.03)
    for f in(.35,.6,.97): k=int(f*95);m.add(tube([Q[k]+(X*math.cos(a)+Y[k]*math.sin(a))*.0125 for a in np.linspace(0,6.283,16)],.0034,6,cap=False),'gold',hb,k=.02)
    e=Q[-1];m.add(turned(e,(0,-1,0),[(0,.004),(.008,.010),(.024,.009),(.050,.001)],8),'jade',[hb[-1],hb[-2]],k=.02)
for f,r in((.055,.026),(.090,.024),(.125,.022)): k=int(f*149);T=nrm(P[k+1]-P[k-1]);X=V(1,0,0);Y=np.cross(T,X);m.add(tube([P[k]+(X*math.cos(a)+Y*math.sin(a))*r for a in np.linspace(0,6.283,26)],.0062,8,cap=False),'gold','head')
# a coiled snake of gold for a hairpin
t=np.linspace(0,1,70);a=t*6.283*1.6+.6;c=P[14];S_=np.stack([np.cos(a)*(.036+.006*np.sin(t*9)),.030*t-.012,np.sin(a)*.034],1)+c;S_[-14:]+=np.outer(np.linspace(0,1,14)**1.5,V(.018,.050,.034));m.add(tube(S_,.0052*np.minimum(1,t*6+.12)*(1+.25*np.exp(-((t-.97)/.02)**2)),8),'gold','head');m.add(dome(S_[-1]+V(.003,.004,.004),V(.4,.3,1),.0070,1.2,10,4),'gold','head')
for x in(1,-1):
    p0=hc+V(.060*x,.066,.055);lp=[p0,p0+V(.020*x,-.05,.022),p0+V(.024*x,-.15,.020),p0+V(.016*x,-.27,.020),p0+V(.020*x,-.38,.016)];lb=m.chain('lock'+('L' if x>0 else 'R'),'head',lp,kind='hair',stiff=.09)
    groom(m,[lock(spline(lp,16)+rng.normal(size=(1,3))*.005*np.linspace(.2,1.6,16)[:,None],rng.uniform(.010,.017),V(x,0,.7),rng.integers(0,3),.3,taper=.3) for _ in range(9)],lb,k=.02);e=lp[3];m.add(tube([e+V(math.cos(a)*.009,0,math.sin(a)*.009) for a in np.linspace(0,6.283,14)],.0034,6,cap=False),'gold',lb[2:4],k=.02)
    ear=hc+V(.079*x,-.022,-.006);ep=[ear,ear+V(.004*x,-.030,0),ear+V(.004*x,-.070,0)];eb=m.chain('ear'+('L' if x>0 else 'R'),'head',ep,kind='hair',stiff=.12);m.add(links(spline(ep,10),.012,.008,.0014),'gold',eb,k=.02);m.add(turned(ep[-1],(0,-1,0),[(0,.002),(.008,.0065),(.018,.0055),(.036,.0004)],8),'jade',eb[-1])
fr=[]
for i in range(22):
    x=(i-10.5)*.0052+rng.normal()*.002;sg=1 if x>0 else -1;p0=LK.on_head((hc+V(x*.7,.080,.09))[None],.007)[0];l=rng.uniform(.8,1.15);fr.append(lock(spline([p0,p0+V(x*.4,.004,.016),p0+V(x*.55+.003*sg,-.022*l,.026-abs(x)*.25),p0+V(x*.75+.006*sg,-.050*l,.022-abs(x)*.45)],10),rng.uniform(.008,.014),V(x*6,.3,1),rng.integers(0,3),.2,taper=.2))
groom(m,fr,'head')
# ---- body: dark silk suit, scaled corset and gorget
LK.jacket('cloth_dark',None,ease=.006,sleeve=.008,puff=.004,cuff=.64,hem=.975,belt=1.072,let_out=.08);robe=LK.over();t0=lambda p:robe(p)+.006
for i,(y,o,mt,w) in enumerate(((1.552,.013,'scale_dark',.056),(1.580,.018,'trim',.011),(1.535,.018,'cloth_jade',.030))):
    P,D=surf_loop(LK.body,nk+V(0,y-1.522,.004),nrm(V(0,1,.22)),(0,0,1),60,off=o-.004,rmax=.14,tilt=lambda a:.012*np.cos(a));m.add(band(P,D,w,.005,7,closed=True),mt,['neck','chest'],mask=float(i==1))
c=V(0,1.512,P[0][2]+.010);m.add(dome(c,V(0,.2,1),.016,.8,16,5),'jade','chest');m.add(tube([c+V(math.cos(a)*.019,math.sin(a)*.019,.002) for a in np.linspace(0,6.283,24)],.0032,6,cap=False),'gold','chest')
NB=lambda p:smax(t0(p),np.abs(p[:,0])-.168,.012)
def scales(S,rows,cols,skin,ref,mats=('scale','scale_dark'),th=.0030,ov=1.75,pt=.45):
    """pointed scales in offset rows over the surface S(u,v), v down"""
    G=([],[])
    for r in range(rows):
        for c in range(cols+(r%2)):
            uc=(c+.5-.5*(r%2))/cols;v0=r/rows
            def T(a,b,uc=uc,v0=v0):
                w=np.sqrt(np.maximum(1-np.maximum((b-.45)/.55,0)**1.7,0))*(.93-.12*(1-b));uu=np.clip(uc+(a-.5)*w/cols*1.04,0,1);vv=v0+b*ov/rows;P=S(uu,vv);e=2e-3;n=nrm(np.cross(S(uu+e,vv)-S(uu-e,vv),S(uu,vv+e)-S(uu,vv-e)));n=np.where(((P-ref)*n).sum(-1,keepdims=True)<0,-n,n)
                return P+n*(th*(.3+2.4*b)+.0032*np.exp(-((a-.5)/.12)**2)*(1-.5*b)+.0016*np.cos((a-.5)*3))[...,None]
            G[int((c*2+r)%7==0 or (r%5==4))].append(shell(T,5,5,th*.8,.0006,ref=ref))
    for g,mt in zip(G,mats):
        if g: g=merge(g);m.add(g,mt,skin(g[0]) if callable(skin) else skin)
bS=ray_surface(NB,1.335,1.085,.010,72,10);scales(lambda u,v:bS(-178+356*u,v),9,30,lambda v:m.auto(v,['hips','spine','chest']),V(0,1.19,0))
P,D=surf_loop(NB,(0,1.338,0),(0,1,0),(0,0,-1),90,off=.019,tilt=lambda a:.020*np.cos(a*2)-.012);m.add(band(P,D,.020,.005,5,closed=True),'trim',['chest','spine'],mask=1);m.add(tube(P+V(0,.010,0)+D*.002,.0026,6,cap=False),'gold',['chest','spine'])
for x in(1,-1): # straps of the corset, hooded like a cobra
    Q=onto(t0,spline([V(.070*x,1.345,.18),V(.090*x,1.42,.17),V(.095*x,1.50,.10),V(.088*x,1.545,-.01),V(.080*x,1.48,-.13),V(.066*x,1.35,-.14)],50),.007);N=nrm(grad(t0,Q));m.add(band(Q,N,.036,.0050,7),'leather',TOR+['clav.L','clav.R']);m.add(band(Q+N*.0030,N,.013,.0046,3),'cloth_jade',TOR+['clav.L','clav.R']);k=17;m.add(dome(Q[k]+N[k]*.006,N[k],.012,.7,12,4),'gold','chest')
# sash and a snake-head buckle
for i,(y,w,o) in enumerate(((1.092,.040,.017),(1.066,.042,.022),(1.040,.040,.018))): P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),84,off=o,tilt=lambda a,i=i:.008*np.sin(a*2+i*2));m.add(band(P,D,w,.0055,9,closed=True),'cloth_jade',['hips','spine'])
P,D=surf_loop(t0,(0,1.064,0),(0,1,0),(0,0,-1),90,off=.030,tilt=lambda a:.010*np.sin(a*3));bz=P[45][2];m.add(tube(P,.0072,8,cap=False),'gold','spine');m.add(tube(P+V(0,-.014,0)+D*.001,.0050,7,cap=False),'gold','spine')
def shead(c,s,R,mat,eye='glow',skin='spine',teeth=None):
    """a snake's head at c, nose along +z of R"""
    f=lambda p:(lambda q:(lambda d:d-.004*np.exp(-((q[:,2]-.2)/.5)**2)*np.abs(np.sin(q[:,0]*9)*np.sin(q[:,2]*9)))(smax(un(.12,ell(q,(0,.05,-.15),(.46,.30,.62)),ell(q,(0,-.02,.46),(.27,.20,.46)),ell(np.stack([np.abs(q[:,0]),q[:,1],q[:,2]],1),(.27,.17,.14),(.15,.13,.24))),-np.maximum(np.abs(q[:,1]+.06)-.022,.05-q[:,2]),.02)))(((p-c)@R)/s)*s
    lo=c-V(1,1,1)*s*1.05;v,q=sdf_mesh(f,lo,c+V(1,1,1)*s*1.05,s*.075);v,q=decimate(v,q,.55);m.add((v,q),mat,skin)
    for x in(1,-1): e=c+R@V(.345*x,.20,.24)*s;m.add(dome(e,R@V(x,.35,.35),.075*s,.9,10,3),eye,skin);p=c+R@V(.14*x,-.05,.80)*s;m.add(tube([p,p+R@V(0,-.24,-.03)*s],[.030*s,.004*s],6),'bone',skin)
shead(V(0,1.064,bz+.018),.034,np.eye(3),'gold')
# ---- skirts split at the sides, scaled hip plates
K=LK.hang(1.05,.90,.24,stiff=.055);SKW=K.W
for sg in(1,-1):
    K.panel(*sorted((100*sg,179*sg)),'cloth_dark','cloth_jade',off=.010,full=.09,folds=.011,nu=60,nv=54,taper=-12,seed=sg+2,v1=1.02,trim_w=.011)
    K.panel(*sorted((3*sg,48*sg)),'cloth_dark','cloth_jade',off=.012,full=.09,folds=.010,nu=38,nv=48,taper=-14,seed=sg+8,v1=.86,trim_w=.011);K.panel(*sorted((112*sg,170*sg)),'cloth_jade','cloth_light',off=.026,full=.08,folds=.008,nu=42,nv=34,taper=-14,seed=sg+5,v1=.60,trim_w=.011)
    H=lambda u,v,sg=sg:K.at((40+92*np.asarray(u))*sg,np.asarray(v)*(.33-.12*np.abs(np.asarray(u)-.45))+.02,.032+.026*np.asarray(v));scales(H,8,9,SKW,V(0,.95,0),th=.0034,mats=('scale_dark','scale'))
K.panel(-12,12,'cloth_jade','cloth_dark',off=.026,full=.07,folds=.005,nu=20,nv=44,v1=.92,taper=-4,seed=12,trim_w=.011)
q=K.at(np.array([0.]),np.array([.05]),.05)[0]
for k,(x,l) in enumerate(((.05,.82),(-.06,.70))):   # sash tails behind
    pts=[V(x*.4,1.07,-.150),V(x*1.2,1.00,-.205)]+[V(x*(1.4+.5*f),1.00-l*f,-.225) for f in(.25,.5,.75,1)];bs=m.chain(f'bow{k}','hips',pts,kind='scarf',stiff=.015);SP=spline(pts,64)
    S=lambda u,v,SP=SP:np.stack([np.interp(np.clip(v,0,1)*63,np.arange(64),SP[:,c]) for c in range(3)],-1)+np.stack([(u-.5)*(.045+.030*v),-.05*np.abs(u-.5)*-2*(v>.97),.007*np.sin(u*11+v*6)],-1);m.add(shell(S,9,34,.0028,ref=(x,.9,0)),'cloth_jade',bs,k=.03);m.add(tube(spline([V(0,1.075,-.145),V(.060*np.sign(x),1.12,-.165),V(.092*np.sign(x),1.08,-.172),V(.050*np.sign(x),1.05,-.165),V(0,1.075,-.152)],26),.0180,10,flat=.45,up=V(0,0,1)),'cloth_jade','hips')
# vials of venom at the belt
for a in(62,74,-70): r=math.radians(a);c=K.at(np.array([float(a)]),np.array([.015]),.060)[0];m.add(turned(c,(0,-1,0),[(0,.006),(.006,.0085),(.012,.0085),(.016,.0130),(.050,.0145),(.058,.009)],12),'venom','hips');m.add(turned(c+V(0,.006,0),(0,-1,0),[(0,.008),(.012,.0098),(.014,.006)],10),'gold','hips');m.add(tube([c+V(0,.004,0),c*V(.93,1,.93)+V(0,.035,0)],.003,5),'cord','hips')
# ---- arms
LK.trousers('cloth_mid',ease=.006,puff=.008,end=.50,let_out=.08);legpart=m.parts.pop();st=len(m.parts);F_=nrm(V(.66,.75,0))
LK.hands('leather')
yy=np.cross(D45,F_);L_=np.linalg.norm(el-ua)
def pau(u,v):  g=np.radians(-88+176*np.asarray(u));t=-.30+.86*np.asarray(v);r=.094-.026*np.asarray(v)+.010*np.cos(g*2)*(1-np.asarray(v));return ua+V(.006,-.004,0)+D45*(t*L_)[...,None]+(np.cos(g)*r)[...,None]*F_+(np.sin(g)*r)[...,None]*yy
scales(pau,8,9,['clav.L','uparm.L'],ua+D45*.10,th=.0036)
P=pau(np.linspace(0,1,30),np.zeros(30));m.add(tube(P,.0062,7),'gold','clav.L');c=ua+D45*(-.10*L_)+F_*.108;shead(c+F_*.008,.040,np.stack([yy,F_,D45],1),'gold',skin='clav.L')
bf=lambda t,g:lerp(.044,.033,t);BSU=lambda u,v:el+D45*0+(wr-el)*(.18+.80*np.asarray(v))[...,None]+((np.stack([0*np.asarray(u),np.cos(np.radians(-120+240*np.asarray(u))),np.sin(np.radians(-120+240*np.asarray(u)))],-1)*lerp(.049,.038,np.asarray(v))[...,None])@AR.T);scales(BSU,8,9,'fotw.L',lerp(el,wr,.5),th=.0026,mats=('scale_dark','scale'))
for t in(.16,.97): P=[lerp(el,wr,t)+lerp(.051,.040,t)*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,30)];m.add(tube(P,.0050,7,cap=False),'gold','fotw.L')
LK.backplate('scale_dark');LK.knuckles('gold',.0075)
for f in(1,2,3,4,5):    # clawed fingertips
    a,b=j[f'f{f}{2 if f==1 else 3}'],j[f'f{f}{3 if f==1 else 4}'];d=nrm(b-a);m.add(tube([lerp(a,b,.35),b,b+d*.012-BK*.003,b+d*.030-BK*.012],[.0088,.0080,.0055,.0005],8),'gold','thumbb.L' if f==1 else 'fingc.L')
# ---- legs
boot=LK.boots(top=.55,fat=.012);sh=LK.shin
GS=lambda u,v:np.stack([(lambda c,g,r:c[...,k]+(np.sin(g)*r if k==0 else np.cos(g)*r if k==2 else 0*g))(kn_+(an-kn_)*(.0+.84*np.asarray(v))[...,None],np.radians(-64+128*np.asarray(u)),lerp(.071,.053,np.asarray(v))+.004*np.cos(np.radians(-64+128*np.asarray(u))*2)) for k in range(3)],-1);scales(GS,9,7,'shin.L',lerp(kn_,an,.4),th=.0032)
limb_shell(m,kn_,an,-.18,.07,-58,58,lambda t,g:.075-.30*t**2+.012*np.cos(g),'gold','shin.L',16,9,.0040,.0025,face=V(0,0,1));m.add(dome(kn_+V(0,.012,.087),V(0,0,1),.013,.7,12,4),'jade','shin.L')
for y in(.50,.30,.16): P,D=surf_loop(boot,sh(y),(0,1,0),(0,0,-1),40,off=.004,rmax=.13);m.add(band(P,D,.013,.004,5,closed=True),'cloth_jade','shin.L')
for t in(.2,.55): P,D=surf_loop(boot,an+(to-an)*t+V(0,-.005,.01),(0,.25,1),(0,-1,0),40,off=.003,rmax=.12);m.add(band(P,D,.013,.004,5,closed=True),'gold' if t<.3 else 'cloth_jade','foot.L')
a_=th+(kn_-th)*.42;P,D=surf_loop(LK.body,a_,(0,1,.1),(0,0,-1),44,off=.026,rmax=.15);m.add(band(P,D,.020,.004,5,closed=True),'leather','thigh.L');P,D=surf_loop(LK.body,a_-V(0,.028,0),(0,1,-.1),(0,0,-1),44,off=.024,rmax=.15);m.add(tube(P,.0042,6,cap=False),'gold','thigh.L')
m.mirror(st);m.parts.append(legpart)
# ---- long sleeves hanging from the forearms
for S_,x in(('L',1),('R',-1)):
    f=V(x,1,1);A0=lerp(el,wr,.02)*f;A1=lerp(el,wr,.80)*f;mid=(A0+A1)/2;dn=nrm(V(.16*x,-1,-.20));pts=[mid+dn*(.02+.58*q) for q in(0,.33,.66,1)];bs=m.chain('slv'+S_,'fotw.'+S_,pts,kind='scarf',stiff=.035)
    for z,mt in((.044,'cloth_jade'),(-.044,'cloth_jade')):
        S=lambda u,v,z=z:lerp(A0,A1,np.asarray(u)[...,None])+dn*(v*.62*(.55+.45*np.maximum(u,0)**.8+.06*np.sin(np.asarray(u)*7)))[...,None]+V(0,0,1)*(z*(1-.8*np.maximum(v,0)**1.5)+.012*np.sin(u*9+v*5)*v)[...,None]
        def sw(v,mid=mid,dn=dn,bs=bs,S_=S_): d=np.clip((v-mid)@dn/.60,0,1);w=np.stack([ss(.14,.0,d),ss(.0,.14,d)*ss(.50,.22,d),ss(.22,.50,d)*ss(.84,.54,d),ss(.54,.84,d)],1);return ['fotw.'+S_]+bs,w/np.maximum(w.sum(1,keepdims=True),1e-6)
        g=shell(S,22,30,.0028,ref=mid+dn*.2);m.add(g,mt,sw(g[0]));H=shell(lambda u,v,S=S:S(u,.93+.07*v),22,5,.0046,.0008,ref=mid+dn*.2);m.add(H,'trim',sw(H[0]),mask=1)
# ---- the snake: twice round the forearm, up over the elbow, its head raised above the shoulder
A=lambda t:lerp(el,wr,t);B_=lambda t:lerp(ua,el,t);pts=[]
for i in range(26): a=2.2+i*.62;t=.84-.84*i/25;pts.append(A(t)+(AR@V(0,math.cos(a),math.sin(a)))*lerp(.064,.055,t))
for i in range(1,17): a=2.2+25*.62+i*.60;t=.98-.62*i/16;pts.append(B_(t)+(AR@V(0,math.cos(a),math.sin(a)))*lerp(.092,.064,t))
q=pts[-1];pts+=[ua+V(.060,.105,.050),ua+V(.030,.145,.030),ua+V(.012,.185,.055),ua+V(.006,.196,.100)];SN=spline(pts,230);t=np.linspace(0,1,230);R_=.0195*np.minimum(1,t*3.2+.06)*(1-.30*ss(.90,.985,t));ns=len(pts)
def snw(v):
    d=((v[:,None]-SN[None])**2).sum(2).argmin(1)/229.;w=np.stack([ss(.60,.50,d),ss(.50,.60,d)*ss(.97,.88,d),ss(.88,.97,d)],1);return ['fotw.L','uparm.L','clav.L'],w/w.sum(1,keepdims=True)
g=tube(SN,R_,14);m.add(g,'scale',snw(g[0]));T=nrm(np.gradient(SN,axis=0));bk=[]
C_=np.concatenate([np.stack([A(np.clip(.86-.86*i/25,0,1)) for i in range(26)]),np.stack([B_(.98-.62*i/16) for i in range(1,17)]),np.repeat((ua+V(.03,.10,.12))[None],4,0)]);C_=spline(C_,230);N=nrm(SN-C_);N=nrm(N-T*(N*T).sum(1)[:,None])
for i in range(6,218,7):       # diamonds along its back
    c=SN[i]+N[i]*R_[i]*.98;X=np.cross(T[i],N[i]);bk.append(shell(lambda u,v,c=c,i=i,X=X:c+T[i]*((u-.5)*.024*(1-np.abs(v-.5)*1.9))[...,None]+X*((v-.5)*.022)[...,None]-N[i]*(((v-.5)*.022)**2/(2*R_[i])*1.0)[...,None],5,5,.0014,.0003,ref=SN[i]))
g=merge(bk);m.add(g,'gold',snw(g[0]));z=nrm(V(-.10,.10,1));x_=nrm(np.cross(V(0,1,0),z));shead(SN[-1]+z*.022,.052,np.stack([x_,np.cross(z,x_),z],1),'scale',skin='clav.L')
e=SN[-1]+z*.066+V(0,-.004,0);m.add(tube([e,e+z*.018+V(0,-.002,0),e+z*.030+V(.005,-.006,0)],[.0014,.0012,.0004],5),'cloth_light','clav.L');m.add(tube([e+z*.018+V(0,-.002,0),e+z*.030+V(-.005,-.006,0)],[.0012,.0004],5),'cloth_light','clav.L')
finish(m,SC,'viper')
