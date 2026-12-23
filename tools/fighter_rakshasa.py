import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from body import *
s=1.09;w=1.20;m=Model('Rakshasa');j=rig(m,s,w)
TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','hips'];SK=['neck','head']
ua,el,wr,th,kn_,an,to=(j[k] for k in('ua','el','wr','th','kn','an','to'))
TOP,LN=1.10,.62;CA=[34,90,146,-146,-90,-34];CN=['tsA','tsB','tsC','tsD','tsE','tsF']
def rad(a,v,o=0):
    v=np.maximum(v,0);return 1/np.sqrt((np.sin(a)/(.205+.10*v**.8))**2+(np.cos(a)/(.165+.115*v**.8))**2)+o
for n,a in zip(CN,CA):
    r=math.radians(a);m.chain(n,'hips',[V(math.sin(r),0,math.cos(r))*float(rad(r,v,.02))+V(0,TOP-LN*v,0) for v in np.linspace(0,1,4)],kind='skirt',stiff=.22)
m.chain('tab','hips',[V(0,1.08-.6*v,.19+.05*v) for v in np.linspace(0,1,4)],kind='skirt',stiff=.12)
SKW=skirt_skin(m,CN,CA,TOP,LN,njoint=3)
t0=torso(j,s,w,.012,1.06)
# ---- under-robe: torso + arms
def arm(p):
    h,a,L=limb_uv(p,ua,el);q=h/L;d=smin(rc(p,ua-D45*.02,el,.082,.072),rc(p,el,wr-D45*.03,.070,.052),.02)
    return d-.005*np.sin(q*22+1.7*np.sin(a*2)+a)*ss(.2,1,q)-.003*np.sin(a*5+q*8)+.003*wob(p,40,5)
def robe(p):
    ax=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);return smin(t0(p)-.006-.004*np.sin(p[:,1]*55+3*np.arctan2(p[:,0],p[:,2])),arm(ax),.05)
m.sdf(cut(robe,(V(0,1.03,0),V(0,-1,0)),(V(0,1.68,0),V(0,1,0))),(-.68,1.0,-.24),(.68,1.72,.24),.0092,'cloth_dark',SHO+['foarm.L','foarm.R','neck'],tris=22000,k=.028)
# ---- cuirass
def cuir(p):
    x=np.abs(p[:,0]);y=p[:,1];q=np.stack([x,y,p[:,2]],1);d=t0(p)-.026
    d=smin(d,ell(q,(.07,1.50,.085),(.13,.085,.055)),.05)
    r=np.hypot(x,y-1.45);fr=(p[:,2]>0)
    d=d-.0045*fr*1.0*(np.exp(-((r-.128)/.006)**2)+np.exp(-((r-.146)/.004)**2))-.004*np.exp(-(x/.006)**2)*fr
    a=np.arctan2(y-1.45,x);d=d-.0034*fr*np.clip(np.sin(a*9+r*30),0,1)*ss(.15,.165,r)*ss(.26,.2,r)*ss(1.30,1.34,y)
    d=d-.003*(~fr)*np.exp(-((x-.055-.05*np.sin((y-1.2)*9))/.006)**2)-.005*(~fr)*np.exp(-(x/.009)**2)
    hole=.092-np.sqrt(((y-1.555)*1.0)**2+(p[:,2]+.01)**2+(np.maximum(0,.285-x)*1.15)**2);bot=1.265-.03*np.cos(x*9)-y
    return smax(smax(smax(d,hole,.008),bot,.004),y-1.655+.35*np.maximum(.0,.11-x)*0,.004)
m.sdf(cuir,(-.36,1.2,-.24),(.36,1.68,.25),.0068,'plate',['chest','spine'],tris=18000)
c=V(0,1.45,.30);P0=np.array([c])
for _ in range(50): P0[0,2]-=cuir(P0)[0]*.8
c=P0[0];n=nrm(V(0,.12,1));xa=V(1,0,0);ya=np.cross(n,xa);RD=.112
m.add(dome(c-n*.018,n,RD,.36,48,12),'gold','chest')
def onD(a,R,o=0): return c-n*.018+n*(.36*RD*math.sqrt(max(0,1-(R/(RD*1.001))**2))+o)+(xa*math.cos(a)+ya*math.sin(a))*R
for Rr,r in((RD,.0075),(.082,.0035),(.074,.0025),(.026,.0045)): m.add(tube([onD(a,Rr) for a in np.linspace(0,6.283,60)],r,8,cap=False),'gold','chest')
for i in range(16): m.add(dome(onD(i/16*6.283,.095),n,.0062,.8,8,3),'plate','chest')
g=[]
for i in range(9):
    a=i/9*6.283;g.append(tube([onD(a+t*1.0,.030+.040*t,.001+.003*math.sin(t*3.1)) for t in np.linspace(0,1,9)],[.005,.005,.0048,.0045,.004,.0035,.003,.002,.001],6))
