import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from body import *
m=Model('Crane');j=rig(m,1.0,1.0)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
# ---- cloth chains
CA=[24,68,112,158,-158,-112,-68,-24];CN=['skA','skB','skC','skD','skE','skF','skG','skH'];TOP,LN=1.05,.70
def rad(a,v,o=0):
    v=np.maximum(v,0)
    x=np.sin(a);z=np.cos(a);w=1/np.sqrt((x/(.152+.125*v**.8))**2+(z/(.122+.135*v**.8))**2);return w+o
for n,a in zip(CN,CA):
    r=math.radians(a);m.chain(n,'hips',[V(math.sin(r),0,math.cos(r))*float(rad(r,v))+V(0,TOP-LN*v,0) for v in np.linspace(0,1,5)],kind='skirt',stiff=.10)
m.chain('tab','hips',[V(0,1.03-.52*v,.128+.07*v) for v in np.linspace(0,1,4)],kind='skirt',stiff=.08)
SKW=skirt_skin(m,CN,CA,TOP,LN)
# ---- head
hs,hc=head_sdf(j)
m.sdf(cut(hs,(V(0,1.50,0),V(0,-1,0))),(-.1,1.49,-.13),(.1,1.86,.13),.0032,'skin',SK,tris=14000)
for x in(1,-1):
    e=hc+V(.0315*x,.005,.0735);m.add(dome(e-V(0,0,.004),V(0,0,1),.0135,1.15,16,8),'eye','head',mask=0.0)
    m.add(dome(e+V(0,0,.0106),V(0,0,1),.0062,.5,14,3),'eye','head',mask=.5);m.add(dome(e+V(0,0,.0128),V(0,0,1),.0030,.6,10,2),'eye','head',mask=1.0)
    br=[]
    for i in range(16):
        t=i/15;p=hc+V((.013+.036*t)*x,.0245+.009*math.sin(t*2.4)-.004*t,.0985-.02*t**1.8);br.append(tube([p,p+V(.006*x,.0028,.0004),p+V(.012*x,.0022,-.003)],[.0014,.0016,.0002],4))
    m.add(merge(br),'hair','head')
# lacquer half mask
hm,_=head_sdf(j,mask=True)
def msk(p):
    q=p-hc;d=np.abs(np.minimum(hm(p),hs(p)+.004)-.0065)-.0022;x=np.abs(q[:,0])
    top=-.012+.012*np.exp(-(x/.016)**2)+.18*np.maximum(x-.035,0)
    d=smax(d,q[:,1]-top,.002);d=smax(d,-(q[:,2]-(-.005)),.003);d=smax(d,-(q[:,1]+.115),.003)
    rd=np.exp(-((q[:,1]+.052+.25*x)/.0035)**2)+np.exp(-((q[:,1]+.066+.33*x)/.0035)**2)+np.exp(-((q[:,1]+.080+.4*x)/.003)**2)
    return d-.0026*rd*ss(.055,.012,x)-.0022*np.exp(-((q[:,1]-top+.004)/.003)**2)
m.sdf(msk,hc+V(-.09,-.13,-.02),hc+V(.09,.02,.13),.0028,'lacquer','head',tris=11000)
for x in(1,-1): m.add(dome(hc+V(.069*x,-.024,.012),V(x,0,.2),.008,.7,10,3),'gold','head')
# hair cap, swept clumps, topknot, ponytail
knot=hc+V(0,.082,-.082)
def cap(p):
    q=p-hc;x=np.abs(q[:,0]);line=.052-.0*x+.55*np.maximum(x-.045,0)
    d=hs(p)-.006-.0022*np.sin(np.arctan2(q[:,0],q[:,1]+.03)*46+6*q[:,2]/.1)
    keep=np.where(q[:,2]>.0,line-.05*0-q[:,1]-.0,-(q[:,1]+.055)+0*x);lim=(q[:,2]-.02)*.9-(q[:,1]-.02)*1.0
    return smax(smax(d,lim,.006),-(q[:,1]+.065),.006)
