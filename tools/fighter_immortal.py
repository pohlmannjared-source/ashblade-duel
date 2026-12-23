import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
# Bai He, the Drunken Immortal: straw hat, long white beard, patched jade robes, a great wine gourd on the back
SC=.985;W=.98;m=Model('Immortal');j=rig(m,1.0,W)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
ua,el,wr=(j[k] for k in('ua','el','wr'))
sk=Skirt(m,1.05,.84,.158,.130,.130,.145,stiff=.055)
# ---- weathered face
h0,hc=head_sdf(j)
def hs(p):
    q=(p-hc)*V(1.02,1.0,1.0);x=np.abs(q[:,0]);y=q[:,1];z=q[:,2];qq=np.stack([x,y,z],1);d=h0(q+hc)
    d=smin(d,ell(qq,(.041,-.016,.060),(.019,.013,.022)),.010);d=smax(d,-ell(qq,(.058,-.052,.052),(.014,.026,.020)),.018)  # high cheekbones, hollow cheeks
    d=smin(d,rc(qq,(.008,.027,.090),(.044,.028,.074),.0075,.0070),.010);d=smin(d,ell(qq,(0,-.024,.100),(.0125,.0105,.0115)),.006)
    f=ss(.03,.06,z)
    for k in range(4): d=d+.0014*np.exp(-((y-.046-.0095*k-.004*np.sin(q[:,0]*70+k))/.0018)**2)*ss(.05,.03,x)*f
    for k in range(3): d=d+.0013*np.exp(-((y-.004-(k-1)*(.007+.35*(x-.05)))/.0016)**2)*ss(.046,.052,x)*ss(.074,.064,x)*f
    return d+.0024*np.exp(-((x-.021-.36*np.maximum(-.018-y,0))/.0028)**2)*ss(-.014,-.026,y)*ss(-.066,-.050,y)*f
m.sdf(cut(hs,(V(0,1.50,0),V(0,-1,0))),(-.1,1.49,-.13),(.1,1.86,.13),.0030,'skin',SK,tris=18000)
eyes(m,hc)
def strand(P,r,n=5,t=None): k=len(P);t=np.linspace(0,1,k);return tube(P,r*(1-t**2.2)+.0003,n,flat=.55)
g=[]
for x in(1,-1):          # long drooping brows
    for i in range(34):
        t=rng.random();p=onto(hs,[hc+V((.010+.040*t)*x,.028+.007*math.sin(t*2.6),.11)],.001)[0];l=.014+.040*t**1.5;g.append(strand(spline([p,p+V(.010*x,.005,.007),p+V((.016+.4*l)*x,-.1*l,.004),p+V((.018+.55*l)*x,-.9*l,-.004)],9),.0021))
m.add(merge(g),'hair','head');g=[]
for x in(1,-1):          # moustache
    ms=[hc+V(.006*x,-.040,.103),hc+V(.026*x,-.052,.104),hc+V(.046*x,-.092,.090),hc+V(.052*x,-.170,.082),hc+V(.048*x,-.250,.080)];b=m.chain('mus'+('L' if x>0 else 'R'),'head',ms[1:],kind='hair',stiff=.10);g=[]
    for i in range(26): t=np.linspace(0,1,14);P=spline(ms,14)+rng.normal(size=(1,3))*.0048*(.4+t[:,None])+V(0,.05,0)*(rng.random()*t[:,None]);g.append(strand(P,.0030))
    G=merge(g);m.add(G,'hair',b+['head'],k=.02)
bd=[hc+V(0,-.080,.070),hc+V(0,-.145,.098),hc+V(0,-.24,.100),hc+V(0,-.35,.095),hc+V(0,-.47,.088)];bb=m.chain('beard','head',bd,kind='hair',stiff=.09);g=[]
for i in range(190):
    a=rng.uniform(-1,1);s0=onto(hs,[hc+V(a*.062,-.062-.030*(1-a*a)+.055*abs(a)**2.5,.085-.075*abs(a)**2)],.001)[0];t=np.linspace(0,1,15)[:,None];l=rng.uniform(.45,1.)*(1-.55*abs(a)**2);C=spline(bd,60);C=np.stack([np.interp(t[:,0]*l*59,np.arange(60),C[:,c]) for c in range(3)],1)
    P=C+(s0-C[0])*(1-.62*t)+V(a*.022,0,-.012*abs(a))*np.sin(t*3)+rng.normal(size=(1,3))*.006*t;g.append(strand(P,.0036*rng.uniform(.7,1.2)))