m.add(merge(g),'plate','chest');m.add(dome(onD(0,0,-.004),n,.021,.7,18,5),'glow','chest')
for x in(1,-1):
    st_=[V(.128*x,1.675,-.09),V(.135*x,1.70,-.02),V(.135*x,1.655,.09),V(.125*x,1.575,.150)];P=spline(st_,20);m.add(band(P,nrm(P-V(.1*x,1.52,0)),.05,.008,5),'leather',['chest','clav.L','clav.R'])
    m.add(dome(P[15]+nrm(P[15]-V(.1*x,1.52,0))*.008,P[15]-V(.1*x,1.52,0),.014,.6,12,4),'gold','chest')
# abdomen lamellar
bS=ray_surface(t0,1.30,1.075,.022,72,10)
lamellar(m,lambda u,v:bS(-178+356*u,v),5,30,'lacquer','cord',lambda v:m.auto(v,['hips','spine','chest']),.0045,ref=V(0,1.18,0))
# rope belt, knot, charms
P,D=surf_loop(lambda p:t0(p)-.03,(0,1.085,0),(0,1,0),(0,0,-1),130,off=.018);m.add(rope(P,.027,3,17,9),'rope','hips')
fz=P[65][2]
m.add(rope(spline([V(math.cos(a)*(.05),1.085+math.sin(a*2)*.03,fz+.022+.016*math.cos(a*3)) for a in np.linspace(0,6.283,14)],80),.019,3,9,8),'rope','hips')
for x in(1,-1):
    pp=spline([V(.02*x,1.07,fz+.02),V(.055*x,1.0,fz+.045),V(.07*x,.9,fz+.055),V(.075*x,.80,fz+.058)],40);wt=lambda v:(['tab_0','tab_1','hips'],np.stack([np.interp(1.08-v[:,1],[.0,.1,.3],[0,1,.2]),np.interp(1.08-v[:,1],[.1,.3],[0,.8]),np.interp(1.08-v[:,1],[0,.1],[1,0])],1))
    g=rope(pp,.015,3,7,7);m.add(g,'rope',wt(g[0]))
    g=merge([tube([pp[-1]+V(math.cos(a)*.008,.01,math.sin(a)*.008),pp[-1]+V(math.cos(a)*.022,-.05,math.sin(a)*.022),pp[-1]+V(math.cos(a)*.026,-.11,math.sin(a)*.026)],[.004,.005,.001],5) for a in np.linspace(0,6.283,22)]);m.add(g,'rope',wt(g[0]))
def skull(c,r):
    def f(p):
        q=(p-c)/r;x=np.abs(q[:,0]);q=np.stack([x,q[:,1],q[:,2]],1);d=un(.25,ell(q,(0,.15,-.1),(.72,.75,.9)),ell(q,(0,-.45,.25),(.46,.5,.5)))
        d=smax(d,-ell(q,(.3,-.05,.72),(.22,.2,.4)),.08);d=smax(d,-ell(q,(0,-.32,.8),(.09,.14,.3)),.05);d=smax(d,-(np.abs(q[:,1]+.68)-.03+((q[:,2]<.3)*1.)),.05);return (d-.02*np.clip(np.sin(x*24),0,1)*(q[:,1]<-.5)*(q[:,2]>.3))*r
    return f
for a in(-52,-30,30,52):
    r=math.radians(a);c=V(math.sin(r)*.265,1.02-.006*abs(a)/10,math.cos(r)*.235+.012);g=sdf_mesh(skull(c,.034),c-.045,c+.045,.0035);v,F=decimate(g[0],g[1],.45);m.add((v,F),'bone',SKW(v)); m.add(tube([c+V(0,.03,0),c+V(0,.075,-.01)],.004,6),'cord','hips')