m.sdf(cap,hc+V(-.1,-.08,-.13),hc+V(.1,.14,.11),.0036,'hair','head',tris=9000)
cl=[]
def on_head(P,o):
    for _ in range(3): P=P-(hs(P)-o)[:,None]*nrm(grad(hs,P))
    return P
for i in range(120):
    a=rng.uniform(-1,1)*2.5;h0=.062-.05*abs(a/2.5)**1.4+rng.normal()*.004;st=hc+V(math.sin(a)*.09,h0 if abs(a)<1.5 else -.055+rng.uniform(0,.04),math.cos(a)*.1)
    P=spline([st,st*.45+knot*.55+V(math.sin(a)*.04,.05,0),knot],11);P=on_head(P,np.interp(np.linspace(0,1,11),[0,.3,1],[.004,.010,.012+.005*rng.random()]));P[-1]=knot+rng.normal(size=3)*.008
    cl.append(tube(P,.0052*np.array([.3,.7,.95,1,1,1,1,.95,.9,.8,.7])*rng.uniform(.7,1.3),5,flat=.55,up=P[4]-hc))
m.add(merge(cl),'hair','head')
kn=[]
for i in range(9):
    a=i/9*6.283;P=[knot+rot((0,.7,-.7),0)@V(math.cos(t)*.019*math.cos(a)+.0,0,0)+V(math.cos(a)*.017*math.sin(t*3.14),.012+.035*t,-.012-.03*t+math.sin(a)*.017*math.sin(t*3.14)) for t in np.linspace(0,1,8)];kn.append(tube(P,[.004,.009,.0115,.012,.012,.011,.009,.005],6))
m.add(merge(kn),'hair','head')
tb=knot+V(0,.03,-.03)
m.add(rope([tb+V(math.cos(a)*.021,.0+math.sin(a)*.012,math.sin(a)*.017) for a in np.linspace(0,6.283,28)],.0055,3,9),'cloth_red','head')
pin=[knot+V(x,.022+.012*x/.09,-.024) for x in np.linspace(-.095,.095,9)];m.add(tube(pin,[.0015,.0025,.003,.003,.003,.003,.0035,.005,.007],8),'gold','head');m.add(dome(pin[-1],V(1,.2,0),.011,1,10,4),'jade','head')
pt=[tb,tb+V(0,-.01,-.055),tb+V(0,-.10,-.085),tb+V(0,-.22,-.092),tb+V(0,-.34,-.090),tb+V(0,-.45,-.085)];hb=m.chain('pony','head',pt,kind='hair',stiff=.05)
cl=[]
for i in range(75):
    a=rng.uniform(0,6.28);r=.024*math.sqrt(rng.random());P=spline(pt,16);t=np.linspace(0,1,16);sp=(.45+1.1*np.sin(t*2.6))*r;tw=a+t*1.2
    P=P+np.stack([np.cos(tw)*sp,rng.uniform(-.07,.02)*t,np.sin(tw)*sp],1)+rng.normal(size=(1,3))*.012*t[:,None]**2;cl.append(tube(P,.0052*(1-t**2.2)*rng.uniform(.7,1.25)+.0004,5,flat=.55))
m.add(merge(cl),'hair',hb,k=.03)
for x in(1,-1):   # loose side locks
    p0=hc+V(.052*x,.072,.062);lp=[p0,p0+V(.022*x,-.045,.028),p0+V(.028*x,-.12,.026),p0+V(.022*x,-.2,.02)];lb=m.chain('lock'+('L' if x>0 else 'R'),'head',lp,kind='hair',stiff=.12);cl=[]
    for i in range(9):
        t=np.linspace(0,1,12);P=spline(lp,12)+rng.normal(size=(1,3))*.007*(.4+t[:,None]);P[:,1]+=rng.uniform(0,.06)*t;cl.append(tube(P,.0040*(1-t**2)+.0003,5,flat=.5))
    m.add(merge(cl),'hair',lb,k=.02)
