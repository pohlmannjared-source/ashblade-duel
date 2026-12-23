import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from look import *
from kit import finish
# Hei Yan, the Ember Fist: scarred monk, burning cracks in the skin, bronze gauntlets
SC=1.03;LK=Look('ember');m,j,h,hc=LK.m,LK.j,LK.h,LK.hc;hs=LK.head;ua,el,wr=(j[k] for k in('ua','el','wr'));rng=np.random.default_rng(7)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uptw.L','uparm.L','clav.R','uptw.R','uparm.R','spine','neck','hips']
ua,el,wr=(j[k] for k in('ua','el','wr'));HA=lambda x,y,z:wr+AR@V(x,y,z)
k_=(LK.h.v[:,1]>1.0)&((LK.arm_t(LK.h.v)<.62));m_=[f for f in h.faces() if all(k_[c[0]] for c in f)];skin_=h.part(m,m_,'skin');
def muscle(p):
    """how far each point of the skin rises or sinks: chest, belly, ribs, back, shoulders, arms"""
    x=np.abs(p[:,0]);y=p[:,1];z=p[:,2];cz=j['chest'][2];sy=ua[1];sx=ua[0];q=np.stack([x,y,z],1);a=np.arctan2(x,z-cz);fr=ss(1.25,.75,a);bk=ss(1.9,2.4,a);T=ss(.10,.02,LK.arm_t(p));g=lambda d,w:np.exp(-(d/w)**2)
    e=np.zeros(len(p));low=sy-.155;under=low+.55*np.maximum(x-.06,0)**1.15+.018*g(x,.02)                       # lower edge of the chest
    pec=ss(under-.004,under+.030,y)*ss(sy+.03,sy-.05,y)*ss(.006,.035,x)*ss(sx+.03,sx-.03,x);e+=fr*(.0125*pec-.0065*g(y-under+.006,.012)*ss(.012,.03,x)*ss(sx+.01,sx-.03,x))-fr*.0060*g(x,.009)*ss(low-.01,low+.02,y)*ss(sy+.02,sy-.02,y)
    B=ss(low-.005,low-.03,y)*ss(.99,1.04,y);e-=fr*B*.0055*g(x,.0085);hw=.066+.06*np.clip(y-1.15,0,.2);e-=fr*B*.0060*g(x-hw,.011)
    for k_,yy in enumerate((low-.055,low-.108,low-.160)): e-=fr*B*.0052*g(y-yy-.10*x,.0075)*ss(hw+.006,hw-.012,x);
    e+=fr*B*.0040*ss(hw,hw-.02,x)*ss(.008,.02,x)
    for i in range(5): yy=low-.012-.030*i+.45*(x-hw);e-=.0042*g(y-yy,.0075)*ss(hw+.006,hw+.026,x)*ss(1.95,1.5,a)*ss(1.08,1.14,y)   # ribs and side muscles
    e-=bk*.0085*g(x,.012)*ss(1.0,1.08,y)*ss(sy+.03,sy-.02,y);e+=bk*.0075*g(x-.040,.022)*ss(1.0,1.06,y)*ss(sy-.10,sy-.17,y)
    e+=bk*(.0085*g(np.hypot(x-.105,(y-sy+.075)*.8),.050)-.0055*g(np.hypot(x-.105,(y-sy+.075)*.8)-.062,.011))-bk*.0050*g(y-(sy-.175-.5*(x-.05)),.012)*ss(.04,.07,x)*ss(sx,sx-.05,x)
    e*=T
    t=LK.arm_t(p);d=q-ua;L_=np.linalg.norm(wr-ua);r=d-np.outer(d@D45,D45);an=np.arctan2(r[:,2],r@BK);A=ss(-.10,.02,t);up_=np.linalg.norm(el-ua)/L_
    e+=A*(.0070*g(t-.10,.10)*ss(2.2,1.2,np.abs(an))-.0055*g(t-.235-.05*np.cos(an*2),.018)*ss(2.6,1.8,np.abs(an)))                  # shoulder cap and the line under it
    e+=A*(.0085*g(t-.62*up_,.085)*g(an-1.35,.75)+.0080*g(t-.55*up_,.10)*g(an+1.5,.80)-.0045*g(an-.25,.16)*ss(.24,.28,t)*ss(up_,up_-.06,t)-.0040*g(np.abs(an)-2.75,.2)*ss(.2,.28,t)*ss(up_,up_-.06,t))
    return e
