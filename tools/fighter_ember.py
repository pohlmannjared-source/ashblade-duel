import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
# Hei Yan, the Ember Fist: scarred monk, burning cracks in the skin, bronze gauntlets
SC=1.03;W=1.17;m=Model('Ember');j=rig(m,1.0,W)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
ua,el,wr=(j[k] for k in('ua','el','wr'));HA=lambda x,y,z:wr+AR@V(x,y,z)
sk=Skirt(m,1.05,.62,.180,.115,.140,.125,stiff=.10)
# ---- bare, muscular torso and upper arms
t0=torso(j,1.0,W,.004,1.12)
def body(p):
    x=np.abs(p[:,0]);y=p[:,1];z=p[:,2];q=np.stack([x,y,z],1);fr=ss(-.01,.04,z);bk=ss(.0,-.05,z)
    d=smin(t0(p),rc(q,(.030,1.565,-.040),ua+V(-.03,.018,-.008),.044,.050),.06)                      # traps
    d=smin(d,ell(q,(.092,1.372,.080),(.088,.066,.044),rot((0,0,1),-12)),.022)                        # chest
    d=smin(d,ell(q,ua+D45*.035+V(.004,.004,0),(.074,.088,.076),rot((0,0,1),44)),.03)                  # shoulders
    arm=un(.02,rc(q,ua,el,.056,.046),ell(q,lerp(ua,el,.52)+V(0,.004,.020),(.044,.095,.042),rot((0,0,1),46)),ell(q,lerp(ua,el,.46)+V(0,-.004,-.022),(.044,.105,.042),rot((0,0,1),46)),rc(q,el,lerp(el,wr,.5),.049,.050));d=smin(d,arm,.03)
    g=np.exp(-(x/.0075)**2)*ss(1.05,1.10,y)*ss(1.45,1.38,y)*.0065+np.exp(-((x-.066-.10*np.maximum(y-1.2,0))/.0085)**2)*ss(1.05,1.10,y)*ss(1.31,1.27,y)*.0055
    for yy in(1.125,1.183,1.243): g=g+np.exp(-((y-yy-.05*x)/.0060)**2)*ss(.078,.055,x)*.0048
    g=g+np.exp(-((y-1.312-.55*(x-.085)**2*6+.0)/.0085)**2)*ss(.165,.13,x)*.0050                      # under the chest
    for i in range(4): g=g+np.exp(-((y-1.285+.032*i+.55*(x-.13))/.0065)**2)*ss(.10,.125,x)*ss(.20,.17,x)*.0034   # ribs
    b=np.exp(-(x/.011)**2)*ss(1.05,1.12,y)*ss(1.52,1.44,y)*.010+np.exp(-((np.hypot(x-.085,y-1.375)-.072)/.012)**2)*.0045
    return d+g*fr+b*bk+.0010*wob(p,60,2)
m.sdf(cut(body,(V(0,1.0,0),V(0,-1,0)),(V(0,1.592,0),V(0,1,0)),(lerp(el,wr,.42),D45*V(1,1,1)),(lerp(el,wr,.42)*V(-1,1,1),D45*V(-1,1,1))),(-.62,.98,-.21),(.62,1.64,.23),.0066,'skin',SHO+['foarm.L','foarm.R'],tris=46000,k=.026)
for x in(1,-1): m.add(dome(onto(body,[[.098*x,1.347,.2]],0)[0],V(.25*x,-.1,1),.0085,.22,12,3),'scar','chest')
# ---- head: shaved, heavy brow, iron muzzle
h0,hc=head_sdf(j)
def hs(p):
    q=(p-hc)*V(.97,1.0,.98);x=np.abs(q[:,0]);qq=np.stack([x,q[:,1],q[:,2]],1);d=h0(q+hc)
    d=smin(d,rc(qq,(.008,.0285,.092),(.046,.0315,.074),.0095,.0085),.010);d=smin(d,rc(qq,(.056,-.046,.006),(.020,-.092,.060),.018),.018)
    d=smin(d,rc(p-hc,(0,-.18,-.035),(0,-.05,-.022),.066,.062),.03)
    return d+.0022*np.exp(-((q[:,1]-.050-.004*np.sin(q[:,0]*60))/.0035)**2)*ss(.045,.02,x)*ss(.04,.06,q[:,2])+.0020*np.exp(-((x-.010-.10*np.abs(q[:,1]-.028))/.0028)**2)*np.exp(-((q[:,1]-.032)/.014)**2)*ss(.05,.07,q[:,2])