for i in range(7):
    x=(i-3)*.011+rng.normal()*.003;p0=hc+V(x,.088,.068);m.add(tube(spline([p0,p0+V(x*.4+.006,-.02,.036),p0+V(x*.9+.012,-.055-.02*rng.random(),.043),p0+V(x*1.3+.016,-.085-.02*rng.random(),.038)],10),.0036*(1-np.linspace(0,1,10)**2)+.0002,5,flat=.5),'hair','head')
# ---- torso: inner shirt, robe with wrapped folds
t0=torso(j,1,1,.010)
m.sdf(cut(torso(j,1,1,.012),(V(0,1.535,0),V(0,1,0)),(V(0,1.2,0),V(0,-1,0))),(-.13,1.18,-.16),(.13,1.55,.17),.008,'cloth_light',TOR+['neck'],tris=6000)
def fold_t(p):
    a=np.arctan2(p[:,0],p[:,2]);y=p[:,1]
    return .0042*np.sin(y*62+3.2*a+2.2*np.sin(y*17+a*2))*ss(1.42,1.2,y)*ss(.95,1.05,y)+.0035*np.sin(a*9+y*24)*ss(1.24,1.08,y)+.0025*wob(p,34,3)
ua,el,wr=j['ua'],j['el'],j['wr']
def arm(p):
    h,a,L=limb_uv(p,ua,el);d=rc(p,ua-D45*.02,el,.066,.058)
    h2,a2,L2=limb_uv(p,el,wr);d2=rc(p,el,wr-D45*.115,.058,.050);d=smin(d,d2,.02)
    s=(h/L);d=d-.0052*np.sin(s*24+2.0*np.sin(a*2)+a)*ss(.25,1.0,s)-.004*np.sin(a*4+s*9+1.5*np.sin(s*11));return d+.003*wob(p,46,5)
def robe(p):
    q=p*V(1,1,1);ax=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1)
    d=smin(t0(p)-.010-fold_t(p),arm(ax),.045)
    # open V neckline
    y=p[:,1];vw=(y-1.235)*.40;vn=np.where(p[:,2]>0,(vw-np.abs(p[:,0]+.012*(1.5-y)/.3)),-1.);vn=np.where(p[:,2]>.0,vn,(y-1.515))
    return smax(d,np.minimum(vn*.9,d+.02),.006)
m.sdf(cut(robe,(V(0,.985,0),V(0,-1,0)),(V(0,1.54,0),V(0,1,0))),(-.56,.97,-.19),(.56,1.56,.19),.0072,'cloth_dark',SHO+['foarm.L','foarm.R'],tris=30000,k=.026)
# lapels
for x in(1,-1):
    ys=np.linspace(1.515,1.05,34);xs=np.maximum((ys-1.235)*.42,-(1.235-ys)*.55*1.0)+.004;xs=np.where(ys<1.235,(ys-1.235)*.62+.004,xs)
    P=np.stack([xs*x+(0 if x>0 else 0),ys,np.full(34,.0)],1);
    neck=[V(.0,1.525,-.088),V(.045*x,1.528,-.068),V(.072*x,1.53,-.02),V(.083*x,1.525,.03)];zz=np.zeros(34);z=np.full(34,.30)
    for _ in range(40): z=z-robe_z if False else z-np.minimum(t0(np.stack([P[:,0],P[:,1],z],1))-.014,.02)*.9
    P[:,2]=z+(.004 if x>0 else 0);P=np.concatenate([spline(np.array(neck),9),P[2:]]);P=spline(P[::3],64)
    N=nrm(grad(t0,P)*V(1,.4,1));m.add(band(P,N,.043,.0055,7),'trim',['chest','spine','hips','neck'],mask=1)
    m.add(band(P+N*.003+V(-.0*x,0,0),N,.012,.0055,3),'cloth_red',['chest','spine','hips','neck'])
# sash, belt, buckle, knots
for i,(y,w,o) in enumerate(((1.105,.05,.020),(1.075,.05,.026),(1.045,.05,.022))):
    P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),84,off=o,tilt=lambda a,i=i:.007*np.sin(a*2+i*2));P=P+D*(.002*np.sin(np.linspace(0,60,84)))[:,None];m.add(band(P,D,w,.006,9,closed=True),'cloth_red',['hips','spine'])