# ---- under skirt (tattered) and tassets
hem=lambda a:.93+.06*np.sin(a*5+1)+.05*np.sin(a*13)+.035*np.sin(a*29+2)
def cl(u,v):
    a=np.radians(-172+344*u);vv=v*hem(a)*1.13;f=(.004+.018*vv)*(np.sin(a*9)+.4*np.sin(a*21));r=rad(a,vv,-.012+f);return np.stack([np.sin(a)*r,TOP-LN*vv,np.cos(a)*r],-1)
g=shell(cl,170,24,.004,ref=(0,.8,0));m.add(g,'cloth_red',SKW(g[0]))
for n,a in zip(CN,CA):
    hw=25 if abs(a)!=90 else 27;W=skirt_skin(m,[n],[a],TOP,LN,njoint=3)
    def S(u,v,a=a,hw=hw):
        g=np.radians(a-hw+2*hw*u);vv=.02+v*.70;r=rad(g,vv,.028+.012*np.cos((u-.5)*3.1));return np.stack([np.sin(g)*r,TOP-LN*vv,np.cos(g)*r],-1)
    lamellar(m,S,7,7,'lacquer','cord',W,.0048,ref=V(0,.85,0))
    g=shell(lambda u,v:S(u,.985+.10*v)+0,20,5,.009,.004,ref=(0,.7,0));m.add(g,'gold',W(g[0]))
    for uu in np.linspace(.08,.92,6):
        p=S(np.array([uu]),np.array([1.03]))[0];q=nrm(p*V(1,0,1));g=dome(p+q*.011,q,.0065,.9,8,3);m.add(g,'plate',W(g[0]))
def Tb(u,v):
    vv=v*(1+.05*np.sin(u*17)+.04*np.sin(u*41));return np.stack([(u-.5)*(.17-.02*v),1.06-.58*vv,.200+.055*v+.006*np.sin(u*13)*v],-1)
tw=lambda v:(['tab_0','tab_1','tab_2','hips'],np.stack([np.interp(1.08-v[:,1],[0,.1,.3,.5],[0,1,0,0]),np.interp(1.08-v[:,1],[.1,.3,.5],[0,1,0]),np.interp(1.08-v[:,1],[.3,.5],[0,1]),np.interp(1.08-v[:,1],[0,.1],[1,0])],1))
g=shell(Tb,26,24,.005,ref=(0,.8,0));m.add(g,'trim',tw(g[0]),mask=.85)
# ---- head: demon mask and helm
hc=j['head']+V(0,.112,.005)*s;hS=s*1.04
def loc(p): q=(p-hc)/hS;return np.stack([np.abs(q[:,0]),q[:,1],q[:,2]],1)
def neck(p): return rc(p,V(0,1.52*s,-.025),hc+V(0,-.03,-.02),.074,.066)-.003*np.sin(p[:,1]*160)
m.sdf(cut(neck,(V(0,1.55*s,0),V(0,-1,0))),(-.12,1.66,-.13),(.12,1.86,.11),.006,'leather',SK,tris=2500)
def mask(p):
    q=loc(p);x,y,z=q.T
    d=un(.02,ell(q,(0,-.008,.026),(.072,.102,.078)),rc(q,(.012,.020,.104),(.062,.056,.072),.0135,.011),ell(q,(.045,-.016,.076),(.024,.015,.022),rot((0,0,1),24)),ell(q,(0,-.105,.080),(.028,.020,.026)))
    d=smin(d,rc(q,(0,.022,.102),(0,-.018,.124),.0095,.0135),.012);d=smin(d,ell(q,(.017,-.022,.114),(.0115,.0095,.0135)),.006);d=smax(d,-ell(q,(.014,-.029,.124),(.0055,.005,.008)),.003)
    d=smax(d,-ell(q,(.033,.007,.105),(.0195,.0070,.035),rot((0,0,1),20)),.006)
    qm=np.stack([x,y+7*x*x+.0*x,z],1);mo=ell(qm,(0,-.060,.105),(.052,.0150,.040));d=smin(d,np.maximum(np.abs(mo-.002)-.0042,.072-z),.007);d=smax(d,-mo,.003);d=np.minimum(d,ell(q,(0,-.03,.015),(.062,.085,.066)))
    for i in range(3): d=d-.0024*np.exp(-((y-.040-.011*i-.25*x)/.0028)**2)*(z>.05)*(x<.05)
    d=d-.0028*np.exp(-((np.hypot(x-.046,y+.024)-.028)/.003)**2)*(z>.04)-.002*np.exp(-((np.hypot(x-.046,y+.024)-.036)/.0025)**2)*(z>.04)
    return smax(d,-(z+.005),.003)*hS
