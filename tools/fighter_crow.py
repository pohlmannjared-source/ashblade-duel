import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from look import *
from kit import finish
# Lu Yan, the Paper Crow: a cloak of black feathers, a crow's face folded from white paper, ink up to the wrists, charms that never hang still
SC=1.01;LK=Look('crow');m,j,h,hc=LK.m,LK.j,LK.h,LK.hc;hs=LK.head;nk=j['neck'];rng=np.random.default_rng(31)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
ua,el,wr,th,kn_,an,to=(j[k] for k in('ua','el','wr','th','kn','an','to'));EX=j['eye'][0];MX=V(-1,1,1)
LK.skin(('head','jaw','neck','eye'),.5);LK.face(brow='eyebrow009')
# ---- the mask: flat facets of folded paper running out into a beak
def pl(q,n,d): n=nrm(V(*n));return q@n-d
def solid(p,o=0.):
    q=p-hc;x=np.abs(q[:,0]);q=np.stack([x,q[:,1],q[:,2]],1)
    f=np.maximum.reduce([pl(q,(1,.05,.62),.1000),pl(q,(.55,1,.55),.1130),pl(q,(.62,-1,.45),.1120),pl(q,(.42,.12,1),.1150),pl(q,(1,-.35,-.05),.0830),pl(q,(.0,1,.35),.1000)])
    t=np.clip((q[:,2]-.070)/.215,0,1);w=lerp(.046,.0025,t**.85);cy=lerp(-.012,-.052,t**1.7);hu=lerp(.042,.0035,t**.9);hl=lerp(.040,.0025,t);dy=q[:,1]-cy;r=x/w+np.where(dy>0,dy/hu,-dy/hl);b=np.maximum.reduce([(r-1)*np.minimum(w,hl)*.62,q[:,2]-.287,.03-q[:,2]])   # a four-sided beak, drooping at the tip
    return np.minimum(f-.006,b)-o
def msk(p):
    q=p-hc;x=np.abs(q[:,0]);y=q[:,1];z=q[:,2];d=np.abs(solid(p)+.0030)-.0030;d=np.maximum(d,.002-(hs(p)-.0005));d=np.maximum(d,-(z-.012));d=np.maximum(d,-(y+.098-.10*np.maximum(z-.08,0)))
    e=np.stack([x-(EX+.004),y-.008-.42*(x-EX),z*0],1);ey=np.maximum(np.abs(e[:,0])-.0200,np.abs(e[:,1])-.0072*(1-.45*np.clip(e[:,0]/.02,-1,1)));d=np.maximum(d,-np.maximum(ey,.03-z))
    return np.maximum(d,-np.maximum(np.abs(y+.019+.045*np.clip((z-.07)/.215,0,1)**1.7)-.0013,.108-z))    # the line between the halves of the beak
m.sdf(msk,hc+V(-.10,-.12,-.0),hc+V(.10,.12,.30),.0029,'mask','head',tris=22000)
on=lambda P,o=.0004:onto(solid,P,o,12)
for x in(1,-1):
    m.add(dome(hc+V(EX*x,.007,.086),V(.1*x,0,1),.0060,.7,12,4),'glow','head')
    for pts,w in(([(EX-.024,-.004,.13),(EX-.010,-.008,.12),(EX+.012,-.004,.11),(EX+.034,.014,.08)],.0036),([(EX-.020,.024,.12),(EX+.004,.030,.11),(EX+.032,.046,.08)],.0046),([(EX+.006,-.014,.11),(EX+.008,-.040,.10),(EX+.004,-.070,.09)],.0030),([(.020,.004,.14),(.013,-.006,.19),(.005,-.026,.24)],.0030)):   # brushwork
        P=on(spline([hc+V(a*x,b,c) for a,b,c in pts],22));t=np.linspace(0,1,22);N=nrm(grad(solid,P));m.add(tube(P,w*np.sin(.25+t*2.85)*(1+.25*np.sin(t*31+x)),6,flat=.18,up=N[8]),'ink','head')