P,D=surf_loop(t0,(0,1.075,0),(0,1,0),(0,0,-1),84,off=.034);m.add(band(P,D,.026,.004,5,closed=True),'leather','spine')
for a in range(0,84,6): m.add(dome(P[a]+D[a]*.003,D[a],.0045,.7,7,2),'gold','spine')
bz=P[42][2];m.add(shell(lambda u,v:np.stack([(u-.5)*.066,1.075+(v-.5)*.05,bz+.006+.006*np.cos((u-.5)*3)],-1),13,9,.005,.003,ref=(0,1.075,0)),'gold','spine')
m.add(dome(V(0,1.075,bz+.016),V(0,0,1),.013,.7,14,4),'jade','spine');m.add(tube([V(math.cos(a)*.017,1.075+math.sin(a)*.017,bz+.017) for a in np.linspace(0,6.283,20)],.0025,6,cap=False),'gold','spine')
# diagonal harness
P,D=surf_loop(lambda p:np.minimum(robe(p),1),(0,1.26,-.005),nrm(V(.62,1,.0)),(0,0,-1),90,off=.004);m.add(band(P,D,.034,.005,5,closed=True),'leather',TOR)
m.add(band(P+D*.002,D,.024,.0052,3,closed=True),'leather',TOR)
for a in range(0,90,5): m.add(dome(P[a]+D[a]*.006,D[a],.0038,.8,6,2),'gold',TOR)
c=P[40]+D[40]*.009;m.add(shell(lambda u,v:c+np.stack([(u-.5)*.05,(v-.5)*.044+(u-.5)*-.03,0*u],-1),9,7,.004,.003,ref=c-V(0,0,.1)),'steel','chest')
# throwing blades on the strap
for i,a in enumerate((28,31,34)):
    p=P[a]+D[a]*.012;m.add(tube([p+V(.012,.055,.0),p+V(0,.0,.002),p-V(.012,.055,0)],[.0035,.009,.001],6,flat=.3,up=D[a]),'steel','chest');m.add(rope([p+V(.012,.055,0)+V(math.cos(t)*.008,math.sin(t)*.008,0) for t in np.linspace(0,6.283,14)],.0025,2,4,5),'cloth_red','chest')
# ---- coat skirt
def panel(a0,a1,sgn,off,v1=1.0,v0=0.0,am=1.0):
    def S(u,v):
        vv=lerp(v0,v1,v)+.035*np.sin(u*5)*ss(.8,1,v);a=np.radians(lerp(a0,a1,u))*sgn;f=(.004+.017*vv)*(np.sin(a*8.5+.8*np.sin(vv*4))+.35*np.sin(a*19+1))*am
        r=rad(a,vv,off+f);return np.stack([np.sin(a)*r,TOP-LN*vv,np.cos(a)*r],-1)
    return S
for sg in(1,-1):
    S=panel(13,177,sg,.022);g=shell(S,64,26,.0035,ref=(0,.8,0));n=64*26;m.add((g[0][:n],[f for f in g[1] if max(f)<n],g[2][:n]),'cloth_dark',SKW(g[0][:n]))
    F2=[tuple(i-n for i in f) for f in g[1] if min(f)>=n];m.add((g[0][n:],F2,g[2][n:]),'cloth_red',SKW(g[0][n:]))
    H=shell(lambda u,v:S(u,.915+v*.085),64,4,.0062,.001,ref=(0,.4,0));m.add(H,'trim',SKW(H[0]),mask=1)
    for w0,w1 in((0,.035),(.965,1)):
        H=shell(lambda u,v:S(w0+(w1-w0)*u,v),4,30,.0062,ref=(0,.8,0));m.add(H,'trim',SKW(H[0]),mask=1)
    S2=panel(38,150,sg,.036,.52,.0,.6);g=shell(S2,44,14,.004,ref=(0,.8,0));m.add(g,'cloth_mid',SKW(g[0]));H=shell(lambda u,v:S2(u,.88+v*.12),44,4,.0055,.001,ref=(0,.7,0));m.add(H,'trim',SKW(H[0]),mask=1)