m.sdf(mask,hc+V(-.1,-.15,-.02),hc+V(.1,.1,.17),.0029,'lacquer','head',tris=13000)
HP=lambda x,y,z:hc+V(x,y,z)*hS
for x in(1,-1):
    m.add(dome(HP(.033*x,.006,.079),V(0,0,1),.0088,1,14,6),'glow','head')
    for a,b,r in(((.040,-.056,.106),(.046,-.100,.116),.0066),((.028,-.082,.112),(.036,-.030,.136),.0070)): 
        A,B_=V(*a)*V(x,1,1),V(*b)*V(x,1,1);m.add(tube(spline([HP(*A),HP(*((A+B_)/2+V(.004*x,0,.007))),HP(*B_)],8),np.array([1,1,.95,.85,.7,.5,.3,.06])*r*hS,9),'bone','head')
    for i in range(5):
        xx=.0042+.0083*i;dy=-7*xx*xx
        for yy,sg in((-.0475,-1),(-.0735,1)): m.add(tube([HP(xx*x,yy+dy,.128-.0014*i*i-.002),HP(xx*x,yy+dy+.0100*sg,.1275-.0014*i*i)],[.0045,.0030],7),'bone','head')
    H=spline([HP(.052*x,.085,.050),HP(.090*x,.135,.062),HP(.135*x,.185,.040),HP(.150*x,.255,.0),HP(.120*x,.325,-.022)],36);t=np.linspace(0,1,36);m.add(tube(H,.027*(1-t)**.75*(1+.07*np.abs(np.sin(t*44)))+.001,16),'horn','head')
    m.add(tube([H[1]+(H[3]-H[1])*k for k in np.linspace(-.3,1,4)],[.030,.034,.033,.029],16),'gold','head')
def helm(p):
    q=loc(p);x,y,z=q.T;d=ell(q,(0,.040,-.012),(.090,.104,.112));d=d-.0035*np.exp(-(x/.007)**2)*(z<.09)-.0022*np.clip(np.cos(np.arctan2(x,z+.012)*16),.6,1)*ss(.142,.09,y)
    return smax(d,(.030+.32*np.maximum(z-.03,0)-.0*x)-y,.004)*hS
m.sdf(helm,hc+V(-.12,.0,-.15),hc+V(.12,.18,.13),.0046,'plate','head',tris=7000)
HR=lambda y:float(1)
def brim(u,v):
    a=np.radians(-82+164*u);r=.112+.030*v;return hc+np.stack([np.sin(a)*r*.93,.062+.022*np.cos(a)-.018*v+.02*np.exp(-(a/.16)**2)*(1-v),np.cos(a)*r*1.05-.008],-1)*hS
m.add(shell(brim,40,6,.005,.003,ref=hc-V(0,.1,0)),'gold','head')
cr=HP(0,.098,.104);g=[]
for i in range(-3,4):   # flame crest
    a=i*.33;L=.085-.012*abs(i);g.append(shell(lambda u,v,a=a,L=L:cr+np.stack([np.sin(a+.25*np.sin(v*3)*np.sign(i))*L*v+(u-.5)*.024*np.maximum(1-v,0)**.7*np.cos(a),np.cos(a)*L*v-(u-.5)*.024*np.maximum(1-v,0)**.7*np.sin(a),.004+.03*v*v*0-.012*abs(i)*.4+0*u],-1),5,9,.0035,.0015,ref=cr-V(0,0,.1)))
m.add(merge(g),'gold','head');m.add(dome(cr+V(0,.0,.006),V(0,.1,1),.016,.8,16,5),'glow','head')
for i in range(5):   # neck guard lames
    def S(u,v,i=i):
        a=np.radians(66+228*u);r=.100+.017*i+.022*v;return hc+np.stack([np.sin(a)*r,.030-.031*i-.036*v+0*u,np.cos(a)*r*1.02-.012],-1)*hS
    m.add(shell(S,42,4,.0045,.002,ref=hc),'lacquer' if i%2 else 'plate','head')
    for uu in np.linspace(.04,.96,13): p=S(np.array([uu]),np.array([.75]))[0];n=nrm((p-hc)*V(1,0,1));m.add(dome(p+n*.006,n,.0042,.8,6,2),'gold','head')