P=on(spline([hc+V(0,.074,.11),hc+V(.002,.052,.12),hc+V(0,.030,.13)],14));m.add(tube(P,.0058*np.sin(np.linspace(.3,2.9,14)),7,flat=.2,up=V(0,.2,1)),'cloth_red','head');P=on(np.array([hc+V(0,.088,.10)]))[0];m.add(dome(P,V(0,.6,1),.0050,.25,12,2),'cloth_red','head')
for i in range(9): # torn paper fringe round the back edge
    for x in(1,-1): a=-.085+.021*i;p=on(np.array([hc+V(.085*x,a,.016)]),-.001)[0];l=rng.uniform(.014,.034);d=nrm(V(.5*x,.10*(i-3),-1));m.add(shell(lambda u,v,p=p,l=l,d=d:p+d*(v*l)[...,None]+V(0,1,0)*((u-.5)*.019*(1-.75*v))[...,None],4,5,.0012,.0003,ref=hc),'mask','head')
cordP=lambda y,s_:onto(hs,spline([hc+V(.084*s_,y,.02),hc+V(.088*s_,y+.012,-.03),hc+V(.055*s_,y+.022,-.09),hc+V(0,y+.024,-.11)],24),.012)
for s_ in(1,-1): m.add(tube(cordP(.030,s_),.0030,6),'cord','head')
# ---- hair: loose black, tied low, a few quills stuck through it
def st(P,r): P=np.asarray(P);return lock(P,r*4.0,LK.out(P[len(P)//3]),rng.integers(0,3),.25,taper=.25)
knot=hc+V(0,-.010,-.128);line=lambda a:.072-.030*ss(.8,1.3,np.abs(a))-.090*ss(1.8,2.45,np.abs(a));LK.scalp(line,.006);LK.swept(line,knot,layers=((60,.030,.008),(60,.024,.014),(40,.019,.020)))
g=[]
for i in range(70):  # tufts standing off the crown like ruffled plumage
    a=rng.uniform(-2.6,2.6);y=rng.uniform(.045,.115);p0=LK.on_head((hc+V(math.sin(a)*.08,y,math.cos(a)*.08))[None],.014)[0];o=nrm(p0-hc);l=rng.uniform(.035,.075);b=nrm(o*.7+V(0,.15,-1));g.append(st(spline([p0-b*.02,p0+b*l*.5+o*.006,p0+b*l+o*.012+V(0,-.012,0)],8),.0036*rng.uniform(.7,1.3)))
m.add(merge(g),'locks','head')
hp=[knot,knot+V(0,-.05,-.035),knot+V(0,-.17,-.055),knot+V(0,-.30,-.060),knot+V(0,-.43,-.055),knot+V(0,-.54,-.05)];hb=m.chain('tail','head',hp,kind='hair',stiff=.045);g=[]
for i in range(46): a=rng.uniform(0,6.283);r=math.sqrt(rng.random());t=np.linspace(0,1,18)[:,None];P=spline(hp,18)+V(math.cos(a),0,.6*math.sin(a))*r*(.010+.026*np.sin(np.clip(t*2.4,0,1.8)))+V(0,.15,0)*rng.random()**2*t;g.append(st(P,.0050*rng.uniform(.7,1.2)))
groom(m,g,hb,k=.03);m.add(rope([hp[0]+V(math.cos(a)*.021,-.020+.006*math.sin(a),-.014+math.sin(a)*.018) for a in np.linspace(0,6.283,24)],.0050,3,9,6),'cord','head')
def feather(c,d,n,L,w,bend=.12,nu=7,nv=8,th=.0018,mat=True,twist=0.):
    """one feather from c along d, its face towards n: a quill and two vanes with a notch or two"""
    d=nrm(d);s_=nrm(np.cross(d,n));n=np.cross(s_,d);k=rng.uniform(0,6)
    def S(u,v):
        u=np.asarray(u,float);v=np.clip(np.asarray(v,float),0,1);q=(u-.5)*2;W=w*np.sin(np.clip(.32+v*2.62,0,3.1))**.75*(1-.12*np.maximum(np.sin(v*19+k),.75)*(np.abs(q)>.8));return c+d*(v*L-np.abs(q)*w*.55)[...,None]+s_*(q*W*.5)[...,None]+n*(-bend*L*v**2*1.0-.16*w*q*q+.0035*np.exp(-(q/.16)**2))[...,None]
    return shell(S,nu,nv,th,.0004,ref=c-n*.2)
g=[]
for x,y,a,l in((1,.075,.5,.16),(1,.045,.9,.13),(-1,.080,.6,.14)): c=hc+V(.055*x,y,-.070);g.append(feather(c,V(x*.8,a,-.8),V(x*.4,.8,.2),l,.030))
m.add(merge(g),'feather','head')
# ---- narrow black coat over white, high paper collar
vx=lambda y:np.maximum((y-1.28)*.33,0);LK.shirt('cloth_light',vx,1.28)
LK.jacket('cloth_dark','cloth_mid',ease=.008,sleeve=.014,puff=.006,cuff=.74,hem=.975,belt=1.075,let_out=.10,opening=lambda v:(v[:,2]>nk[2]-.01)&(np.abs(v[:,0])<vx(v[:,1])-.004)|(v[:,1]>nk[1]-.002));robe=LK.over();t0=lambda p:smax(robe(p),np.abs(p[:,0])-.178,.015)+.004
LK.lapels(robe,vx,1.28,'cloth_light','cloth_red',w=.040,ew=.008,over=-1,y1=1.17)
for i,(y,w,o) in enumerate(((1.165,.046,.017),(1.128,.048,.021),(1.090,.048,.021),(1.052,.046,.017))): P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),84,off=o,tilt=lambda a,i=i:.007*np.sin(a*2+i*2));m.add(band(even(P,2),D,w,.0055,9,closed=True),'cloth_red',['hips','spine'])
P,D=surf_loop(t0,(0,1.108,0),(0,1,0),(0,0,-1),110,off=.040,tilt=lambda a:.010*np.sin(a+2));m.add(rope(P,.0075,3,24,7),'cloth_light','spine');fz=P[55][2]
m.add(rope(spline([V(.02+math.cos(a)*.030,1.108+math.sin(a*2)*.017,fz+.008+.009*math.cos(a*3)) for a in np.linspace(0,6.283,14)],60),.0065,3,8,7),'cloth_light','spine')
# ---- charms: strips of paper with a line of brushwork
def charm(name,parent,p0,out,l=.17,w=.052,s_=.05,skin=None,col='ink'):
    p0=np.asarray(p0,float);o=nrm(np.asarray(out,float)*V(1,0,1));x_=np.cross(V(0,1,0),o);pts=[p0]+[p0+V(0,-s_-l*f,0)+o*.012 for f in(0,.33,.66,1)];b=m.chain(name,parent,pts,kind='scarf',stiff=.012);m.add(tube([pts[0],lerp(pts[0],pts[1],.5)+o*.004,pts[1]],.0017,4),'cord',b[0]);ph=rng.uniform(0,6);n=rng.integers(3,6)
    S=lambda u,v:p0+V(0,-s_,0)+o*.012+V(0,-1,0)*(v*l)[...,None]+x_*((u-.5)*w)[...,None]+o*(.007*np.sin(v*5+ph)+.003*np.cos((u-.5)*3))[...,None]
    m.add(shell(S,6,14,.0014,.0002,ref=p0-o),'paper',b,k=.02);g=[]
    def ln(a,c,r): P=S(np.linspace(a[0],c[0],7),np.linspace(a[1],c[1],7))
    for sd in(1,-1):
        for i in range(n): v=.10+.72*i/n;k=rng.uniform(.18,.34);P=S(np.linspace(.5-k,.5+k,6),v+.02*np.sin(np.linspace(0,3,6)+i));g.append(tube(P+o*.0016*sd,.0028*np.array([.5,1,.9,.8,1,.4]),5,flat=.3,up=o))
        P=S(.5+.05*np.sin(np.linspace(0,9,14)+ph),np.linspace(.06,.90,14));g.append(tube(P+o*.0017*sd,.0027*np.sin(np.linspace(.4,3.0,14)),5,flat=.3,up=o))
    m.add(merge(g),col,b,k=.02)
K=LK.hang(1.05,.86,.22,stiff=.05)
for sg in(1,-1):
    K.panel(*sorted((14*sg,179*sg)),'cloth_dark','cloth_mid',off=.010,full=.09,folds=.011,nu=72,nv=50,rag=.02,taper=-4,seed=sg+2,v1=1.)
    K.panel(*sorted((30*sg,110*sg)),'cloth_light','cloth_light',off=.004,full=.06,folds=.008,nu=40,nv=40,v1=1.06,seed=sg+6,edge=(0,0,1),trim='cloth_mid')
    K.panel(*sorted((28*sg,122*sg)),'cloth_mid','cloth_dark',off=.028,full=.08,folds=.008,nu=48,nv=22,v1=.40,rag=.015,taper=5,seed=sg+5)
K.panel(-12,12,'cloth_red','cloth_dark',off=.028,full=.07,folds=.005,nu=18,nv=40,v1=.72,seed=12,trim='cloth_light',trim_w=.012)
for i,(a,l) in enumerate(((22,.19),(-24,.16),(48,.15),(-52,.21),(78,.18),(-84,.17))): q=K.at(np.array([float(a)]),np.array([.01]),.066)[0];charm(f'chm{i}','hips',q,q,l,.050,.04+.03*(i%2),col='ink' if i%3 else 'cloth_red')
# ---- the cloak: rows of feathers over a dark lining, moved by five chains
CA=(-.24,-.12,0,.12,.24);CL=1.18
def cz(x,v): return -.150-.085*np.sin(np.minimum(v*2.0,1.57))-.03*v+.30*np.abs(x)**1.7*(1-.55*v)
for k,x in enumerate(CA): m.chain(f'cape{k}','chest',[V(x*(.68+.80*v),1.555-CL*v-1.1*x*x,cz(x,v)) for v in np.linspace(0,1,6)],kind='cape',stiff=.035)
def capew(v):
    nm=[f'cape{k}_{i}' for k in range(5) for i in range(5)]+['chest'];W=np.zeros((len(v),26));t=np.clip((1.565-v[:,1])/CL,0,1);xx=np.clip(v[:,0]/(.68+.80*t),-.24,.24);t=t*5-.5;f=(xx+.24)/.12;c0=np.minimum(np.floor(f).astype(int),3);fx=f-c0;i0=np.floor(t).astype(int);fr=t-i0;r=np.arange(len(v))
    for dc,wc in((0,1-fx),(1,fx)):
        for di,wt in((0,1-fr),(1,fr)): i=np.minimum(i0+di,4);np.add.at(W,(r,np.where(i<0,25,(c0+dc)*5+np.maximum(i,0))),wc*wt)
    return nm,W
def cape(u,v): x=(np.asarray(u)-.5)*.54;v=np.maximum(v,0);return np.stack([x*(.68+.80*v),1.560-CL*v*(1+.03*np.sin(np.asarray(u)*21))-1.1*x*x,cz(x,v)+(.004+.016*v)*np.sin(np.asarray(u)*24+1.2*np.sin(v*4))],-1)
g=shell(lambda u,v:cape(u,v*.90),46,34,.0045,ref=(0,1.1,.0));m.add(g,'cloth_dark',capew(g[0]));g=[]
R_=13
for r in range(R_):
    n=13+(r%2)
    for i in range(n):
        u=(i+.5-.5*(r%2)+.0)/13;u=np.clip(u+rng.normal()*.008,.01,.99);v=.02+.86*r/(R_-1);p=cape(np.array([u]),np.array([v]))[0];q=cape(np.array([u]),np.array([v+.03]))[0];d=nrm(q-p);sx=nrm(cape(np.array([min(u+.02,1)]),np.array([v]))[0]-cape(np.array([max(u-.02,0)]),np.array([v]))[0]);no=nrm(np.cross(sx,d));no=no if no[2]<0 else -no
        L=lerp(.13,.23,r/(R_-1))*rng.uniform(.9,1.12);g.append(feather(p+no*(.006+.002*(i%2)),d+sx*rng.normal()*.10+no*.10,no,L,lerp(.050,.058,r/(R_-1)),.05,5,7))
g=merge(g);m.add(g,'feather',capew(g[0]))
# feathered mantle over both shoulders and a ruff at the neck
LAY=[]
for r in range(5):
    for sgn in(1,-1):
        for c in range(15):
            f=(c+.5*(r%2)+.25)/15;a=math.radians(lerp(6,176,f))*sgn;D0=V(math.sin(a),0,math.cos(a));Rs=.078+.030*r;b_=nk+V(0,.024-.012*r-.0062*r*r,-.006)+D0*V(1.18,1,.95)*Rs;dn=nrm(D0*V(1.2,0,.85)*(1-.10*r)+V(rng.normal()*.08,-.34-.20*r,rng.normal()*.08));no=nrm(np.cross(np.cross(dn,V(0,1,0)),dn));no=no if no[1]>0 else -no;LAY.append((r,feather(b_+no*.008,dn,no,.105*(1+.12*r)*rng.uniform(.9,1.15),.048,.16,6,7)))
for r in range(5):
    v,F,*u=merge([g for q,g in LAY if q==r])
    for _ in range(8): d=robe(v);v=v+nrm(grad(robe,v)*V(1,1.3,1))*(np.clip(.012+.0045*(4-r)-d,0,.02))[:,None]
    m.add((v,F,*u),'feather',['chest','clav.L','uparm.L','clav.R','uparm.R'],k=.05)
g=[]
for r in range(2):
    for c in range(26): a=(c+.5*r)/26*2*math.pi;D0=V(math.sin(a),0,math.cos(a));b_=nk+V(0,.018-.014*r,.004)+D0*V(.068,0,.066);k=.55+.45*math.cos(a);g.append(feather(b_,D0*(.75+.3*r)+V(0,1.0-.55*r-.35*k,0),V(0,.4,0)-D0*-.6,(.105-.030*k)*rng.uniform(.88,1.15),.034,-.06,5,6))
m.add(merge(g),'feather',['neck','chest'],k=.05)
c=V(0,1.488,.0)
z=.3
for _ in range(60): z-=min(max(float(robe(np.array([[0,1.478,z]]))[0])-.016,-.02),.02)*.8
c=V(0,1.478,z);m.add(turned(c,(0,.15,1),[(0,.024),(.005,.025),(.009,.020),(.006,.013),(.010,.010)],20),'gold','chest');m.add(dome(c+V(0,.001,.007),V(0,.15,1),.010,.8,14,4),'jade','chest')
for x in(1,-1): m.add(rope(spline([c,c+V(.05*x,.022,-.004),c+V(.10*x,.050,-.034)],18),.0042,3,6,6),'cloth_red',['chest','clav.L','clav.R']);charm(f'cch{0 if x>0 else 1}','chest',c+V(.040*x,.0,.006),V(.2*x,0,1),.13,.038,.05)
for i,(x,v) in enumerate(((.15,.30),(-.17,.42),(.05,.55),(-.06,.22))): # and some caught in the feathers
    p=cape(np.array([.5+x]),np.array([v]))[0]+V(0,0,-.030);b=[f'cape{int(round((x*.54+.24)/.12))}_{min(4,int(v*5))}'][0];charm(f'cpc{i}',b,p,V(x,0,-1),.15,.046,.03,col='cloth_red' if i==1 else 'ink')
# ---- arms
LK.trousers('cloth_mid',ease=.010,puff=.016,end=.44);legpart=m.parts.pop();s0=len(m.parts)
LK.hands('skin',off=0);k=LK.w(*FING)>.35;LK.skin(FING,.45,'stain',.0007,'.L');hf=LK.handfield()
def ink(p): q=(p-wr)@AR;return smax(hf(p)-.0010,.030-q[:,0]+.012*np.sin(q[:,2]*210)+.006*np.sin(q[:,2]*90+1)+.004*np.sin(q[:,1]*300),.0015)
m.sdf(ink,wr+D45*.05-.085,wr+D45*.05+.085,.0036,'stain','hand.L',tris=2600)
for i in range(7): t=.52+.075*i;P,D=surf_loop(LK.body,lerp(el,wr,t),nrm(D45+V(0,0,.13*(-1)**i)),(0,0,1),30,off=.004+.0016*(i%2),rmax=.09);m.add(band(P,D,.026,.003,5,closed=True),'cloth_light','fotw.L')
P,D=surf_loop(LK.body,lerp(el,wr,.90),D45,(0,0,1),30,off=.010,rmax=.09);m.add(rope(P,.0038,3,10,6),'cord','fotw.L')
S0=lerp(el,wr,.12);S1=lerp(el,wr,.70);g=[]
for r in range(4): # feathers along the outside of the sleeve, like the edge of a wing
    for i in range(7): t=(i+.5*(r%2))/7;p=lerp(ua,el,.55) if r==9 else lerp(S0,S1,t);a=math.radians(-160+34*r);n=AR@V(0,math.cos(a),math.sin(a));g.append(feather(p+n*.050,n*.9+D45*.75+V(0,-.15,0),D45*-1+n*.4,.15*(1-.10*r)*rng.uniform(.9,1.1),.040,.05,5,6))
m.add(merge(g),'feather','fotw.L')
# ---- legs and taloned boots
LK.legstart=len(m.parts);f=LK.boots('leather','lacquer',.47,fat=.009);LK.wraps(f,'cloth_dark',np.linspace(.44,.15,9),w=.032)
for t in(.15,.42,.66): P,D=surf_loop(f,an+(to-an)*t+V(0,.004,.005),(0,.25,1),(0,-1,0),40,off=.003,rmax=.12);m.add(band(P,D,.018,.004,5,closed=True),'cloth_red' if t<.2 else 'cloth_dark','foot.L')
P,D=surf_loop(f,LK.shin(.455),(0,1,0),(0,0,-1),40,off=.007,rmax=.14);m.add(rope(P,.0055,3,13,6),'cloth_red','shin.L')
tp=V(to[0]+.008,.022,to[2]+.085)
for x,l in((-.026,.042),(.0,.052),(.026,.042)): p=tp+V(x,.012,-.012);m.add(tube(spline([p-V(0,-.012,.020),p+V(x*.15,.010,l*.45),p+V(x*.25,-.010,l),p+V(x*.28,-.022,l+.004)],10),np.linspace(1,.06,10)*.0098,8),'iron','toe.L')
p=an+V(0,-.045,-.055);m.add(tube(spline([p,p+V(0,.012,-.030),p+V(0,-.010,-.058)],8),np.linspace(.011,.0006,8),8),'iron','foot.L')
m.mirror(s0);m.parts.append(legpart)
for S_,x in(('L',1),('R',-1)): p=(lerp(el,wr,.90)-BK*.030)*V(x,1,1);charm('wch'+S_,'fotw.'+S_,p,V(x,0,.3),.15,.040,.05,col='ink' if x>0 else 'cloth_red')
finish(m,SC,'crow')