G=merge(g);m.add(G,'hair',bb+['head'],k=.028)
def cap(p):
    q=p-hc;x=np.abs(q[:,0]);d=hs(p)-.007-.0022*np.sin(np.arctan2(q[:,0],q[:,1]+.03)*46+6*q[:,2]/.1);return smax(smax(d,(q[:,2]-.022)*.9-(q[:,1]-.02)*1.0,.006),-(q[:,1]+.075),.006)
m.sdf(cap,hc+V(-.1,-.09,-.13),hc+V(.1,.14,.11),.0040,'hair','head',tris=6000)
hp=[hc+V(0,-.02,-.095),hc+V(0,-.12,-.125),hc+V(0,-.24,-.135),hc+V(0,-.36,-.135),hc+V(0,-.47,-.13)];hb=m.chain('mane','head',hp,kind='hair',stiff=.05);g=[]
for i in range(90):
    a=rng.uniform(-1,1);t=np.linspace(0,1,14)[:,None];P=spline(hp,14)+V(a*.075,0,.030*abs(a))*(1-.35*t)+rng.normal(size=(1,3))*.010*t;g.append(strand(P,.0056*rng.uniform(.7,1.2)))
G=merge(g);m.add(G,'hair',hb+['head'],k=.03)
# ---- straw hat, frayed, tipped back
R0=rot((1,0,0),-9);ap=hc+V(0,.175,-.018)
def hat(u,v):
    v=np.maximum(v,0);a=u*2*np.pi;r=.012+.258*v+.010*np.sin(a*3+1)*v**3+.006*np.sin(a*7)*v**4;y=-.118*v**1.15+.012*np.sin(a*2+.5)*v**3-.018*np.exp(-((a-2.2)/.25)**2)*v**4;return (np.stack([np.sin(a)*r,y,np.cos(a)*r],-1))@R0.T+ap
m.add(shell(hat,64,16,.0040,ref=ap-V(0,.2,0)),'straw','head');g=[]
for v in np.linspace(.05,1,22): g.append(tube(hat(np.linspace(0,1,64),np.full(64,v))+V(0,.004,0),.0052 if v<.99 else .0078,6,cap=False))
for i in range(44): v=np.linspace(.06,.99,12);g.append(tube(hat(np.full(12,i/44+.004*math.sin(i*5)),v)+V(0,.0055,0),.0030,5))
for i in range(120): a=rng.random();p=hat(np.array([a]),np.array([.97]))[0];q=hat(np.array([a+rng.normal()*.012]),np.array([1.0+rng.uniform(.03,.13)]))[0]+V(0,rng.normal()*.006,0);g.append(tube([p,(p+q)/2+V(0,.003,0),q],[.0022,.0018,.0003],4))
m.add(merge(g),'straw','head');m.add(turned(ap+V(0,-.004,0),R0@V(0,1,0),[(0,.022),(.010,.019),(.022,.012),(.030,.014),(.040,.007),(.045,.001)],14),'wood','head')
m.add(tube(hat(np.linspace(0,1,64),np.full(64,.40))+V(0,.009,0),.0068,7,cap=False),'cloth_red','head')
for x in(1,-1): m.add(tube(spline([hc+V(.115*x,.085,.0),hc+V(.092*x,.0,.018),hc+V(.070*x,-.075,.035),hc+V(.012*x,-.122,.060)],20),.0034,6),'cloth_red','head')
# ---- robe with wide sleeves
t0=torso(j,1.0,W,.004,.94)
def fold(p):
    a=np.arctan2(p[:,0],p[:,2]);y=p[:,1];return .0046*np.sin(y*58+3.0*a+2.2*np.sin(y*17+a*2))*ss(1.42,1.2,y)*ss(.95,1.05,y)+.004*np.sin(a*9+y*24)*ss(1.24,1.08,y)+.003*wob(p,34,3)