mp=[HP(0,.140,-.03),HP(0,.175,-.085),HP(0,.11,-.17),HP(0,-.03,-.215),HP(0,-.19,-.225),HP(0,-.34,-.215)];mb=m.chain('mane','head',mp,kind='hair',stiff=.08);cs=[]
for i in range(130):
    t=np.linspace(0,1,15);P=spline(mp,15);a=rng.uniform(0,6.28);r=math.sqrt(rng.random());P=P+np.stack([math.cos(a)*r*(.018+.085*t),rng.uniform(-.09,.05)*t,math.sin(a)*r*(.018+.045*t)],1);cs.append(tube(P,.0062*(1-t**2.4)*rng.uniform(.6,1.2)+.0004,5,flat=.5))
m.add(merge(cs),'hair',mb,k=.035)
bd=[HP(0,-.105,.085),HP(0,-.17,.098),HP(0,-.24,.09)];bb=m.chain('beard','head',bd,kind='hair',stiff=.2);cs=[]
for i in range(46):
    t=np.linspace(0,1,9);x=rng.uniform(-1,1);cs.append(tube(spline(bd,9)+np.stack([x*.034*(1-.4*t),-.05*t*(1-abs(x))*rng.random()+.03*abs(x)*np.ones(9),-.03*abs(x)*np.ones(9)+rng.normal()*.006*t],1),.0042*(1-t**2)+.0003,5,flat=.5))
m.add(merge(cs),'hair',bb+['head'],k=.02)
# ---- torn cape
xs=[-.17,0,.17]
for k,x in enumerate(xs): m.chain(f'cape{k}','chest',[V(x*(1+.25*v),1.60-1.12*v,-.185-.075*math.sin(min(v*2.2,1.57))-.02*v) for v in np.linspace(0,1,6)],kind='cape',stiff=.03)
def cape(u,v):
    vv=v*(1+.07*np.sin(u*9+1)+.05*np.sin(u*23)+.035*np.sin(u*47));x=(u-.5)*2*.215*(1+.3*vv);return np.stack([x,1.625-1.12*vv-.03*np.cos(u*6.28)*(1-vv),-.182-.075*np.sin(np.minimum(vv*2.2,1.57))-.02*vv+(.006+.020*vv)*np.sin(u*26+1.2*np.sin(vv*5))+.05*np.abs(u-.5)**2*4*(1-vv)],-1)
def capew(v):
    nm=[f'cape{k}_{i}' for k in range(3) for i in range(5)]+['chest'];W=np.zeros((len(v),16));t=np.clip((1.60-v[:,1])/1.12,0,1)*5-.5;wx=np.stack([np.clip(-v[:,0]/.19,0,1),1-np.clip(np.abs(v[:,0])/.19,0,1),np.clip(v[:,0]/.19,0,1)],1);i0=np.floor(t).astype(int);fr=t-i0;r=np.arange(len(v))
    for k in range(3):
        for di,wt in((0,1-fr),(1,fr)):
            i=np.minimum(i0+di,4);np.add.at(W,(r,np.where(i<0,15,k*5+np.maximum(i,0))),wx[:,k]*wt)
    return nm,W
g=shell(cape,64,44,.005,ref=(0,1.1,0));m.add(g,'cloth_red',capew(g[0]))
P=np.stack([np.linspace(-.23,.23,40),1.628-.03*np.cos(np.linspace(0,6.28,40)),np.full(40,-.176)],1);m.add(rope(P,.02,3,9,8),'cloth_dark','chest')
# ---- arms
st=len(m.parts);H=1.17
m.sdf(cut(hand_sdf(j,H,.002),(wr-D45*.03,-D45)),wr+V(-.08,-.17,-.09),wr+V(.16,.08,.10),.0038,'leather',['hand.L'],tris=6000)
HL=lambda x,y,z:wr+AR@(V(x,y,z)*H)
for z in(.033,.011,-.011,-.032):
    m.add(tube([HL(.086,.012,z),HL(.103,.022,z),HL(.118,.034,z)],[.0125,.0095,.001],8),'plate','hand.L')
    for a,b in(((.100,.0,z),(.120,-.018,z)),((.118,-.034,z),(.103,-.056,z))): m.add(tube([HL(*a),HL(*b)],[.0145,.0135],8),'plate','hand.L')