def Tb(u,v): return np.stack([(u-.5)*(.13+.03*v),1.03-.52*v-.03*np.cos((u-.5)*6)*(v>.95),.142+.07*v+.004*np.sin(u*14)*v],-1)
tw=lambda v:([ 'tab_0','tab_1','tab_2','hips'],np.stack([np.interp(1.03-v[:,1],[0,.087,.26,.43],[0,1,0,0]),np.interp(1.03-v[:,1],[.087,.26,.43],[0,1,0]),np.interp(1.03-v[:,1],[.26,.43],[0,1]),np.interp(1.03-v[:,1],[0,.087],[1,0])],1))
g=shell(Tb,15,20,.004,ref=(0,.8,0));m.add(g,'cloth_red',tw(g[0]))
for T in(lambda u,v:Tb(u,.86+.14*v),lambda u,v:Tb(.09*u,v),lambda u,v:Tb(.91+.09*u,v)):
    g=shell(T,8,14,.0062,ref=(0,.8,0));m.add(g,'trim',tw(g[0]),mask=1)
# pendant cord at hip
pa=math.radians(40);pp=np.array([V(math.sin(pa),0,math.cos(pa))*float(rad(pa,v,.052+.01*math.sin(v*9)))+V(0,TOP-LN*v+.0,0) for v in np.linspace(.02,.27,24)])
g=rope(pp,.0042,3,16,6);m.add(g,'cloth_red',SKW(g[0]));q=pp[-1]+V(0,-.022,.0)
g=tube([q+V(math.cos(a)*.023*math.cos(pa),math.sin(a)*.023,-math.cos(a)*.023*math.sin(pa)) for a in np.linspace(0,6.283,26)],.0068,8,cap=False);m.add(g,'jade',SKW(g[0]))
g=merge([tube([q+V(math.cos(a)*.006,-.026,math.sin(a)*.006),q+V(math.cos(a)*.010,-.07,math.sin(a)*.01),q+V(math.cos(a)*.013,-.14,math.sin(a)*.013)],[.003,.003,.001],4) for a in np.linspace(0,6.283,16)]);m.add(g,'cloth_red',SKW(g[0]))
# ---- scarf
def scarf(p):
    q=p-V(0,1.525,-.012);a=np.arctan2(q[:,0],q[:,2]);r=np.hypot(q[:,0]/1.02,q[:,2]/1.0);d=1e9
    for i,(y,R,t) in enumerate(((-.012,.094,.029),(.024,.083,.027),(-.036,.108,.026))):
        yy=q[:,1]-y+.010*np.sin(a*2+i*1.9)+.014*np.cos(a);d=smin(d,np.hypot(r-R,yy*.86)-t-.004*np.sin(a*3+q[:,1]*150+i),.008)
    return d*.9
m.sdf(scarf,(-.17,1.42,-.17),(.17,1.60,.17),.0056,'cloth_red',['chest','neck'],tris=14000)
for k,(x,l) in enumerate(((.035,.62),(-.03,.5))):
    pts=[V(x,1.51,-.115),V(x*1.4,1.43,-.165),V(x*1.8,1.43-.27*l,-.185),V(x*2.1,1.43-.52*l,-.19),V(x*2.3,1.43-.77*l,-.19),V(x*2.4,1.43-l,-.185)];bs=m.chain(f'scarf{k}','chest',pts,kind='scarf',stiff=.02)
    sp=lambda v:spline(pts,64)[np.clip((v*63).astype(int),0,63)]*(1-(v*63%1))[...,None]+spline(pts,64)[np.clip((v*63).astype(int)+1,0,63)]*(v*63%1)[...,None]
    S=lambda u,v:sp(np.clip(v,0,1))+np.stack([(u-.5)*(.055+.055*v),0*u,.008*np.sin(u*11+v*5)],-1);m.add(shell(S,12,34,.003,ref=(x,1.2,0)),'cloth_red',bs,k=.03)
    m.add(shell(lambda u,v:S(u,.90+.1*v),12,5,.0045,ref=(x,1.0,0)),'trim',bs,mask=1,k=.03)