def arm(p):
    h,a,L=limb_uv(p,ua,el);h2,a2,L2=limb_uv(p,el,wr);d=smin(rc(p,ua-D45*.02,el,.066,.066),rc(p,el,wr-D45*.055,.066,.098),.02);s=h/L;d=d-.0062*np.sin(s*23+2.0*np.sin(a*2)+a)*ss(.2,1.0,s)*ss(1.75,1.3,s)-.0075*np.sin(a*5+s*3)*ss(1.0,1.7,s)
    return smax(d,-(rc(p,el+D45*.06,wr+D45*.02,.056,.094)),.004)
def robe(p):
    ax=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);d=smin(t0(p)-.013-fold(p),arm(ax),.045);y=p[:,1]
    vn=np.where(p[:,2]>0,(y-1.25)*.36-np.abs(p[:,0]+.010),y-1.515);return smax(d,np.minimum(vn*.9,d+.02),.006)
CU=wr-D45*.075
m.sdf(cut(robe,(V(0,.985,0),V(0,-1,0)),(V(0,1.545,0),V(0,1,0)),(CU,D45),(CU*V(-1,1,1),D45*V(-1,1,1))),(-.60,.97,-.21),(.60,1.57,.21),.0066,'cloth_jade',SHO+['foarm.L','foarm.R'],tris=36000,k=.026)
m.sdf(cut(torso(j,1.0,W,.008,.94),(V(0,1.535,0),V(0,1,0)),(V(0,1.2,0),V(0,-1,0))),(-.14,1.18,-.16),(.14,1.55,.17),.008,'cloth_light',TOR+['neck'],tris=6000)
for x in(1,-1):          # lapels
    ys=np.linspace(1.515,1.05,34);xs=np.where(ys<1.25,(ys-1.25)*.60+.004,np.maximum((ys-1.25)*.38,0)+.004);P=np.stack([xs*x,ys,0*ys],1);z=np.full(34,.30)
    for _ in range(40): z=z-np.minimum(t0(np.stack([P[:,0],P[:,1],z],1))-.018,.02)*.9
    P[:,2]=z+(.005 if x>0 else 0);P=np.concatenate([spline(np.array([V(0,1.530,-.092),V(.045*x,1.532,-.070),V(.074*x,1.53,-.02),V(.084*x,1.524,.03)]),9),P[2:]]);P=spline(P[::3],64);N=nrm(grad(t0,P)*V(1,.4,1));m.add(band(P,N,.050,.0065,7),'cloth_dark',['chest','spine','hips','neck']);m.add(band(P+N*.003,N,.010,.0068,3),'cord',['chest','spine','hips','neck'])
for i,(c,n,w,h,mt) in enumerate([((.105,1.36,.16),(.3,0,1),.082,.075,'patch_a'),((-.11,1.21,.13),(-.5,0,1),.088,.070,'patch_b'),((.10,1.18,-.13),(.3,0,-1),.10,.09,'patch_a'),((-.09,1.40,-.16),(-.2,0,-1),.085,.080,'patch_b')]): patch(m,robe,c,n,(.1,1,0),w,h,mt,TOR+['clav.L','clav.R'])
for x,t,mt in((1,.55,'patch_b'),(-1,.42,'patch_a')): c=(lerp(ua,el,t)+BK*.07)*V(x,1,1);patch(m,robe,c,BK*V(x,1,.2),D45*V(x,1,1),.070,.085,mt,['uparm.L' if x>0 else 'uparm.R'])
# ---- waist: rope belt, sash, small flasks, coins
for i,(y,o) in enumerate(((1.085,.020),(1.050,.025),(1.020,.019))): P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),90,off=o,tilt=lambda a,i=i:.008*np.sin(a*2+i*2));m.add(band(P,D,.044,.0065,9,closed=True),'cloth_dark',['hips','spine'])
P,D=surf_loop(t0,(0,1.055,0),(0,1,0),(0,0,-1),120,off=.040);m.add(rope(P,.0135,3,20,8),'rope','hips');fz=P[60][2]
m.add(rope(spline([V(.03+math.cos(a)*.040,1.055+math.sin(a*2)*.022,fz+.014+.012*math.cos(a*3)) for a in np.linspace(0,6.283,14)],70),.0115,3,8,8),'rope','hips')
def gourd(c,s,mat,skin,tilt=0.,ax=(1,0,0),seg=28):
    R=rot(ax,tilt);n=R@V(0,1,0);pr=[(-.250,.010),(-.246,.060),(-.225,.105),(-.185,.143),(-.130,.163),(-.070,.158),(-.020,.128),(.018,.092),(.045,.078),(.075,.082),(.110,.098),(.150,.104),(.190,.092),(.222,.062),(.243,.032),(.262,.021),(.290,.018),(.300,.020)]
    q=np.array(pr);hh=np.linspace(0,len(pr)-1,48);S=spline(q,48);m.add(turned(c,n,[(a*s,max(b,.004)*s) for a,b in S],seg),mat,skin);m.add(turned(np.asarray(c)+n*.292*s,n,[(0,.021*s),(.018*s,.024*s),(.045*s,.019*s),(.055*s,.004*s)],14),'cloth_red',skin);return n