m.sdf(cut(hs,(V(0,1.572,0),V(0,-1,0))),(-.115,1.55,-.14),(.115,1.86,.14),.0032,'skin',SK,tris=17000)
eyes(m,hc,True)
for x in(1,-1):
    br=[]
    for i in range(26):
        t=i/25;p=onto(hs,[hc+V((.008+.046*t)*x,.031+.010*math.sin(t*2.4)-.004*t,.11)],.0015)[0];br.append(tube([p,p+V(.006*x,.005,.003),p+V(.013*x,.0075,-.001)],[.0020,.0023,.0002],4))
    m.add(merge(br),'hair','head')
def muz(p):
    q=p-hc;x=np.abs(q[:,0]);y=q[:,1];d=np.abs(smin(hs(p),ell(np.stack([x,y,q[:,2]],1),(0,-.060,.070),(.040,.044,.040)),.02)-.0085)-.0032
    top=-.022+.016*np.exp(-(x/.014)**2)+.22*np.maximum(x-.034,0);d=smax(d,y-top,.003);d=smax(d,-(q[:,2]-.004),.003);d=smax(d,-(y+.108),.003)
    for i in range(5): d=smax(d,-np.maximum(np.abs(q[:,0]-(i-2)*.0135)-.0032,np.abs(y+.063)-.0175),.002)     # breathing slots
    return d-.0030*np.exp(-((y-top+.006)/.0032)**2)-.0022*np.exp(-((y+.092)/.003)**2)
m.sdf(muz,hc+V(-.10,-.125,-.02),hc+V(.10,.03,.14),.0027,'bronze','head',tris=13000)
for x in(1,-1):
    for y,z in((-.030,.030),(-.075,.040)): m.add(dome(onto(muz,[hc+V(.10*x,y,z)],0)[0],V(x,0,.4),.0062,.8,10,4),'gold','head')