for i in range(3): m.add(shell(lambda u,v,i=i:np.stack([(.004+.028*i+.032*v)*H,(.022-.002*i+.006*np.cos((u-.5)*3)+.003*v)*H,(u-.5)*.092*H],-1)@AR.T+wr,10,4,.004,.002,ref=wr),'plate','hand.L')
def vam(p):
    h,a,L=limb_uv(p,el,wr);q=h/L;d=rc(p,el+D45*.04,wr-D45*.01,.070,.049);b=nrm(p-el-D45*h[:,None])@BK
    d=d-.007*np.exp(-((q-.17)/.035)**2)-.005*np.exp(-((q-.95)/.03)**2)-.0045*np.clip(np.cos(a*7),.5,1)*ss(.24,.3,q)*ss(.9,.84,q);return smax(d,np.maximum((.12-q)*L,(q-1.0)*L),.004)
m.sdf(vam,np.minimum(el,wr)-.1,np.maximum(el,wr)+.1,.0052,'plate','foarm.L',tris=7000)
for q,r in((.17,.0745),(.95,.056)): m.add(tube([el+(wr-el)*q+r*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,36)],.0058,8,cap=False),'gold','foarm.L')
for i,q in enumerate((.34,.52,.70)): c=el+(wr-el)*q;m.add(tube([c+BK*.055,c+BK*.080-D45*.004,c+BK*(.115-.01*i)-D45*.02],[.015,.0095,.0008],10),'horn','foarm.L');m.add(tube([c+BK*.063+(D45*math.cos(a)+Z*math.sin(a))*.0165 for a in np.linspace(0,6.283,16)],.0035,6,cap=False),'gold','foarm.L')
m.add(dome(el-D45*.0-BK*0+V(.0,0,-.045),V(.3,.3,-1),.058,.75,18,6),'plate','foarm.L')
face=nrm(V(.72,.70,.0));y_=np.cross(D45,face)
def LS(u,v): g=np.radians(-105+210*u);t=.42+.46*v;r=.090-.004*v;return ua+D45*(t*np.linalg.norm(el-ua))[...,None]+(np.cos(g)*r)[...,None]*face+(np.sin(g)*r)[...,None]*y_
lamellar(m,LS,4,11,'lacquer','cord','uparm.L',.0042,ref=ua+D45*.2)
for i in range(6):
    a_=-.42+.145*i;R=.150-.0035*i-(.03 if i==0 else 0);F=nrm(V(.62,.80,0))
    limb_shell(m,ua+V(.02,-.012,0),el+V(.02,-.012,0),a_,a_+.21,-88,88,lambda t,g,a_=a_,R=R:R+.022*(t-a_)/.21-.012*np.abs(np.sin(g))**3,'plate' if i%2==0 else 'lacquer',None or ['clav.L','uparm.L'] and 'uparm.L',34,5,.0052,.004,face=F)
    for a in range(-80,81,20):
        yy=np.cross(D45,F);n=F*math.cos(math.radians(a))+yy*math.sin(math.radians(a));L=np.linalg.norm(el-ua);m.add(dome(ua+V(.02,-.012,0)+D45*(a_+.18)*L+n*(R+.0255-.012*abs(math.sin(math.radians(a)))**3),n,.0062,.8,7,3),'gold','uparm.L')
Fp=nrm(V(.62,.80,0));bc=ua+V(.02,-.012,0)+Fp*.148-D45*.03
sk=skull(V(0,0,0),.060);Rb=np.stack([nrm(np.cross(D45,Fp))*-1,-D45,Fp],1)
g=sdf_mesh(sk,V(-.075,-.075,-.075),V(.075,.075,.075),.0055);v,F_=decimate(g[0],g[1],.6);v2=v@Rb.T+bc
if np.linalg.det(Rb)<0: F_=[f[::-1] for f in F_]
m.add((v2,F_),'gold','uparm.L')
for a,l in((-34,.11),(0,.14),(34,.11)):
    yy=np.cross(D45,Fp);n=Fp*math.cos(math.radians(a))+yy*math.sin(math.radians(a));c=ua+V(.02,-.012,0)+D45*.075+n*.155;m.add(tube(spline([c,c+n*l*.5+V(.01,.01,0),c+n*l*.9+V(-.0,.045,0)],10),.017*(1-np.linspace(0,1,10))**.8+.0008,11),'horn','uparm.L')
