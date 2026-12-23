"""The weapons of Shi Gu, Qing Luo and Lu Yan, and the grave markers. +y away from the hand, the hand at y = 0."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
_h=os.path.dirname(os.path.abspath(__file__));A=os.path.join(_h,'../assets/models/')
src=open(os.path.join(_h,'weapons.py')).read();exec(src[src.index('def blade('):src.index('# ---- jian')])
src=open(os.path.join(_h,'weapons3.py')).read();exec(src[src.index('Z=V(0,0,1)'):src.index('# ---- Wei Shan')])
TAU=2*np.pi;rng=np.random.default_rng(3)
ONLY=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
want=lambda n:not ONLY or n in ONLY
def cyl(a,ys,rs): return tube(np.stack([0*np.asarray(ys,float),ys,0*np.asarray(ys,float)],1),rs,a)
# ---- Shi Gu: the coffin, held by an iron yoke at its foot
if want('coffin'):
    m=Model('Coffin');W=lambda y:lerp(.150,.205,ss(.18,.95,y))*(1-.16*ss(1.05,1.40,y));B0,B1=.20,1.40
    def cof(p):
        x,y,z=p.T;w=W(y);body=np.maximum(np.maximum(np.abs(x)-w,np.abs(z+.012)-.108-.018*ss(.2,1.,y)),np.maximum(B0-y,y-B1));lid=np.maximum(np.maximum(np.abs(x)-w-.020,np.abs(z-.150+.75*x*x)-.034),np.maximum(B0-.02-y,y-B1-.030));foot=np.maximum(np.maximum(np.abs(x)-w-.012,np.abs(z+.142)-.020),np.maximum(B0-.01-y,y-B1-.012))
        d=np.minimum(np.minimum(body,lid),foot);r=np.maximum(np.abs(np.abs(x)-w*.60)-.004,z-.0);fr=np.exp(-((np.abs(y-.80)-.44)/.007)**2)+np.exp(-((np.abs(x)-w*.72)/.007)**2)*(np.abs(y-.80)<.44);return d+.0035*np.clip(fr,0,1)*(z>.1)-.0010*np.exp(-((((x+.2)%.082)-.041)/.0035)**2)*0+.0030*np.exp(-((((x+.003*np.sin(y*7)+.2)%.080)-.040)/.0028)**2)
    v,q=sdf_mesh(cof,(-.26,.14,-.20),(.26,1.47,.22),.0095);v,q=decimate(v,q,.75);m.add((v,q),'lacquer','r')
    seam=lambda y,s_:V(s_*(W(y)+.004),y,.106);ys=np.linspace(B0+.01,B1-.01,40)
    for s_ in(1,-1): m.add(tube([seam(y,s_) for y in ys],.0085+.0035*np.sin(ys*37),6),'glow','r')
    m.add(tube([V(x,B1+.004,.107) for x in np.linspace(-.17,.17,14)],.008,6),'glow','r');m.add(tube([V(x,B0-.004,.107) for x in np.linspace(-.14,.14,14)],.008,6),'glow','r')
    top=lambda x,y,o=0.:V(x,y,.184-.75*x*x+o)
    def rel(P,w,mat): m.add(tube([top(x,y,.001) for x,y in P],w,6,flat=.75),mat,'r')
    for r0,r1 in((.075,.0065),(.058,.003)): rel([(math.cos(a)*r0,1.09+math.sin(a)*r0) for a in np.linspace(0,TAU,40)],r1,'gold')     # longevity seal and clouds
    for k in(-.036,-.018,0,.018,.036): rel([(x,1.09+k) for x in np.linspace(-.036+abs(k)*.4,.036-abs(k)*.4,6)],.0042,'gold')
    rel([(0,1.09-.046),(0,1.09),(0,1.136)],.0042,'gold')
    for cy in(.46,.62,.78):
        for s_ in(1,-1): t=np.linspace(0,1,34);a=t*9;R=.012+.034*t;rel(list(zip(s_*(.062+np.cos(a)*R*.9),cy+np.sin(a)*R)),.0045*(1.1-t*.5),'gold')
    rel([(.004*np.sin(y*50),y) for y in np.linspace(.36,.92,30)],.0040,'gold')
    for y in(.29,.96,1.27):  # iron bands
        w=W(y)+.026;P=[V(-w,y,-.02),V(-w,y,.112),V(-w+.012,y,.150)]+[V(x,y,.190-.75*x*x) for x in np.linspace(-w+.022,w-.022,12)]+[V(w-.012,y,.150),V(w,y,.112),V(w,y,-.02),V(w,y,-.150),V(w-.02,y,-.172),V(0,y,-.172),V(-w+.02,y,-.172),V(-w,y,-.150),V(-w,y,-.02)];P=np.array(P)
        c=np.array([0,y,0]);m.add((lambda D:(np.concatenate([P+D*.004+V(0,.024,0),P+D*.012+V(0,.020,0),P+D*.012-V(0,.020,0),P+D*.004-V(0,.024,0)]),[tuple(f) for f in gridfaces(4,len(P))]))(nrm(P-c)),'iron','r')
        for x in(-.10,0,.10): m.add(dome(top(x,y,.008),V(0,0,1),.010,.7,9,3),'iron','r')
        for s_ in(1,-1): m.add(dome(V(s_*(w+.010),y,.04),V(s_,0,0),.012,.7,9,3),'iron','r')
    for i,(x,y,a) in enumerate(((-.085,.93,8),(.095,.70,-12),(-.07,.35,-5),(.08,1.22,14))): # seals pasted over the lid
        R=rot((0,0,1),a);S=lambda u,v:(lambda q:np.stack([q[...,0],q[...,1],.1885-.75*q[...,0]**2+.003*np.sin(v*6+i)],-1))(V(x,y,0)+np.stack([(u-.5)*.062,-.16*(v-.5),0*u],-1)@R.T);m.add(shell(S,8,10,.0016,ref=V(x,y,0)),'paper','r')
        for vv,wd in((.14,.6),(.30,.4),(.46,.7),(.80,.6)): m.add(tube(S(np.linspace(.5-wd/2,.5+wd/2,6),np.full(6,vv))+V(0,0,.0026),.0032*np.array([.5,1,.9,.9,1,.5]),5,flat=.4,up=Z),'ink','r')
        m.add(tube(S(np.full(8,.5),np.linspace(.12,.9,8))+V(0,0,.0026),.0030,5,flat=.4,up=Z),'ink','r')
    for s_ in(1,-1):  # ring handles
        for y in(.52,1.10): c=V(s_*(W(y)+.012),y,0);m.add(dome(c,V(s_,0,0),.026,.4,14,3),'gold','r');m.add(tube([c+V(s_*(.014+.010*math.sin(a)),-.034+.036*math.sin(a),.036*math.cos(a)) for a in np.linspace(0,TAU,22)],.0065,7,cap=False),'iron','r')
    P=[V(s_*x,y,z) for s_,x,y,z in((-1,.20,1.32,.12),(-1,.05,1.20,.21),(1,.10,1.06,.205),(1,.225,.92,.10),(1,.225,.86,-.06),(1,.05,.74,-.20),(-1,.12,.62,-.20),(-1,.215,.50,-.03),(-1,.20,.44,.12),(-1,.03,.36,.21),(1,.19,.25,.13))];m.add(links(spline(P,120),.054,.036,.0068),'iron','r')
    m.add(tube([V(0,-.30,0),V(0,-.1,0),V(0,.12,0),V(0,.20,0)],[.0215,.0225,.0225,.030],14),'iron','r');wrap(m,-.26,.10,.0235,'cloth_light',14,.0045,1)
    for y in(-.29,.115): m.add(turned((0,y-.012,0),(0,1,0),[(0,.022),(.006,.031),(.020,.031),(.026,.022)],16),'iron','r')
    for s_ in(1,-1): m.add(tube(spline([V(0,.135,0),V(.09*s_,.140,0),V(.150*s_,.180,0),V(.165*s_,.26,.0)],14),[.020]*12+[.018,.016],9),'iron','r')
    ring(m,V(0,-.335,0),.032,.0075,'iron');m.add(links([V(0,-.36,0),V(.02,-.46,.01),V(.0,-.56,0)],.046,.032,.0060),'iron','r');out(m,'coffin')
# ---- a temple bell on a pole, mouth away from the hand
if want('bell'):
    m=Model('Bell');yy=np.linspace(-.62,.98,120);m.add(tube(np.stack([.004*np.sin(yy*4),yy,0*yy],1),.0185-.002*(yy+.62)/1.6,14),'wood','r')
    for a,b in((-.50,-.24),(-.10,.16)): wrap(m,a,b,.0195,'cloth_light',9,.0040,1)
    for y in(-.60,-.20,.20,.55,.90): m.add(turned((0,y-.014,0),(0,1,0),[(0,.019),(.007,.026),(.021,.026),(.028,.019)],16),'iron','r')
    m.add(turned((0,-.70,0),(0,1,0),[(0,.002),(.05,.014),(.075,.022),(.09,.018)],14),'iron','r')
    def bel(p):
        x,y,z=p.T;r=np.hypot(x,z);a=np.arctan2(z,x);t=np.clip((y-1.02)/.40,0,1);R=.098+.030*t**.8+.052*t**5+.030*(1-np.exp(-t*9))-.028;d=np.maximum(r-R,np.maximum(1.02-y,y-1.42-.008*np.cos(a*8)));d=np.maximum(d,-np.maximum(r-R+.022,1.06-y))
        for yb in(1.075,1.215,1.355): d=d-.0045*np.exp(-((y-yb)/.0065)**2)
        return d-.0026*np.exp(-((np.abs(np.sin(a*2)))/.09)**2)*(y<1.35)*(y>1.08)
    v,q=sdf_mesh(bel,(-.20,.99,-.20),(.20,1.44,.20),.0068);m.add((v,q),'gold','r')
    Rb=lambda y:float(.098+.030*((y-1.02)/.4)**.8+.052*((y-1.02)/.4)**5+.030*(1-math.exp(-(y-1.02)/.4*9))-.028)
    for q in range(4):
        for i in range(3):
            for k in range(3): a=q*TAU/4+.42+.36*i;y=1.105+.040*k;d=V(math.cos(a),0,math.sin(a));m.add(turned(d*(Rb(y)-.002)+V(0,y,0),d,[(0,.0095),(.006,.0085),(.015,.0060),(.019,.001)],9),'gold','r')
        a=q*TAU/4+TAU/8;d=V(math.cos(a),0,math.sin(a));X=V(-d[2],0,d[0])
        for P in([(-.026,1.25),(.026,1.25)],[(0,1.236),(0,1.335)],[(-.022,1.285),(.024,1.282)],[(-.004,1.30),(-.028,1.335)],[(.004,1.30),(.028,1.335)]): m.add(tube([d*(Rb(y)+.0012)+X*x+V(0,y,0) for x,y in P],[.0044,.0030],6,flat=.6),'glow','r')
    m.add(tube([V(0,1.05,0),V(.004,1.26,0)],.006,6),'iron','r');m.add(ball(V(.004,1.31,0),.036,16,10),'glow','r')
    for s_ in(1,-1): t=np.linspace(0,1,26);m.add(tube(np.stack([s_*(.018+.062*np.sin(t*3.0)),.90+.135*t+.02*np.sin(t*9),.012*np.sin(t*8)],1),.0145*(1-.45*t)*(1+.12*np.sin(t*50)),9),'gold','r')  # two dragons hold it
    for i in range(4): a=i*TAU/4;tassel(m,V(math.cos(a)*.018,.875,math.sin(a)*.018),.20,.022,'cord' if i%2 else 'cloth_red',11)
    for k,s_ in enumerate((1,-1)): ribbon(m,[V(.018*s_,.54,0),V(.06*s_,.48,.01),V(.055*s_,.37,0),V(.095*s_,.25,.01)],.015,'cloth_light');m.add(shell(lambda u,v,s_=s_:np.stack([s_*.024+(u-.5)*.004+s_*.010*v,.86-.15*v+0*u,(u-.5)*.050+.006*np.sin(v*5)],-1),6,8,.0014,ref=V(0,.8,0)),'paper','r')
    m.add(links([V(0,-.69,0),V(.02,-.78,.01),V(.0,-.88,0)],.040,.028,.0052),'iron','r');out(m,'bell')
# ---- a marker, driven into the ground by every slam
if want('marker'):
    m=Model('Marker')
    def sl(p):
        x,y,z=p.T;w=.165-.02*ss(.2,-.2,y);d=np.maximum(np.maximum(np.abs(x)-w,np.abs(z)-.052),np.maximum(-.25-y,y-.80));d=smax(d,np.hypot(x,(y-.64)*1.0)-w*1.0 if False else (y-.80+3.4*x*x),.01);n=.010*np.sin(x*31+y*17)*np.sin(y*23+z*40)+.006*np.sin(x*71+y*50);d=d+n*.6
        return smax(d,(x*.8+y-.86)*.75+.02*np.sin(z*60+x*30),.004)
    v,q=sdf_mesh(sl,(-.20,-.26,-.09),(.20,.84,.09),.0095);m.add((v,q),'stone','r')
    for P in([(-.06,.64),(.06,.645)],[(0,.69),(0,.56)],[(-.07,.565),(.07,.56)],[(-.05,.48),(.05,.485)],[(-.05,.48),(-.05,.38)],[(.05,.485),(.05,.38)],[(-.05,.38),(.05,.38)],[(-.05,.43),(.05,.43)],[(0,.32),(0,.16)],[(-.06,.27),(.065,.275)],[(-.03,.20),(-.07,.13)],[(.03,.20),(.07,.13)]):
        for s_ in(1,-1): m.add(tube([V(x,y,s_*.0535) for x,y in P],[.0085,.0060],6,flat=.7),'glow','r')
    for i in range(16): a=i*TAU/16+rng.normal()*.1;r=rng.uniform(.15,.27);c=V(math.cos(a)*r*1.1,.0,math.sin(a)*r*.75);m.add(ball(c,rng.uniform(.025,.055),6,4,sq=.7),'stone','r')
    m.add(links(spline([V(-.18,.56,.06),V(0,.50,.075),V(.18,.54,.06),V(.19,.52,-.05),V(0,.47,-.075),V(-.18,.52,-.05)],50),.046,.032,.0058),'iron','r');out(m,'marker')
# ---- Qing Luo: the whip sword in pieces. hilt at the hand, twelve links of blade, a fang at the end
if want('hilt'):
    m=Model('Hilt');m.add(tube([V(0,-.155,0),V(.002,-.07,0),V(0,.02,0),V(0,.075,0)],[.0125,.0150,.0140,.0155],14,flat=.82),'leather','r');wrap(m,-.135,.045,.0152,'cord',10,.0026,.84)
    def gd(p):  # a cobra's hood for a guard
        q=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);d=un(.012,ell(q,(0,.075,0),(.020,.034,.016)),ell(q,(.030,.066,0),(.030,.022,.009)),rc(q,(.045,.060,0),(.066,.092,.0),.0070,.0020));return d-.0012*np.sin(q[:,0]*300)*np.sin(p[:,1]*300)
    v,q=sdf_mesh(gd,(-.08,.03,-.03),(.08,.12,.03),.0026);m.add((v,q),'gold','r')
    for s_ in(1,-1): m.add(dome(V(.022*s_,.076,.0085),V(0,0,1),.0070,.6,10,3),'glow','r');m.add(dome(V(.022*s_,.076,-.0085),V(0,0,-1),.0070,.6,10,3),'glow','r')
    m.add(dome(V(0,.074,.015),V(0,0,1),.0095,.8,12,4),'jade','r');m.add(turned((0,-.178,0),(0,1,0),[(0,.003),(.008,.015),(.020,.0165),(.030,.012)],16),'gold','r');c=V(0,-.18,0);m.add(rope(spline([c,c+V(.016,-.05,0),c+V(.004,-.10,.004)],22),.0030,3,6,5),'cloth_jade','r');tassel(m,c+V(.004,-.10,.004),.14,.010,'cloth_jade',12);m.add(dome(c+V(.004,-.096,.004),V(0,-1,0),.010,1.2,12,5),'jade','r');out(m,'hilt')
def link(w0,w1,a,b,name):
    y=np.linspace(a,b,9);t=(y-a)/(b-a);w=lerp(w0,w1,t)+.0055*np.sin(t*3.14)*(1-t);m.add(blade(y,-w*(.94+.06*t),w,.0052*(1-.2*t),double=True),'blade','r')
if want('seg'):
    m=Model('Seg');link(.0215,.0135,-.030,.032,'seg')
    for s_ in(1,-1): m.add(tube([V(s_*.0185,-.028,0),V(s_*.0270,-.036,0),V(s_*.0255,-.050,0)],[.0045,.0034,.0006],6,flat=.6),'blade','r');m.add(tube([V(0,-.026,.0045*s_),V(0,.004,.0052*s_),V(0,.026,.0034*s_)],[.0032,.0028,.0010],5,flat=.6),'glow','r')
    m.add(turned((0,-.034,0),(0,1,0),[(0,.0050),(.004,.0088),(.010,.0088),(.014,.005)],10),'gold','r');out(m,'seg')
if want('fang'):
    m=Model('Fang');y=np.linspace(-.02,.170,34);t=(y+.02)/.19;w=(.0145+.010*np.sin(np.clip(t*2.2,0,3.14)))*np.sqrt(np.maximum(1-t**1.9,.0004));m.add(blade(y,-w,w,.0060*(1-.6*t),double=True),'blade','r')
    for s_ in(1,-1): m.add(tube(spline([V(.012*s_,.030,0),V(.034*s_,.022,0),V(.040*s_,-.012,0)],10),np.linspace(.0062,.0006,10),7,flat=.6),'blade','r');m.add(tube([V(0,-.01,.0054*s_),V(0,.06,.0060*s_),V(0,.13,.0028*s_)],[.0030,.0034,.0005],5,flat=.6),'glow','r')
    m.add(turned((0,-.026,0),(0,1,0),[(0,.006),(.005,.0105),(.014,.0105),(.019,.006)],10),'gold','r');out(m,'fang')
# ---- the dagger, and needles held between the fingers of the other hand
if want('sting'):
    m=Model('Sting');t=np.linspace(0,1,60);C=np.stack([.012*np.sin(t*9.5)*(1-.5*t),.070+.360*t,0*t],1);sweep(m,C,(.0125+.004*(1-t))*np.sqrt(np.maximum(1-t**3,.0006)),(.0125+.004*(1-t))*np.sqrt(np.maximum(1-t**3,.0006)),.0050*(1-.6*t))
    for s_ in(1,-1): m.add(tube(C[1:46]+Z*.0050*s_,.0020,5,flat=.6),'glow','r');m.add(tube(spline([V(.010*s_,.060,0),V(.040*s_,.055,0),V(.052*s_,.085,0),V(.044*s_,.105,0)],16),np.linspace(.0085,.0014,16),8),'gold','r')
    m.add(tube([V(0,-.10,0),V(0,-.03,0),V(0,.055,0)],[.0115,.0135,.0125],12,flat=.85),'leather','r');wrap(m,-.085,.040,.0136,'cloth_jade',8,.0024,.86);m.add(turned((0,-.122,0),(0,1,0),[(0,.003),(.007,.0135),(.018,.0145),(.026,.011)],14),'gold','r');m.add(dome(V(0,.058,.012),V(0,0,1),.009,.8,12,4),'jade','r');ring(m,V(0,-.140,0),.014,.0034,'gold');ribbon(m,[V(0,-.15,0),V(.03,-.20,.01),V(.01,-.27,0),V(.04,-.34,.01)],.010,'cloth_jade');out(m,'sting')
if want('needles'):
    m=Model('Needles')
    for i in range(3):
        a=(i-1)*.20;d=V(math.sin(a),math.cos(a),0);c=V((i-1)*.013,.0,0);m.add(tube([c-d*.055,c+d*.02,c+d*.12,c+d*.235],[.0030,.0036,.0028,.0003],7),'steel','r');m.add(tube([c+d*.10,c+d*.17,c+d*.228],[.0038,.0040,.0008],7),'venom','r');m.add(turned(c-d*.064,d,[(0,.001),(.006,.0060),(.014,.0050),(.018,.003)],8),'jade','r');m.add(tube(spline([c-d*.062,c-d*.09+V(.01,0,.004),c-d*.13+V(-.004,0,.0)],10),[.0020]*9+[.0004],4),'cloth_jade','r')
    out(m,'needles')
# ---- Lu Yan: an iron fan, spread. Black leaves, white brushwork, a blade at the end of every rib
if want('fan'):
    m=Model('Fan');N=13;SP=math.radians(66);R0,R1=.095,.375
    ang=lambda k:-SP+2*SP*k/(N-1)
    for k in range(N):
        a=ang(k);d=V(math.sin(a),math.cos(a),0);z=V(0,0,.0022*(k-(N-1)/2)*.5);g=k in(0,N-1);m.add(tube([d*.004+z,d*R0+z,d*R1+z],[.0052,.0058 if g else .0044,.0062 if g else .0034],6,flat=.55,up=Z),'iron','r')
        X=V(math.cos(a),-math.sin(a),0);t=np.linspace(0,1,9);w=.0125*np.sqrt(np.maximum(1-t**1.7,.002));P=(d*(R1-.030))[None]+d*(t*.085)[:,None]+z;m.add((lambda v:(v,[f[::-1] for f in [tuple(q) for q in gridfaces(4,9,True)]]))(np.concatenate([P+X*w[:,None],P+Z*(.0034*(1-t))[:,None],P-X*w[:,None],P-Z*(.0034*(1-t))[:,None]])),'blade','r')
    def leaf(u,v): a=-SP+2*SP*u;r=lerp(R0+.012,R1-.006,v)+.0035*np.cos(u*(N-1)*TAU);return np.stack([np.sin(a)*r,np.cos(a)*r,.0075*(2*np.abs((u*(N-1))%1-.5)-.5)+.0012],-1)
    m.add(shell(leaf,73,8,.0016,ref=V(0,.2,-1)),'cloth_dark','r');m.add(shell(lambda u,v:leaf(u,.93+.07*v),73,3,.0040,ref=V(0,.2,-1)),'cloth_red','r')
    for s_ in(1,-1): # a crow in five strokes, and a moon
        o=V(0,0,.0052*s_+.0012)
        for pts,w in(([(-.10,.20),(-.045,.262),(.0,.250),(.045,.275),(.115,.215)],.0100),([(0,.250),(.012,.205),(.004,.165)],.0085),([(.0,.262),(-.012,.290),(-.030,.300)],.0060),([(-.075,.232),(-.090,.190)],.0055),([(.082,.243),(.100,.190)],.0055)): P=spline([V(x,y,0) for x,y in pts],20)+o;m.add(tube(P,w*np.sin(np.linspace(.2,3.0,20))+.0004,6,flat=.14,up=Z),'paper','r')
        m.add(tube([V(.0+math.cos(a)*.026,.330+math.sin(a)*.026,0)*V(1,1,1)+o for a in np.linspace(.5,5.6,22)],.0032,5,flat=.4,up=Z),'cloth_red','r')
    m.add(turned((0,0,-.0150),(0,0,1),[(0,.007),(.003,.0135),(.027,.0135),(.030,.007)],16),'gold','r');ring(m,V(0,-.026,0),.018,.0040,'iron');c=V(0,-.044,0);m.add(rope(spline([c,c+V(.012,-.05,0),c+V(.0,-.10,.004)],20),.0028,3,6,5),'cord','r');tassel(m,c+V(0,-.10,.004),.13,.010,'cord',11);m.add(shell(lambda u,v:np.stack([.018+(u-.5)*.032+.008*v,-.070-.10*v+0*u,.004*np.sin(v*5)],-1),6,9,.0010,ref=V(0,-.1,-.2)),'paper','r');m.add(tube([V(.020,-.085,.003),V(.022,-.115,.005),V(.025,-.155,.002)],.0020,5),'ink','r');out(m,'fan')
# ---- the umbrella: a sword with a canopy. The canopy is its own piece, apex at 0, rim at y = -1, radius 1; the game folds and spreads it
if want('parasol'):
    m=Model('Parasol');yy=np.linspace(-.12,.80,60);m.add(tube(np.stack([0*yy,yy,0*yy],1),.0125,12),'lacquer','r');wrap(m,-.11,.06,.0134,'cord',9,.0026,1)
    m.add(tube(spline([V(0,-.12,0),V(0,-.17,0),V(.018,-.215,0),V(.050,-.215,0),V(.066,-.180,0),V(.060,-.155,0)],26),np.linspace(.0130,.0100,26),12),'bamboo','r');m.add(ball(V(.060,-.152,0),.0125,12,7),'gold','r')
    for y in(-.115,.075,.12): m.add(turned((0,y-.010,0),(0,1,0),[(0,.013),(.005,.0185),(.015,.0185),(.020,.013)],16),'gold','r')
    m.add(turned((0,.775,0),(0,1,0),[(0,.014),(.010,.030),(.026,.026),(.040,.016),(.052,.0175),(.060,.012)],16),'gold','r')
    y=np.linspace(.82,1.16,46);t=(y-.82)/.34;w=(.0135+.0045*np.sin(np.clip(t*3,0,3.14)))*np.sqrt(np.maximum(1-t**2.2,.0004));m.add(blade(y,-w,w,.0060*(1-.6*t),double=True),'blade','r')
    for s_ in(1,-1): m.add(tube([V(0,.83,.0056*s_),V(0,.96,.0056*s_),V(0,1.08,.0030*s_)],[.0028,.0026,.0005],5,flat=.6),'cloth_red','r')
    c=V(.066,-.185,0);m.add(rope(spline([c,c+V(.02,-.04,0),c+V(.012,-.09,.004)],18),.0028,3,5,5),'cord','r');tassel(m,c+V(.012,-.09,.004),.12,.010,'cord',10);m.add(shell(lambda u,v:np.stack([.092+(u-.5)*.034+.006*v,-.215-.105*v+0*u,.004*np.sin(v*5)],-1),6,9,.0010,ref=V(.09,-.25,-.2)),'paper','r');m.add(tube([V(.094,-.23,.003),V(.095,-.262,.005),V(.098,-.305,.002)],.0020,5),'ink','r');out(m,'parasol')
if want('canopy'):
    m=Model('Canopy');K_=14
    def can(u,v): a=u*TAU;q=np.abs((u*K_)%1-.5)*2;f=1-.075*(1-q**2)*v;r=v*f;return np.stack([np.sin(a)*r,-v*(1-.030*(1-q**2)*v)-.0*u,np.cos(a)*r],-1)
    m.add(shell(can,K_*6+1,14,.004,ref=V(0,-1.2,0)),'cloth_dark','r');m.add(shell(lambda u,v:can(u,.915+.085*v)*V(1.003,1,1.003)+V(0,.003,0),K_*6+1,3,.008,ref=V(0,-1.2,0)),'cloth_red','r')
    m.add(shell(lambda u,v:can(u,.32+.030*v)*V(1.004,1,1.004)+V(0,.005,0),K_*6+1,3,.006,ref=V(0,-1.2,0)),'paper','r')
    for k in range(K_):
        a=k/K_*TAU;d=V(math.sin(a),0,math.cos(a));P=lambda v:d*v+V(0,-v,0);m.add(tube([P(.02)-V(0,.012,0),P(.5)-V(0,.018,0),P(.985)-V(0,.010,0)],[.010,.0085,.0075],6),'bamboo','r');m.add(tube([P(.97),P(1.02),P(1.13)],[.014,.013,.001],6,flat=.6,up=d),'blade','r');m.add(tube([P(.52)-V(0,.016,0),V(0,-.80,0)+d*.03],.0055,5),'bamboo','r')
        if k%2==0: # brushwork feathers
            b=a+TAU/K_/2
            for q0,q1,w in((.42,.88,.030),(.46,.74,.020)): X=V(math.cos(b),0,-math.sin(b));D=V(math.sin(b),0,math.cos(b));t=np.linspace(0,1,12);v=lerp(q0,q1,t);g=(.05 if w<.03 else -.02)*np.sin(t*2);m.add(tube(D*(v*.945)[:,None]+V(0,-1,0)*(v*.975)[:,None]+V(0,.012,0)+D*.006+X*g[:,None],w*np.sin(.2+t*2.8),6,flat=.12,up=nrm(D+V(0,1,0))),'paper','r')
    m.add(turned((0,-.03,0),(0,1,0),[(0,.05),(.02,.06),(.05,.01)],12),'cloth_red','r');out(m,'canopy')