for k,(dx,l,s) in enumerate(((.105,.16,.20),(.140,.23,.16),(-.12,.18,.13))):
    p0=V(dx,1.045,.125-.25*abs(dx)*.2);pts=[p0,p0+V(.006,-l*.5,.020),p0+V(.010,-l,.030),p0+V(.010,-l-.30*s*2,.032)];b=m.chain(f'fl{k}','hips',pts,kind='scarf',stiff=.06);m.add(rope(spline(pts[:3],16),.0038,3,5,6),'cloth_red',b,k=.02);gourd(pts[2]-V(0,.30*s,0),s,'gourd' if k<2 else 'jade',b[2],seg=18)
# ---- the great gourd
G0=V(.015,1.245,-.262);n=gourd(G0,.94,'gourd','chest',-10,(.55,0,1));RG=rot((.55,0,1),-10)
def gl(h,r,k=60,tl=0.): a=np.linspace(0,6.2832,k);return np.asarray(G0)+(np.stack([np.cos(a)*r,h+tl*np.sin(a),np.sin(a)*r],1))@RG.T
for h,r in((.040,.081),(.054,.083),(-.105,.156),(-.120,.155)): m.add(rope(gl(h,r),.0088,3,16,7),'cloth_red','chest')
for i in range(8): a=i/8*6.283;pp=spline([np.asarray(G0)+RG@V(math.cos(a+f*.35)*r,h,math.sin(a+f*.35)*r) for f,h,r in((0,.047,.084),(1,-.015,.122),(2,-.060,.150),(3,-.112,.158),(2,-.165,.146),(1,-.215,.112))],26);m.add(tube(pp,.0042,6),'cloth_red','chest')
def tag(u,v): a=(u-.5)*.62+2.55-1.57-1.57-1.15;h=-.045-.120*v;r=np.interp(h,[-.18,-.13,-.07,-.02],[.139,.156,.151,.124])+.0035;return np.asarray(G0)+np.stack([np.cos(a)*r,h+0*a,np.sin(a)*r],-1)@RG.T
m.add(shell(tag,12,14,.0022,ref=G0),'paper','chest')
for a,b in(((.2,.18),(.8,.15)),((.5,.10),(.48,.55)),((.25,.42),(.78,.38)),((.3,.62),(.72,.60)),((.3,.62),(.32,.90)),((.72,.60),(.70,.90)),((.30,.88),(.72,.88))): u=np.linspace(a[0],b[0],7);v=np.linspace(a[1],b[1],7);P=tag(u,v);P=P+nrm(P-G0)*.0030;m.add(tube(P,.0042*np.array([.6,1,1,.9,.8,.9,.4]),5,flat=.3,up=nrm(P-G0)[0]),'ink','chest')
ax=nrm(V(.80,1,0));tors=lambda p:smax(robe(p),np.abs(p[:,0])-.215,.02);P,D=surf_loop(tors,(0,1.29,0),ax,(0,0,-1),96,off=.006);m.add(band(even(P),D,.030,.0062,5,closed=True),'leather',SHO)
# ---- prayer beads
Bd=spline([V(0,1.520,-.105),V(.085,1.525,-.060),V(.118,1.49,.03),V(.105,1.38,.12),V(.060,1.27,.14),V(0,1.215,.14),V(-.060,1.27,.14),V(-.105,1.38,.12),V(-.118,1.49,.03),V(-.085,1.525,-.060),V(0,1.520,-.105)],300);Bd=onto(lambda p:smin(robe(p),t0(p)-.013,.01),Bd,.0135,12);C=arclen(Bd);nb=int(C[-1]/.0262);g=[];g2=[]
for i in range(nb): (g2 if i%9==4 else g).append(ball(at(Bd,C,(i+.5)/nb*C[-1]),.0128 if i%9!=4 else .0150,12,7))
m.add(merge(g),'wood',['chest','spine','neck']);m.add(merge(g2),'jade',['chest','spine','neck']);c=at(Bd,C,C[-1]/2)+V(0,-.026,.008);m.add(ball(c,.018,14,8),'jade','spine')
m.add(merge([tube([c+V(math.cos(a)*.004,-.015,math.sin(a)*.004),c+V(math.cos(a)*.012,-.05,.004+math.sin(a)*.010),c+V(math.cos(a)*.014,-.115,.006+math.sin(a)*.011)],[.002,.0026,.0008],4) for a in np.linspace(0,6.283,20)]),'cloth_red','spine')
# ---- long skirts of the robe, frayed and patched
for sg,o in((1,.026),(-1,.018)):
    S=sk.panel(8 if sg>0 else 14,178,sg,o,1.0,rag=.022);sk.cloth(S,70,34,'cloth_jade','cloth_mid','cloth_dark')
    for (u,v,w,h,mt) in(((.18,.52,.095,.11,'patch_a'),(.46,.74,.11,.10,'patch_b'),(.75,.40,.10,.12,'patch_a')) if sg>0 else ((.25,.70,.10,.12,'patch_b'),(.52,.45,.11,.10,'patch_a'),(.85,.68,.12,.11,'patch_b'))):
        def Q(a,b,u=u,v=v,w=w,h=h,S=S): q=S(u+(a-.5)*w*1.15,v+(b-.5)*h*1.2);return q+nrm(q*V(1,0,1))*.0052
        H=shell(Q,8,8,.0026,.0006,ref=(0,.8,0));m.add(H,mt,sk.W(H[0]));t=[]
        for a in np.linspace(.06,.94,7):
            for b0,b1 in((-.06,.08),(.92,1.06)):
                for sw in(0,1): q=Q(np.array([a,a]),np.array([b0,b1])) if sw else Q(np.array([b0,b1]),np.array([a,a]));e=nrm(q[0]*V(1,0,1));t.append(tube([q[0]+e*.002,(q[0]+q[1])/2+e*.005,q[1]+e*.002],.0013,4))
        H=merge(t);m.add(H,'cord',sk.W(H[0]))
    sk.cloth(sk.panel(24,120,sg,.040,.40,rag=.03,taper=8),36,14,'cloth_dark','cloth_mid','trim')