for _ in range(2): subdivide(skin_)
hd=skin_['v'][:,1]>j['neck'][1]-.01;sv=skin_['v'];sm_=soften(sv,skin_['F'],3,.5);sv=np.where(hd[:,None],soften(sv,skin_['F'],1,.3),sm_);n_=normals(sv,skin_['F']);skin_['v']=sv+n_*(muscle(sv)*~hd)[:,None]
body=field(skin_['v'],skin_['F'],h=.007);LK.face(brow='eyebrow010')
t0=lambda p:LK.trunk(p)-.004
# iron muzzle
def muz(p):
    q=p-hc;x=np.abs(q[:,0]);y=q[:,1];d=np.abs(smin(hs(p),ell(np.stack([x,y,q[:,2]],1),(0,-.064,.082),(.036,.042,.040)),.02)-.0085)-.0032
    top=-.022+.016*np.exp(-(x/.014)**2)+.22*np.maximum(x-.034,0);d=smax(d,y-top,.003);d=smax(d,-(q[:,2]-.004),.003);d=smax(d,-(y+.108),.003)
    for i in range(5): d=smax(d,-np.maximum(np.abs(q[:,0]-(i-2)*.0135)-.0032,np.abs(y+.063)-.0175),.002)     # breathing slots
    return d-.0030*np.exp(-((y-top+.006)/.0032)**2)-.0022*np.exp(-((y+.092)/.003)**2)
m.sdf(muz,hc+V(-.10,-.125,-.02),hc+V(.10,.03,.14),.0027,'bronze','head',tris=13000)
for x in(1,-1):
    for y,z in((-.030,.030),(-.075,.040)): m.add(dome(onto(muz,[hc+V(.10*x,y,z)],0)[0],V(x,0,.4),.0062,.8,10,4),'gold','head')