P,D=surf_loop(hs,hc+V(0,-.014,-.01),(0,1,.18),(0,0,1),70,off=.003);k=[i for i in range(70) if P[i][2]<hc[2]+.012];m.add(band(P[k],D[k],.022,.0038,5),'leather','head')
m.add(tube([hc+V(0,-.063,.092),hc+V(0,-.063,.098)],[.030,.024],14),'glow','head')
for a in range(6): m.add(dome(onto(hs,[hc+V(.018*(1 if a%2 else -1),.16,.045-.028*(a//2))],0)[0],V(0,1,.1),.0052,.35,10,3),'char','head')   # ordination scars
P=onto(hs,spline([hc+V(-.050,.075,.09),hc+V(-.040,.035,.11),hc+V(-.034,-.004,.11),hc+V(-.044,-.030,.10)],20),.0006);m.add(tube(P,.0028*np.sin(np.linspace(.3,2.9,20)),6,flat=.6),'scar','head')
for x in(1,-1): m.add(tube([hc+V(.080*x+math.cos(a)*.004,-.040+math.sin(a)*.013,-.012+math.cos(a)*.013) for a in np.linspace(0,6.283,20)],.0026,7,cap=False),'gold','head')
# ---- burning cracks
for i,(c,d,n) in enumerate([((.055,1.40,.2),(1,.3,0),11),((.03,1.38,.2),(-.6,-1,0),10),((.06,1.36,.2),(.4,-1,0),9),((-.13,1.40,.2),(-1,.5,0),8),((.12,1.45,-.2),(-.4,-1,0),11),((-.07,1.30,-.2),(.2,-1,0),9)]): crack(m,body,onto(body,[c],0)[0],d,SHO,seed=i+3,n=n,r=.0026,step=.016)
for i,(c,d) in enumerate([((.045,.11,.05),(-.3,-.2,1)),((.03,.14,-.02),(.6,-.4,-.7)),((-.05,.09,-.09),(-.3,-1,.2))]): crack(m,hs,onto(hs,[hc+V(*c)],0)[0],d,'head',seed=i+20,n=7,r=.0017,step=.011)
for x in(1,-1): crack(m,body,lerp(ua,el,.25)*V(x,1,1)+V(.02*x,.05,.05),D45*V(x,1,1),['uparm.L' if x>0 else 'uparm.R'],seed=31+x,n=12,r=.0024,step=.017)
for i,(a,b) in enumerate([((-.16,1.33,.13),(-.03,1.25,.17)),((.10,1.20,.15),(.17,1.12,.10)),((-.10,1.44,-.15),(.05,1.24,-.15)),((.02,1.16,.16),(.09,1.09,.15))]): P=onto(body,spline([a,lerp(V(*a),V(*b),.5)+V(0,.015,.02),b],24),.0006);m.add(tube(P,.0042*np.sin(np.linspace(.25,2.95,24)),6,flat=.28,up=nrm(grad(body,P[:1]))[0]),'scar',SHO)
# ---- torn saffron sash from the left shoulder
ax=nrm(V(-.92,1,.0));shirt=lambda p:smin(body(p),t0(p),.02)
def tors(p): x=np.abs(p[:,0]);return smax(body(p),x-.236,.02)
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
pts=[V(.13,1.50,-.135),V(.15,1.40,-.19),V(.16,1.26,-.22),V(.165,1.10,-.23),V(.165,.95,-.23)];bs=m.chain('back','chest',pts,kind='scarf',stiff=.02);SP=spline(pts,48)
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
for sg in(1,-1):
    sk.cloth(sk.panel(30,176,sg,.020,.80,rag=.045),60,26,'cloth_dark','cloth_mid','cloth_saffron',edge=(1,0,0))
    sk.cloth(sk.panel(44,150,sg,.036,.44,rag=.05,taper=10),40,16,'cloth_saffron','cloth_mid','trim',edge=(1,1,0))
F=lambda u,v:sk.at(np.radians((u-.5)*2*(20-4*v)),.02+v*(.92+.05*np.sin(u*17)*(v>.9)),.026+.006*np.sin(u*11)*v);sk.cloth(F,20,24,'cloth_saffron','cloth_mid','trim',edge=(1,1,0))
# ---- legs, then arms, mirrored
st=len(m.parts);legs(m,j,'cloth_mid','cloth_dark','cloth_light',bag=.022,sole_='leather',stud='bronze')
fr=lambda t,g:lerp(.068,.056,np.clip(t,0,1))
def core(p): h,a,L=limb_uv(p,el,wr);d=rc(p,el-D45*.004,wr-D45*.004,.060,.046);return smax(d-.002*np.sin(h*240),np.maximum(-h-.012,h-L*.99),.004)
m.sdf(core,np.minimum(el,wr)-.09,np.maximum(el,wr)+.09,.0050,'char','foarm.L',tris=4000)
for i in range(4):  # overlapping bronze plates, ember light between them
    t=.02+.232*i
    for a0,a1 in((-86,86),(98,262)): limb_shell(m,el,wr,t,t+.250,a0,a1,lambda t_,g,t=t:fr(t_,g)+.004+.030*(t_-t)+.005*np.cos(g*2)+.0035*np.exp(-(g/.09)**2),'bronze','foarm.L',18,6,.0052,.0034,face=BK)
    P=[el+(wr-el)*(t+.012)+(fr(np.array(t),0)-.001)*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,34)];m.add(tube(P,.0052,7,cap=False),'glow','foarm.L')
    for a in(-60,-20,20,60): q=el+(wr-el)*(t+.215)+(fr(np.array(t),0)+.0165)*(AR@V(0,math.cos(math.radians(a)),math.sin(math.radians(a))));m.add(dome(q-(q-(el+(wr-el)*(t+.215)))*.02,q-(el+(wr-el)*(t+.215)),.0055,.8,8,3),'gold','foarm.L')
# elbow guard: a horned beast mask
eb=el+BK*.055-V(0,0,.004)
def beast(p):
    q=(p-eb)@AR;z=np.abs(q[:,2]);q=np.stack([q[:,0],q[:,1],z],1);d=un(.02,ell(q,(0,0,0),(.072,.036,.062)),ell(q,(.036,.012,0),(.030,.026,.030)));d=smin(d,rc(q,(-.012,.026,.012),(-.030,.036,.052),.012,.008),.012);d=smax(d,-ell(q,(.004,.036,.026),(.012,.014,.012)),.006)
    return smax(d-.0028*np.clip(np.sin(q[:,0]*190+z*90),0,1),-(q[:,1]+.012),.004)
m.sdf(beast,eb-.10,eb+.10,.0044,'bronze','foarm.L',tris=6000)
for z in(1,-1):
    m.add(dome(eb+AR@V(.004,.026,.026*z),BK,.0085,.8,10,4),'glow','foarm.L');m.add(tube(spline([eb+AR@V(-.022,.030,.040*z),eb+AR@V(-.050,.056,.062*z),eb+AR@V(-.094,.066,.066*z),eb+AR@V(-.128,.052,.056*z)],14),.0145*(1-np.linspace(0,1,14))**.7+.0004,10),'bronze','foarm.L')
P=[el+(wr-el)*.955+.061*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,40)];m.add(tube(P,.0110,9,cap=False),'gold','foarm.L')
P=[lerp(ua,el,.80)+.0625*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,36)];m.add(band(P,nrm(np.array(P)-lerp(ua,el,.80)),.040,.006,7,closed=True),'leather','uparm.L');m.add(rope(P,.0075,3,14,7),'bronze','uparm.L')
m.mirror(st)
# hands differ: the right is a fist, the left an open palm
HS=1.20
def plates(sgn,op):
    b='hand.L' if sgn>0 else 'hand.R';M=V(sgn,1,1);H=lambda x,y,z:HA(x*HS,y*HS,z*HS)*M;g=[]
    S=lambda u,v:((np.stack([.004+.078*v,.0225+.007*np.cos((u-.5)*3),(u-.5)*(.076+.010*v)],-1)*HS)@AR.T+wr)*M;m.add(shell(S,11,9,.0058,.0032,ref=H(.04,-.05,0)),'bronze',b)
    m.add(dome(H(.042,.031,0),(BK)*M,.0165,.6,16,5),'glow',b);m.add(tube([H(.042+math.cos(a)*.0175,.030,math.sin(a)*.0175) for a in np.linspace(0,6.283,26)],.0034,7,cap=False),'gold',b)
    for z in(.033,.011,-.011,-.032):
        k=1-abs(z-.005)*2
        if op: seq=[((.090*k,.012,z),(.122*k,.006,z*1.12)),((.126*k,.005,z*1.13),(.150*k,-.003,z*1.2)),((.153*k,-.004,z*1.2),(.180*k,-.018,z*1.25))]
        else: seq=[((.088*k,.012,z),(.121*k,-.012,z)),((.128*k,-.018,z),(.112*k,-.052,z))]
        for n_,(a,c_) in enumerate(seq): m.add(tube([H(*a),H(*lerp(V(*a),V(*c_),.5)),H(*c_)],np.array([.0128,.0138,.0118])*(1-.12*n_)*HS*.92,9),'bronze',b)
        q=H(.093*k,.016,z) if op else H(.116*k,-.002,z);m.add(dome(q,(BK*.8+D45*(.3 if op else 1))*M,.0105*HS,1.0,10,4),'gold',b);
        if not op: m.add(dome(H(.129*k,-.022,z),D45*M,.0072*HS,.7,10,3),'glow',b)
    if op:
        c_=H(.046,-.020,0);n_=-BK*M;m.add(dome(c_,n_,.027,.35,20,4),'glow',b);m.add(tube([H(.046+math.cos(a)*.026,-.021,math.sin(a)*.026) for a in np.linspace(0,6.283,30)],.0042,7,cap=False),'gold',b)
def ohand(p):
    q=((p-wr)@AR)/HS;d=box(q,(.046,0,0),(.045,.016,.042),.014)
    for z in(.033,.011,-.011,-.032):
        sc=.0112 if z>-.03 else .0098;k=1-abs(z-.005)*2;P=[V(.086*k,.004,z),V(.122*k,.000,z*1.12),V(.150*k,-.007,z*1.2),V(.176*k,-.020,z*1.25)]
        for a,b in zip(P,P[1:]): d=smin(d,rc(q,a,b,sc,sc*.93),.005)
    d=smin(d,np.minimum(rc(q,(.012,-.006,.036),(.052,-.018,.066),.0150,.0125),rc(q,(.052,-.018,.066),(.086,-.020,.078),.0122,.0100)),.010);return smin(d,rc(q,(-.03,0,0),(.02,0,0),.027,.026),.02)*HS
m.sdf(cut(ohand,(wr-D45*.03,-D45)),wr+V(-.08,-.20,-.09),wr+V(.20,.08,.13),.0036,'char',['hand.L'],tris=8000);plates(1,True)
MX=V(-1,1,1);fh=hand_sdf(j,HS);m.sdf(lambda p:cut(fh,(wr-D45*.03,-D45))(p*MX),(wr+V(-.08,-.17,-.09))*MX-V(.24,0,0),(wr+V(-.08,-.17,-.09))*MX+V(.02,.26,.19),.0036,'char',['hand.R'],tris=8000);plates(-1,False)
finish(m,SC,'ember')