F=lambda u,v:sk.at(np.radians((u-.5)*2*(13+3*v)),.02+v*.72,.036+.006*np.sin(u*9)*v);sk.cloth(F,16,20,'cloth_dark','cloth_mid','trim')
# ---- arms and legs
st=len(m.parts);legs(m,j,'cloth_light','cloth_mid','cloth_light',bag=.012,sole_='straw',stud=None)
m.sdf(cut(hand_sdf(j,.98,0),(wr-D45*.03,-D45)),wr+V(-.06,-.14,-.07),wr+V(.13,.06,.08),.0032,'skin',['hand.L'],tris=7500)
def fore(p): h,a,L=limb_uv(p,el,wr);return smax(rc(p,el,wr,.044,.030)-.0024*np.sin(h*150+a),np.maximum(.02-h,h-L*1.0),.004)
m.sdf(fore,np.minimum(el,wr)-.06,np.maximum(el,wr)+.06,.0046,'cloth_light','foarm.L',tris=3500)
for t in(.80,.93): P=[lerp(el,wr,t)+.0345*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,22)];m.add(merge([ball(q,.0088,9,6) for q in P[:-1]]),'wood','foarm.L')
P=[];d0=[];AX=nrm(D45)
for a in np.linspace(0,6.283,46): q=V(0,math.cos(a),math.sin(a));P.append(CU-D45*.010+(AR@q)*(.0985+.0075*math.sin(a*5+4.6)));d0.append(AR@q)
m.add(band(np.array(P),np.array(d0),.042,.0056,5,closed=True),'cloth_dark','foarm.L');m.mirror(st)
finish(m,SC,'immortal')