# ---- arms (left built, then mirrored)
st=len(m.parts)
m.sdf(cut(hand_sdf(j,1.0,.0012),(wr-D45*.03,-D45)),wr+V(-.06,-.14,-.07),wr+V(.13,.06,.08),.0032,'leather',['hand.L'],tris=6500)
HA=lambda x,y,z:wr+AR@V(x,y,z)
def brac(p):
    h,a,L=limb_uv(p,el,wr);s=h/L;d=rc(p,el+D45*.085,wr-D45*.012,.0475,.034)
    return smax(d-.0016*np.sin(a*3+s*4)-.0022*np.exp(-((s-.36)/.02)**2)-.003*np.exp(-((s-.95)/.03)**2),np.maximum((.3-s)*L,(s-.99)*L),.004)
m.sdf(brac,np.minimum(el,wr)-.07,np.maximum(el,wr)+.07,.0042,'leather','foarm.L',tris=4500)
fr=lambda t,g:lerp(.052,.040,(t-.3)/.7)+.0006*np.cos(g*9)
FC=BK
limb_shell(m,el,wr,.34,.95,-62,62,lambda t,g:fr(t,g)+.003,'steel','foarm.L',18,10,.0045,.003,face=FC)
limb_shell(m,el,wr,.40,.89,-14,14,lambda t,g:fr(t,g)+.0085-.02*np.abs(g)**1.5,'gold','foarm.L',8,12,.003,.0015,face=FC,mask=1)
for t in(.38,.52,.66,.80,.92):
    P=[el+(wr-el)*t+(fr(np.array(t),0)+.0025)*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,30)];N=nrm(np.array(P)-(el+(wr-el)*t));m.add(band(P,N,.011,.0042,3,closed=True),'leather','foarm.L')
    m.add(dome(P[15]+N[15]*.004,N[15],.005,.7,8,2),'gold','foarm.L')
P=[HA(.052+.014*math.cos(0),.019+.0*z,z) for z in np.linspace(-.036,.036,8)]
m.add(shell(lambda u,v:np.stack([.012+.068*v,.019+.004*np.cos((u-.5)*3),(u-.5)*(.066+.014*v)],-1)@AR.T+wr,9,8,.0035,.002,ref=wr),'steel','hand.L')
for z in(.033,.011,-.011,-.031): m.add(dome(HA(.094,.013,z),BK*.8+D45*.6,.0085,.8,8,3),'steel','hand.L')
# ---- legs
th,kn_,an,to=j['th'],j['kn'],j['an'],j['to']
def leg(p):
    h,a,L=limb_uv(p,th,kn_);s=h/L;d=smin(rc(p,th+V(-.005,.02,0),kn_,.094,.070),rc(p,kn_,kn_+(an-kn_)*.32,.072,.066),.03)
    y=p[:,1];return d-.006*np.sin(a*5+y*22+1.6*np.sin(y*15))*ss(.98,.8,y)-.0065*np.sin(y*88+a*1.4+np.sin(a*3))*ss(.58,.42,y)
m.sdf(cut(leg,(V(0,1.03,0),V(0,1,0)),(V(-.004,.9,0),V(-1,0,0))),(-.02,.30,-.13),(.23,1.05,.13),.0080,'cloth_mid',['hips','thigh.L','shin.L'],tris=12000,k=.03)
def boot(p):
    s=np.clip((kn_[1]-p[:,1])/(kn_[1]-an[1]),0,1);c=kn_+(an-kn_)*s[:,None]
    d=smin(rc(p,kn_+(an-kn_)*.28,kn_+(an-kn_)*.55,.062,.056),rc(p,kn_+(an-kn_)*.55,an,.056,.041),.03)
    f=un(.03,rc(p,an+V(0,-.035,-.03),to+V(0,.017,-.02),.043,.040),rc(p,to+V(0,.012,-.02),to+V(.002,.006,.055),.040,.030),ell(p,an+V(0,-.04,-.032),(.038,.045,.042)));d=smin(d,f,.03)
    y=p[:,1];a=np.arctan2(p[:,0]-an[0],p[:,2]-an[2]);d=d-.0028*np.sin(y*120+a*1.5)*ss(.2,.12,y)*ss(.07,.1,y)
    return smax(d,-(y-.012),.006)