P,D=surf_loop(hs,hc+V(0,-.014,-.01),(0,1,.18),(0,0,1),70,off=.003);k=[i for i in range(70) if P[i][2]<hc[2]+.012];m.add(band(P[k],D[k],.022,.0038,5),'leather','head')
m.add(tube([hc+V(0,-.063,.098),hc+V(0,-.063,.106)],[.030,.024],14),'glow','head')
for a in range(6): m.add(dome(onto(hs,[hc+V(.018*(1 if a%2 else -1),.16,.045-.028*(a//2))],0)[0],V(0,1,.1),.0052,.35,10,3),'char','head')   # ordination scars
P=onto(hs,spline([hc+V(-.050,.075,.09),hc+V(-.040,.035,.11),hc+V(-.034,-.004,.11),hc+V(-.044,-.030,.10)],20),.0006);m.add(tube(P,.0028*np.sin(np.linspace(.3,2.9,20)),6,flat=.6),'scar','head')
for x in(1,-1): q_=h.v[LK.h.v[:,0]*x==(LK.h.v[:,0]*x)][:1];ear=max((p_ for p_ in h.v[:13380] if p_[0]*x>.05 and abs(p_[1]-hc[1]+.030)<.012),key=lambda p_:p_[0]*x);m.add(tube([ear+V(math.cos(a)*.004-.004*x,-.010+math.sin(a)*.013,math.cos(a)*.013) for a in np.linspace(0,6.283,20)],.0026,7,cap=False),'gold','head')
# ---- burning cracks
for i,(c,d,n) in enumerate([((.055,1.40,.2),(1,.3,0),11),((.03,1.38,.2),(-.6,-1,0),10),((.06,1.36,.2),(.4,-1,0),9),((-.13,1.40,.2),(-1,.5,0),8),((.12,1.45,-.2),(-.4,-1,0),11),((-.07,1.30,-.2),(.2,-1,0),9)]): crack(m,body,onto(body,[c],0)[0],d,SHO,seed=i+3,n=n,r=.0026,step=.016)
for i,(c,d) in enumerate([((.045,.11,.05),(-.3,-.2,1)),((.03,.14,-.02),(.6,-.4,-.7)),((-.05,.09,-.09),(-.3,-1,.2))]): crack(m,hs,onto(hs,[hc+V(*c)],0)[0],d,'head',seed=i+20,n=7,r=.0017,step=.011)
for x in(1,-1): crack(m,body,lerp(ua,el,.25)*V(x,1,1)+V(.02*x,.05,.05),D45*V(x,1,1),['uptw.L','uparm.L'] if x>0 else ['uptw.R','uparm.R'],seed=31+x,n=12,r=.0024,step=.017)
for i,(a,b) in enumerate([((-.16,1.33,.13),(-.03,1.25,.17)),((.10,1.20,.15),(.17,1.12,.10)),((-.10,1.44,-.15),(.05,1.24,-.15)),((.02,1.16,.16),(.09,1.09,.15))]): P=onto(body,spline([a,lerp(V(*a),V(*b),.5)+V(0,.015,.02),b],24),.0006);m.add(tube(P,.0042*np.sin(np.linspace(.25,2.95,24)),6,flat=.28,up=nrm(grad(body,P[:1]))[0]),'scar',SHO)
# ---- torn saffron sash from the left shoulder
ax=nrm(V(-.80,1,.0))
def tors(p): x=np.abs(p[:,0]);return smax(np.minimum(LK.trunk(p),body(p)),x-(ua[0]+.020),.02)
K=15;LP=np.zeros((K,121,3));LD=np.zeros((K,121,3))
for k in range(K): P,D=surf_loop(tors,V(0,1.215+.0105*k,-.004),ax,(0,0,-1),121,off=.012);LP[k]=even(P,5);LD[k]=D
def sash(u,v):   # one broad cloth, gathered into folds
    a=(np.asarray(u)%1.0)*120;b=np.clip(v,0,1)*(K-1);i=np.minimum(a.astype(int),119);k=np.minimum(b.astype(int),K-2);fa=(a-i)[...,None];fb=(b-k)[...,None]
    g=lambda A:(A[k,i]*(1-fa)+A[k,i+1]*fa)*(1-fb)+(A[k+1,i]*(1-fa)+A[k+1,i+1]*fa)*fb
    f=.0075*np.sin(np.clip(v,0,1)*np.pi*4.0+1.1*np.sin(np.asarray(u)*6.283*2+1))+.003*np.sin(np.asarray(u)*6.283*9+v*5);return g(LP)+nrm(g(LD))*(f+.006)[...,None]
m.add(shell(sash,150,34,.0042,ref=(0,1.3,0)),'cloth_saffron',SHO)
for v0,v1 in((-.0,.055),(.945,1.)): m.add(shell(lambda u,v:sash(u,v0+(v1-v0)*v),150,4,.0064,ref=(0,1.3,0)),'trim',SHO,mask=1.)
kn=V(-.185,1.055,.075)
m.add(rope([kn+V(math.cos(a)*.030,math.sin(a*2)*.012,.012*math.cos(a)) for a in np.linspace(0,6.283,30)],.013,3,3,8),'cloth_saffron','spine')
for k,(dx,l,w) in enumerate(((-.03,.52,.075),(-.055,.40,.060))):
    pts=[kn+V(dx*f*1.6-.012*k,-l*f,.018+.03*f) for f in(0,.25,.5,.75,1)];bs=m.chain(f'tail{k}','hips',pts,kind='scarf',stiff=.02);SP=spline(pts,48)
    S=lambda u,v,SP=SP,w=w:np.stack([np.interp(np.clip(v,0,1)*47,np.arange(48),SP[:,c]) for c in range(3)],-1)+np.stack([(u-.5)*w*(.45+.6*v),(-.05*np.sin(u*17)-.03*np.sin(u*41))*(v>.96),.010*np.sin(u*9+v*5)],-1);m.add(shell(S,13,28,.0030,ref=kn-V(0,.2,.3)),'cloth_saffron',bs,k=.03)
b0=onto(tors,[V(.125,ua[1]+.045,-.10)],.014)[0];b1=onto(tors,[V(.135,ua[1]-.05,-.20)],.018)[0];pts=[b0,b1,V(.150,1.28,b1[2]-.030),V(.155,1.12,b1[2]-.035),V(.155,.95,b1[2]-.035)];bs=m.chain('back','chest',pts,kind='scarf',stiff=.02);SP=spline(pts,48)
S=lambda u,v:np.stack([np.interp(np.clip(v,0,1)*47,np.arange(48),SP[:,c]) for c in range(3)],-1)+np.stack([(u-.5)*(.08+.09*v),(-.05*np.sin(u*14)-.04*np.sin(u*37))*(v>.96),.012*np.sin(u*10+v*5)],-1);m.add(shell(S,17,30,.0032,ref=(.1,1.2,0)),'cloth_saffron',bs,k=.03)
# ---- waist: cloth, wide belt, broken chain
for i,(y,o) in enumerate(((1.075,.012),(1.035,.018),(1.000,.013))): P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),90,off=o,tilt=lambda a,i=i:.007*np.sin(a*2+i*2));m.add(band(P,D,.052,.0065,9,closed=True),'cloth_dark',['hips','spine'])
P,D=surf_loop(t0,(0,1.040,0),(0,1,0),(0,0,-1),90,off=.026);m.add(band(P,D,.050,.0065,7,closed=True),'leather','hips');bz=P[45][2]
for a in range(0,90,5):
    for dy in(.015,-.015): m.add(dome(P[a]+D[a]*.005+V(0,dy,0),D[a],.0048,.7,8,3),'gold','hips')
c=V(0,1.040,bz+.008);m.add(turned(c,(0,0,1),[(0,.056),(.010,.056),(.012,.050),(.008,.044),(.010,.036),(.016,.030),(.020,.018),(.022,.004)],28),'bronze','hips')
for i in range(12): a=i/12*6.283;m.add(dome(c+V(math.cos(a)*.047,math.sin(a)*.047,.009),V(0,0,1),.0048,.8,8,3),'gold','hips')
m.add(dome(c+V(0,0,.018),V(0,0,1),.014,.7,14,4),'glow','hips')
P,D=surf_loop(t0,(0,1.02,0),(-.16,1,0),(0,0,-1),100,off=.064);m.add(links(P[8:86],.058,.040,.0078,up=D[8:86]),'iron',['hips','spine'])
for k,(i,l) in enumerate(((86,.34),(8,.22))):
    pts=[P[i]+V(0,-l*f,0)+D[i]*(.02*f) for f in(0,.33,.66,1)];bs=m.chain(f'iron{k}','hips',pts,kind='scarf',stiff=.03);m.add(links(spline(pts,40),.058,.040,.0078),'iron',bs,k=.02)
    e=pts[-1]
    if k==0: m.add(tube([e+V(math.cos(a)*.040,-.030+math.sin(a)*.040,0) for a in np.linspace(.5,5.6,30)],.0125,10),'iron',bs[-1])
# ---- ragged half-robe
K=LK.hang(1.05,.64,.20,stiff=.10)
for sg in(1,-1):
    K.panel(*sorted((28*sg,177*sg)),'cloth_dark','cloth_mid',off=.012,full=.10,folds=.012,nu=70,nv=40,v1=.84,rag=.06,seed=sg+2,trim='cloth_saffron',edge=(1,0,0),trim_w=.014);K.panel(*sorted((44*sg,150*sg)),'cloth_saffron','cloth_mid',off=.034,full=.10,folds=.010,nu=50,nv=24,v1=.46,rag=.07,taper=6,seed=sg+5,edge=(1,1,0))
K.panel(-19,19,'cloth_saffron','cloth_mid',off=.030,full=.08,folds=.006,nu=26,nv=34,v1=.92,rag=.04,seed=9,edge=(1,1,0))
# ---- legs, then arms, mirrored
LK.legs('cloth_mid','cloth_dark','cloth_light',stud='bronze',ease=.016,puff=.034);legpart=m.parts[LK.legstart-1];del m.parts[LK.legstart-1];st=LK.legstart-1
fr=lambda t,g:lerp(.064,.050,np.clip(t,0,1))
def core(p): h,a,L=limb_uv(p,el,wr);d=rc(p,el-D45*.004,wr-D45*.004,.056,.042);return smax(d-.002*np.sin(h*240),np.maximum(-h-.012,h-L*.99),.004)
m.sdf(core,np.minimum(el,wr)-.09,np.maximum(el,wr)+.09,.0050,'char','fotw.L',tris=4000)
for i in range(4):  # overlapping bronze plates, ember light between them
    t=.02+.232*i
    for a0,a1 in((-86,86),(98,262)): limb_shell(m,el,wr,t,t+.250,a0,a1,lambda t_,g,t=t:fr(t_,g)+.004+.030*(t_-t)+.005*np.cos(g*2)+.0035*np.exp(-(g/.09)**2),'bronze','fotw.L',18,6,.0052,.0034,face=BK)
    P=[el+(wr-el)*(t+.012)+(fr(np.array(t),0)-.001)*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,34)];m.add(tube(P,.0052,7,cap=False),'glow','fotw.L')
    for a in(-60,-20,20,60): q=el+(wr-el)*(t+.215)+(fr(np.array(t),0)+.0165)*(AR@V(0,math.cos(math.radians(a)),math.sin(math.radians(a))));m.add(dome(q-(q-(el+(wr-el)*(t+.215)))*.02,q-(el+(wr-el)*(t+.215)),.0055,.8,8,3),'gold','fotw.L')
# elbow guard: a horned beast mask
eb=el+BK*.055-V(0,0,.004)
def beast(p):
    q=(p-eb)@AR;z=np.abs(q[:,2]);q=np.stack([q[:,0],q[:,1],z],1);d=un(.02,ell(q,(0,0,0),(.072,.036,.062)),ell(q,(.036,.012,0),(.030,.026,.030)));d=smin(d,rc(q,(-.012,.026,.012),(-.030,.036,.052),.012,.008),.012);d=smax(d,-ell(q,(.004,.036,.026),(.012,.014,.012)),.006)
    return smax(d-.0028*np.clip(np.sin(q[:,0]*190+z*90),0,1),-(q[:,1]+.012),.004)
m.sdf(beast,eb-.10,eb+.10,.0044,'bronze','foarm.L',tris=6000)
for z in(1,-1):
    m.add(dome(eb+AR@V(.004,.026,.026*z),BK,.0085,.8,10,4),'glow','foarm.L');m.add(tube(spline([eb+AR@V(-.022,.030,.040*z),eb+AR@V(-.050,.056,.062*z),eb+AR@V(-.094,.066,.066*z),eb+AR@V(-.128,.052,.056*z)],14),.0145*(1-np.linspace(0,1,14))**.7+.0004,10),'bronze','foarm.L')
P=[el+(wr-el)*.955+.056*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,40)];m.add(tube(P,.0110,9,cap=False),'gold','fotw.L')
P=[lerp(ua,el,.80)+.0625*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,36)];m.add(band(P,nrm(np.array(P)-lerp(ua,el,.80)),.040,.006,7,closed=True),'leather','uparm.L');m.add(rope(P,.0075,3,14,7),'bronze','uparm.L')
LK.hands('char',off=.0025);LK.fingerplates('bronze',.0128);LK.backplate('bronze',.010,.088,.070,.086,.009,.0055)
c=wr+D45*.048+BK*.030;m.add(dome(c,BK,.0165,.6,16,5),'glow','hand.L');m.add(tube([c+(D45*math.cos(a)+Z*math.sin(a))*.0175 for a in np.linspace(0,6.283,26)],.0034,7,cap=False),'gold','hand.L')
LK.knuckles('gold',.0118,1,1.0);c=wr+D45*.050-BK*.024;m.add(dome(c,-BK,.024,.30,20,4),'glow','hand.L')
m.mirror(st);m.parts.append(legpart)
finish(m,SC,'ember')