# ---- legs
def leg(p):
    h,a,L=limb_uv(p,th,kn_);d=smin(rc(p,th+V(0,.02,0),kn_,.112,.088),rc(p,kn_,kn_+(an-kn_)*.3,.09,.08),.03);y=p[:,1];return d-.008*np.sin(a*5+y*18+1.5*np.sin(y*13))*ss(1.0,.85,y)-.007*np.sin(y*75+a*1.4)*ss(.66,.5,y)
m.sdf(cut(leg,(V(0,1.10,0),V(0,1,0)),(V(-.005,.9,0),V(-1,0,0))),(-.02,.33,-.16),(.30,1.13,.16),.0105,'cloth_dark',['hips','thigh.L','shin.L'],tris=8000,k=.03)
def grv(p):
    q=np.clip((kn_[1]-p[:,1])/(kn_[1]-an[1]),-.2,1.1);c=kn_+(an-kn_)*q[:,None];a=np.arctan2(p[:,0]-c[:,0],p[:,2]-c[:,2]);d=smin(rc(p,kn_+(an-kn_)*.22,kn_+(an-kn_)*.55,.082,.074),rc(p,kn_+(an-kn_)*.55,an+V(0,.02,0),.074,.058),.03)
    d=d-.010*np.exp(-(a/.16)**2)-.004*np.exp(-((np.abs(a)-.7)/.07)**2)-.007*np.exp(-((q-.12)/.03)**2)-.006*np.exp(-((q-.93)/.03)**2)-.003*np.clip(np.sin(q*70+np.abs(a)*5),.3,1)*(np.abs(a)<.62)*(np.abs(a)>.2);return smax(d,np.maximum((.08-q),(q-.99))*.42,.004)
m.sdf(grv,an+V(-.12,-.05,-.12),kn_+V(.12,.02,.13),.0058,'plate','shin.L',tris=9000)
m.add(dome(kn_+V(0,.0,.055),V(0,.15,1),.074,.72,22,7),'plate','shin.L');m.add(tube([kn_+V(math.cos(a)*.060,.004+math.sin(a)*.060,.080) for a in np.linspace(0,6.283,30)],.005,8,cap=False),'gold','shin.L');m.add(tube([kn_+V(0,.01,.095),kn_+V(0,.025,.13),kn_+V(0,.055,.158)],[.019,.012,.001],11),'horn','shin.L')
def boot(p):
    f=un(.03,rc(p,an+V(0,-.03,-.035),to+V(0,.022,-.02),.056,.052),rc(p,to+V(0,.016,-.02),to+V(.002,.008,.065),.052,.040),ell(p,an+V(0,-.045,-.03),(.044,.050,.044)));return smax(f,-(p[:,1]-.002),.005)
m.sdf(boot,(.05,-.01,-.16),(.26,.20,.27),.0072,'leather',['foot.L','toe.L'],tris=4500,k=.02)
for i in range(6):
    t=i/6
    def S(u,v,t=t):
        z=lerp(an[2]+.035,to[2]+.115,t+v*.23);g=np.radians(-88+176*u);tt=np.clip((z-an[2])/(to[2]-an[2]+.05),0,1);r=lerp(.074,.060,tt);cx=lerp(an[0],to[0]+.002,tt);return np.stack([cx+np.sin(g)*(r-.004),.030+np.cos(g)*lerp(.098,.044,tt**.7)+0*z,z],-1)
    m.add(shell(S,18,4,.0045,.0025,ref=V(an[0],0,an[2]+.1)),'plate',['foot.L','toe.L'],k=.02)
m.mirror(st)
print('tris',m.tris());export(m,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/rakshasa.glb'))
if '--dbg' in sys.argv:
    for i,p in enumerate(m.parts):
        v=p['v'];a=(np.abs(v[:,0])<.03)&(v[:,1]<.33)&(v[:,1]>.03);b=(v[:,1]>hc[1]-.0)&(v[:,2]>.06)&(np.abs(np.abs(v[:,0])-.04)<.02)
        if a.sum() or b.sum(): print('DBG',i,p['mat'],p['names'][:2],a.sum(),b.sum(),v.min(0).round(2),v.max(0).round(2))