m.sdf(cut(boot,(V(0,.415,0),V(0,1,0))),(.03,0,-.12),(.22,.43,.22),.0055,'leather',['shin.L','foot.L','toe.L'],tris=7000,k=.02)
sole=[(math.cos(a),math.sin(a)) for a in np.linspace(0,6.283,40,endpoint=False)]
ctr=np.array([[.126+x*(.041 if z>0 else .034)*(1-.10*z),0,.055+z*.135] for x,z in sole]);v=np.concatenate([ctr+V(0,.0,0),ctr+V(0,.021,0),ctr*V(1,0,1)*1.0+V(0,.021,0)]);F=[(i,(i+1)%40,40+(i+1)%40,40+i)[::-1] for i in range(40)]+[tuple(range(40)),tuple(range(40,80))[::-1]]
m.add((v[:80],F),'lacquer',['foot.L','toe.L'])
sh=lambda y:kn_+(an-kn_)*((kn_[1]-y)/(kn_[1]-an[1]))
for i,y in enumerate(np.linspace(.40,.15,11)):  # bandage wraps
    c=sh(y);P,D=surf_loop(boot,c,(0,1,0),(0,0,-1),40,off=.003,rmax=.12,tilt=lambda a,i=i:.011*np.sin(a+i*2.6));m.add(band(P,D,.029,.0036,5,closed=True),'cloth_light','shin.L')
for y in(.385,.27,.165):
    P,D=surf_loop(boot,sh(y),(0,1,0),(0,0,-1),40,off=.008,rmax=.12);m.add(band(P,D,.016,.004,5,closed=True),'leather','shin.L');m.add(shell(lambda u,v:P[10]+np.stack([.004+0*u,(v-.5)*.024,(u-.5)*.026],-1),6,6,.003,.002,ref=sh(y)),'gold','shin.L')
for t in(.2,.55): # foot straps
    c=an+(to-an)*t+V(0,-.005,.01);P,D=surf_loop(boot,c,(0,.25,1),(0,-1,0),40,off=.003,rmax=.12);m.add(band(P,D,.015,.004,5,closed=True),'leather','foot.L')
limb_shell(m,kn_,an,-.13,.12,-60,60,lambda t,g:.083-.25*(t)**2+.010*np.cos(g),'steel','shin.L',16,9,.0045,.003,bulge=.0,face=V(0,0,1))
limb_shell(m,kn_,an,.13,.62,-46,46,lambda t,g:lerp(.074,.060,t)+.007*np.cos(g*2),'steel','shin.L',16,12,.0042,.003,face=V(0,0,1));limb_shell(m,kn_,an,.17,.57,-9,9,lambda t,g:lerp(.074,.060,t)+.0125,'gold','shin.L',6,12,.003,.0015,face=V(0,0,1),mask=1)
m.mirror(st)
# ---- asymmetric left pauldron
for i in range(5):
    t0_,r0=-.16+i*.15,.092-.004*i
    limb_shell(m,ua,el,t0_,t0_+.20,-82,82,lambda t,g,t0_=t0_,r0=r0:r0+.012*(t-t0_)/.2,'steel' if i else 'gold','uparm.L',26,5,.004,.003,face=nrm(V(.7,.72,.0)),mask=1 if i==0 else 0)
    for a in(-70,-35,0,35,70):
        f=nrm(V(.7,.72,0));y=np.cross(D45,f);n=f*math.cos(math.radians(a))+y*math.sin(math.radians(a));m.add(dome(ua+D45*(t0_+.17)*.29+n*(r0+.014),n,.0042,.8,6,2),'gold','uparm.L')
print('tris',m.tris());export(m,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/crane.glb'))
