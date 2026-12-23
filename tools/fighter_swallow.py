import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from body import *
# Yan Shuang, the Frost Swallow. Built at human scale 1, then shrunk by SC on export.
SC=.965;W=.90;m=Model('Swallow');j=rig(m,1.0,W)
SK=['neck','head'];TOR=['hips','spine','chest'];SHO=['chest','clav.L','uparm.L','clav.R','uparm.R','spine','neck','hips']
ua,el,wr,th,kn_,an,to=(j[k] for k in('ua','el','wr','th','kn','an','to'))
CA=[24,68,112,158,-158,-112,-68,-24];CN=['skA','skB','skC','skD','skE','skF','skG','skH'];TOP,LN=1.06,.90
def rad(a,v,o=0):
    v=np.maximum(v,0);x=np.sin(a);z=np.cos(a);return 1/np.sqrt((x/(.150+.13*v**.8))**2+(z/(.122+.16*v**.85))**2)+o
for n,a in zip(CN,CA):
    r=math.radians(a);m.chain(n,'hips',[V(math.sin(r),0,math.cos(r))*float(rad(r,v,.012))+V(0,TOP-LN*v,0) for v in np.linspace(0,1,5)],kind='skirt',stiff=.07)
SKW=skirt_skin(m,CN,CA,TOP,LN)
# ---- head, neck
hs0,hc=head_sdf(j);hs=lambda p:hs0((p-hc)*V(1.06,1.0,1.0)+hc)*.95
m.sdf(cut(hs,(V(0,1.50,0),V(0,-1,0))),(-.1,1.49,-.13),(.1,1.86,.13),.0036,'skin',SK,tris=9000)
for x in(1,-1):
    e=hc+V(.0305*x,.005,.0735);m.add(dome(e-V(0,0,.004),V(0,0,1),.0135,1.1,14,7),'eye','head',mask=0.0);m.add(dome(e+V(0,0,.0106),V(0,0,1),.0064,.5,12,3),'glow','head')
# full lacquer mask: brow ridge, narrow beaked nose, slit eyes
def face(p):
    q=p-hc;x=np.abs(q[:,0]);qq=np.stack([x,q[:,1],q[:,2]],1)
    d=un(.02,hs(p),ell(qq,(0,-.02,.052),(.050,.078,.050)),ell(qq,(.036,-.022,.056),(.022,.020,.026)))
    d=smin(d,rc(qq,(0,.024,.092),(0,-.036,.118),.0055,.0085),.016);d=smin(d,rc(qq,(.010,.030,.096),(.052,.044,.070),.0060,.0035),.012);return d
def msk(p):
    q=p-hc;x=np.abs(q[:,0]);y=q[:,1];qq=np.stack([x,y,q[:,2]],1);d=np.abs(face(p)-.0075)-.0026
    d=smax(d,y-(.062+.35*np.maximum(x-.03,0)),.003);d=smax(d,-(q[:,2]-(.004+.22*np.maximum(y,0))),.003);d=smax(d,-(y+.112),.003)
    d=smax(d,-ell(qq,(.0325,.0045,.095),(.0200,.0062,.05),rot((0,0,1),15)),.0025)
    d=smax(d,-ell(qq,(0,-.074,.10),(.017,.0016,.05)),.002)   # mouth line
    return d-.0022*np.exp(-((y+.052+.5*x)/.0035)**2)*ss(.012,.03,x)-.0016*np.exp(-((y-.053-.35*np.maximum(x-.03,0))/.003)**2)
m.sdf(msk,hc+V(-.09,-.125,-.02),hc+V(.09,.09,.14),.0025,'lacquer','head',tris=17000)
def onF(P,o=.0112):
    P=np.asarray(P,float)
    for _ in range(12): P=P-((face(P)-o)[:,None]*nrm(grad(face,P)))*.9
    return P
# gold-mended cracks and painted feathers on the mask
for pts in([(.012,.060),(.016,.040),(.010,.026),(.018,.012),(.012,-.004),(.020,-.022),(.034,-.034),(.040,-.052)],[(.018,.012),(.006,.004)],[(.020,-.022),(.008,-.030)],[(-.050,.036),(-.040,.026),(-.046,.014)]):
    P=onF(spline([hc+V(a,b,.11) for a,b in pts],len(pts)*5));m.add(tube(P,.0013,5),'gold','head')
for x in(1,-1):
    for i in range(3):
        P=onF(spline([hc+V((.040+.004*i)*x,-.016-.010*i,.09),hc+V((.055+.003*i)*x,-.012-.012*i,.075),hc+V((.066+.002*i)*x,.002-.013*i,.05)],10));m.add(tube(P,.0022*np.sin(np.linspace(.35,3.0,10)),5,flat=.5),'paint','head')
P=onF(spline([hc+V(0,.056,.1),hc+V(0,.040,.11),hc+V(0,.026,.11)],8));m.add(tube(P,.0036*np.sin(np.linspace(.2,3.0,8)),6,flat=.5),'paint','head')
# ---- hair: swept white cap, wing pins, long braid with a steel weight, face locks
knot=hc+V(0,.060,-.098)
def on_head(P,o):
    for _ in range(3): P=P-(hs(P)-o)[:,None]*nrm(grad(hs,P))
    return P
def cap(p):
    q=p-hc;x=np.abs(q[:,0]);d=hs(p)-.0115-.0022*np.sin(np.arctan2(q[:,0],q[:,1]+.03)*50+6*q[:,2]/.1);return smax(smax(d,(q[:,2]-.022)*.9-(q[:,1]-.02)*1.0,.006),-(q[:,1]+.080),.006)
m.sdf(cap,hc+V(-.1,-.09,-.13),hc+V(.1,.14,.11),.0038,'hair','head',tris=8000)
cl=[]
for i in range(135):
    a=rng.uniform(-1,1)*2.6;h0=.066-.05*abs(a/2.6)**1.4+rng.normal()*.004;s0=hc+V(math.sin(a)*.09,h0 if abs(a)<1.5 else -.07+rng.uniform(0,.05),math.cos(a)*.1)
    P=spline([s0,s0*.45+knot*.55+V(math.sin(a)*.04,.05,0),knot],11);P=on_head(P,np.interp(np.linspace(0,1,11),[0,.3,1],[.006,.012,.014+.005*rng.random()]));P[-1]=knot+rng.normal(size=3)*.008
    cl.append(tube(P,.0054*np.array([.3,.7,.95,1,1,1,1,.95,.9,.8,.7])*rng.uniform(.7,1.3),5,flat=.55,up=P[4]-hc))
m.add(merge(cl),'hair','head')
bp=[knot,knot+V(0,-.03,-.045),knot+V(0,-.14,-.07),knot+V(0,-.27,-.075),knot+V(0,-.40,-.07),knot+V(0,-.53,-.065),knot+V(0,-.66,-.06)];hb=m.chain('braid','head',bp,kind='hair',stiff=.035)
P=spline(bp,150);t=np.linspace(0,1,150);T=nrm(np.gradient(P,axis=0));X=V(1,0,0);Y=nrm(np.cross(T,X));g=[]
for s_ in range(3):
    f=t*2*np.pi*8.5+s_*2.094;rr=.023*(1-.45*t);Q=P+X*(np.sin(f)*rr)[:,None]+Y*(np.sin(2*f)*rr*.52)[:,None]
    for k in range(4):
        o=rng.normal(size=3)*.0032;g.append(tube(Q+o,(.0098 if k==0 else .0062)*(1-.42*t),6,flat=.75))
m.add(merge(g),'hair',hb,k=.035)
for f0 in(.035,.93):
    k=int(f0*149);m.add(rope([P[k]+(X*math.cos(a)+Y[k]*math.sin(a))*(.026-.008*f0) for a in np.linspace(0,6.283,26)],.0055,3,8,6),'cloth_teal',hb)
e=P[-1]
if True:
    a=np.linspace(0,1,16);g=tube(np.stack([e[0]+0*a,e[1]+.01-.17*a,e[2]+0*a],1),.018*np.sin(.5+2.62*a)+.0004,4,flat=.35)
m.add(g,'steel',hb[-1]);m.add(tube([e+V(math.cos(a)*.014,.012+math.sin(a)*.014,0) for a in np.linspace(0,6.283,18)],.003,6,cap=False),'gold',hb[-1])
for x in(1,-1):   # silver swallow wings behind the ears
    r0=hc+V(.074*x,.040,-.018);g=[]
    for i in range(6):
        L=.125-.013*i;up=nrm(V(.32*x,.62-.24*i,-.95+.06*i));sd=nrm(np.cross(up,V(x,.0,.2)))
        S=lambda u,v,up=up,sd=sd,L=L,i=i:r0+V(.003*x,0,0)*i+up*(v*L)[...,None]+sd*((u-.5)*.021*np.sin(np.clip(v*2.75+.35,0,3.14)))[...,None]+V(x,0,0)*(.012*np.sin(v*2.2)-.0025*np.cos((u-.5)*3))[...,None]
        g.append(shell(S,7,11,.0022,.0008,ref=hc))
    m.add(merge(g),'steel','head');m.add(dome(r0+V(.010*x,0,0),V(x,0,0),.013,.7,14,4),'jade','head');m.add(tube([r0+V(.011*x,math.cos(a)*.016,math.sin(a)*.016) for a in np.linspace(0,6.283,20)],.0027,6,cap=False),'gold','head')
    p0=hc+V(.052*x,.070,.064);lp=[p0,p0+V(.026*x,-.05,.030),p0+V(.030*x,-.13,.026),p0+V(.022*x,-.225,.018)];lb=m.chain('lock'+('L' if x>0 else 'R'),'head',lp,kind='hair',stiff=.10);cl=[]
    for i in range(12):
        t=np.linspace(0,1,12);Q=spline(lp,12)+rng.normal(size=(1,3))*.007*(.4+t[:,None]);Q[:,1]+=rng.uniform(0,.06)*t;cl.append(tube(Q,.0044*(1-t**2)+.0003,5,flat=.5))
    m.add(merge(cl),'hair',lb,k=.02)
for i in range(13):
    x=(i-6)*.0085+rng.normal()*.002;p0=hc+V(x,.086,.066);m.add(tube(spline([p0,p0+V(x*.4,-.016,.038),p0+V(x*.8,-.040-.012*rng.random(),.050),p0+V(x*1.1,-.058-.02*rng.random(),.046)],10),.0042*(1-np.linspace(0,1,10)**2)+.0002,5,flat=.5),'hair','head')
# ---- slim torso, jacket with wrapped folds
def body(p):
    q=p/np.array([W,1,1]);d=un(.055,ell(q,(0,.975,-.008),(.156,.115,.118)),ell(q,(0,1.13,.004),(.106,.14,.082)),ell(q,(0,1.32,-.008),(.140,.165,.104)),rc(q,(-.138,1.447,-.018),(.138,1.447,-.018),.050))
    ax=np.stack([np.abs(q[:,0]),q[:,1],q[:,2]],1);d=smin(d,ell(ax,(.052,1.335,.058),(.070,.062,.050)),.045);d=smin(d,rc(q,(0,1.45,-.02),(0,1.6,-.012),.056,.049),.045);return d*.93
t0=lambda p:body(p)-.010
def fold(p):
    a=np.arctan2(p[:,0],p[:,2]);y=p[:,1];return .0034*np.sin(y*66+3.0*a+2.2*np.sin(y*17+a*2))*ss(1.36,1.16,y)*ss(.95,1.05,y)+.0028*np.sin(a*9+y*24)*ss(1.22,1.08,y)+.002*wob(p,34,3)
def arm(p):
    h,a,L=limb_uv(p,ua,el);d=smin(rc(p,ua-D45*.02,el,.056,.046),rc(p,el,wr-D45*.115,.046,.040),.02);s=h/L
    return d-.0042*np.sin(s*27+2.0*np.sin(a*2)+a)*ss(.2,1.0,s)-.0028*np.sin(a*4+s*9+1.5*np.sin(s*11))+.002*wob(p,46,5)
def robe(p):
    ax=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);return smin(t0(p)-.007-fold(p),arm(ax),.035)
m.sdf(cut(robe,(V(0,.985,0),V(0,-1,0)),(V(0,1.555,0),V(0,1,0))),(-.52,.97,-.18),(.52,1.57,.18),.0068,'cloth_dark',SHO+['foarm.L','foarm.R'],tris=30000,k=.024)
# tall collar, crossing lapel with silver knots
for i,(y,o,mt) in enumerate(((1.548,.013,'cloth_teal'),(1.570,.018,'trim'),(1.540,.018,'cloth_dark'))):
    P,D=surf_loop(t0,(0,y,-.014),(0,1,0),(0,0,1),60,0,360,off=o,tilt=lambda a:.012*np.cos(a));m.add(band(P,D,.050 if i==0 else (.012 if i==1 else .030),.005,7,closed=True),mt,['neck','chest'],mask=float(i==1))
def onT(P,o):
    P=np.asarray(P,float);z=np.full(len(P),.3)
    for _ in range(50): z=z-np.clip(t0(np.stack([P[:,0],P[:,1],z],1))-o,-.02,.02)*.8
    Q=P.copy();Q[:,2]=z;return Q
P=onT(spline([V(.012,1.545,0),V(-.035,1.47,0),V(-.085,1.36,0),V(-.105,1.22,0),V(-.085,1.08,0)],60),.013);N=nrm(grad(t0,P));m.add(band(P,N,.032,.0055,7),'trim',TOR,mask=1);m.add(band(P+N*.002+V(.016,0,0),N,.010,.0055,3),'cloth_teal',TOR)
for k in range(6,58,10):
    c=P[k]+N[k]*.008;m.add(rope([c+V(math.cos(a)*.022,math.sin(a*2)*.007,.002*math.cos(a)) for a in np.linspace(0,6.283,30)],.0032,2,8,5),'steel',TOR);m.add(dome(c,N[k],.0062,.9,10,4),'jade',TOR)
# ---- feather-scale bodice under the bust to the waist
bS=ray_surface(t0,1.30,1.085,.014,72,10)
lamellar(m,lambda u,v:bS(-178+356*u,v),7,34,'scale','cord',lambda v:m.auto(v,['hips','spine','chest']),.0034,ref=V(0,1.19,0),bead=False)
P,D=surf_loop(t0,(0,1.302,0),(0,1,0),(0,0,-1),90,off=.018,tilt=lambda a:-.018*np.abs(np.sin(a)));m.add(band(P,D,.022,.005,5,closed=True),'trim',['chest','spine'],mask=1)
for a in range(0,90,5): m.add(dome(P[a]+D[a]*.005,D[a],.0036,.8,6,2),'gold',['chest','spine'])
# sash, knot, buckle
for i,(y,w,o) in enumerate(((1.095,.042,.020),(1.068,.044,.025),(1.040,.042,.021))):
    P,D=surf_loop(t0,(0,y,0),(0,1,0),(0,0,-1),84,off=o,tilt=lambda a,i=i:.008*np.sin(a*2+i*2));P=P+D*(.002*np.sin(np.linspace(0,60,84)))[:,None];m.add(band(P,D,w,.0055,9,closed=True),'cloth_teal',['hips','spine'])
P,D=surf_loop(t0,(0,1.066,0),(0,1,0),(0,0,-1),84,off=.032);m.add(band(P,D,.020,.004,5,closed=True),'leather','spine');bz=P[42][2]
for a in range(0,84,6): m.add(dome(P[a]+D[a]*.003,D[a],.0042,.7,7,2),'gold','spine')
for x in(1,-1):   # wing buckle
    for i in range(4):
        L=.060-.009*i;S=lambda u,v,i=i,L=L:np.stack([x*(.010+L*v),1.066+(.012-.013*i)*v*1.6+(u-.5)*.013*np.sin(np.clip(v*2.6+.5,0,3.14)),bz+.010-.016*v**2+.0015*i],-1);m.add(shell(S,6,9,.0026,.001,ref=(0,1.066,0)),'gold','spine')
m.add(dome(V(0,1.066,bz+.008),V(0,0,1),.0145,.8,16,5),'jade','spine')
# two crossed scabbards at the small of the back
for x in(1,-1):
    a_,b_=V(.17*x,1.17,-.155),V(-.20*x,.93,-.185);Q=np.linspace(0,1,24)[:,None]*(b_-a_)+a_+np.stack([0*np.linspace(0,1,24),-.035*np.sin(np.linspace(0,3.14,24)),-.012*x+0*np.linspace(0,1,24)],1)
    m.add(tube(Q,.0195*np.concatenate([np.full(21,1.),[.95,.8,.45]]),12,flat=.5,up=V(0,0,1)),'leather','spine')
    for k in(1,8,15,21): m.add(tube(Q[k:k+2],.0222,12,flat=.55,up=V(0,0,1)),'gold','spine')
# ---- skirt: short feathered hip guards, split swallow-tail coat
def tail(sg,off,v1,wd,c0=138):
    def S(u,v):
        vv=v*v1+.03*np.sin(u*5)*ss(.7,1,v)*v1;hw=wd*(1-.80*np.maximum(v,0)**1.9)+1.5;a=np.radians(c0+18*v+(u-.5)*2*hw)*sg;f=(.004+.016*vv)*(np.sin(a*8.5+.8*np.sin(vv*4))+.35*np.sin(a*19+1))
        r=rad(a,vv,off+f);return np.stack([np.sin(a)*r,TOP-LN*vv,np.cos(a)*r],-1)
    return S
def cloth(S,nu,nv,out,inn,ref=(0,.8,0),th=.0034,edge=True):
    g=shell(S,nu,nv,th,ref=ref);n=nu*nv;m.add((g[0][:n],[f for f in g[1] if max(f)<n],g[2][:n]),out,SKW(g[0][:n]));m.add((g[0][n:],[tuple(i-n for i in f) for f in g[1] if min(f)>=n],g[2][n:]),inn,SKW(g[0][n:]))
    if edge:
        for T,a,b in((lambda u,v:S(u*.05,v),4,nv),(lambda u,v:S(.95+.05*u,v),4,nv),(lambda u,v:S(u,.955+.045*v),nu,4)):
            H=shell(T,a,b,th*1.75,.0008,ref=ref);m.add(H,'trim',SKW(H[0]),mask=1)
for sg in(1,-1):
    cloth(tail(sg,.020,.96,40),40,34,'cloth_dark','cloth_light');cloth(tail(sg,.033,.62,33),32,22,'cloth_teal','cloth_light')
    F=lambda u,v,sg=sg:(lambda a,vv,r:np.stack([np.sin(a)*r,TOP-LN*vv,np.cos(a)*r],-1))(np.radians(24+12*v+(u-.5)*2*(24*(1-.72*v**2)+1))*sg,v*.56,rad(np.radians(24+12*v+(u-.5)*2*(24*(1-.72*v**2)+1))*sg,v*.56,.018+.006*np.sin(u*13+v*3)*v))
    cloth(F,20,20,'cloth_dark','cloth_light')
    H=lambda u,v,sg=sg:(lambda a,r:np.stack([np.sin(a)*r,TOP-.035-.24*v,np.cos(a)*r],-1))(np.radians(46+76*u)*sg,rad(np.radians(46+76*u)*sg,v*.27+.03,.040))
    lamellar(m,H,5,10,'scale','cord',SKW,.0042,ref=V(0,.95,0),bead=False)
    T=lambda u,v,H=H:H(u,v*.10-.06);g=shell(T,24,4,.006,.001,ref=(0,.95,0));m.add(g,'trim',SKW(g[0]),mask=1)
# waist ribbons from the bow at the back
for k,(x,l) in enumerate(((.045,.80),(-.05,.66))):
    pts=[V(x*.4,1.06,-.150),V(x*1.2,1.00,-.205)]+[V(x*(1.4+.5*f),1.00-l*f,-.215) for f in(.25,.5,.75,1)];bs=m.chain(f'bow{k}','hips',pts,kind='scarf',stiff=.015);SP=spline(pts,64)
    sp=lambda v,SP=SP:np.stack([np.interp(np.clip(v,0,1)*63,np.arange(64),SP[:,c]) for c in range(3)],-1)
    S=lambda u,v,sp=sp:sp(v)+np.stack([(u-.5)*(.040+.030*v),-.05*np.abs(u-.5)*-2*(v>.97),.007*np.sin(u*11+v*6)],-1);m.add(shell(S,9,34,.0028,ref=(x,.9,0)),'cloth_light',bs,k=.03);m.add(shell(lambda u,v,S=S:S(u,.88+.08*v),9,5,.0042,ref=(x,.9,0)),'cloth_teal',bs,k=.03)
    m.add(tube(spline([V(0,1.066,-.150),V(.055*np.sign(x),1.105,-.170),V(.085*np.sign(x),1.07,-.175),V(.045*np.sign(x),1.045,-.168),V(0,1.066,-.158)],26),.0165,10,flat=.45,up=V(0,0,1)),'cloth_light','hips')
m.add(dome(V(0,1.066,-.165),V(0,0,-1),.022,.8,14,5),'cloth_light','hips')
# ---- feathered mantle over both shoulders, longer on the left
def mant(rows,cols,a0,a1,l0,sgn):
    g=[]
    for r in range(rows):
        for c in range(cols):
            f=(c+.5*(r%2)+.25)/cols;a=math.radians(lerp(a0,a1,f))*sgn;D0=V(math.sin(a),0,math.cos(a));Rs=.088+.024*r;yy=1.540-.014*r-.0052*r*r
            base_=V(0,yy,-.014)+D0*V(1.16,1,.92)*Rs;dn=nrm(D0*V(1.15,0,.85)*(1.0-.12*r)+V(0,-.42-.17*r,0));sd=nrm(np.cross(dn,V(0,1,0)));no=nrm(np.cross(sd,dn));no=no if no[1]>0 else -no;L=l0*(1+.10*r)*(1+.06*math.sin(c*2.3+r));wd=.040+.004*r
            def S(u,v,b=base_,dn=dn,sd=sd,no=no,L=L,wd=wd):
                w_=wd*np.sin(np.clip(.55+v*2.55,0,3.12))**.8;return b+dn*(v*L)[...,None]+sd*((u-.5)*w_)[...,None]+no*(.010+.006*np.cos((u-.5)*3.0)-.030*v**2+.003*np.exp(-((u-.5)/.07)**2))[...,None]
            g.append(shell(S,7,8,.0024,.0007,ref=V(0,1.40,0)))
    return merge(g)
def over(g,rows,cols):   # lift the feathers clear of the shoulder they lie on
    v=g[0].copy();lay=np.repeat(np.arange(rows*cols)//cols,112);lay=.004*(rows-1-lay)[:len(v)]
    for _ in range(8):
        d=robe(v);v=v+nrm(grad(robe,v)*V(1,1.3,1))*(np.clip(.012+lay-d,0,.02))[:,None]
    return v,g[1],g[2]
m.add(over(mant(6,13,12,172,.088,1),6,13),'feather',['chest','clav.L','uparm.L'],k=.05);m.add(over(mant(4,13,12,172,.078,-1),4,13),'feather',['chest','clav.R','uparm.R'],k=.05)
P,D=surf_loop(t0,(0,1.525,-.014),(0,1,0),(0,0,1),60,off=.024,tilt=lambda a:.010*np.cos(a));m.add(rope(P,.0095,3,14,7),'cloth_teal','chest')
c=V(0,1.512,P[0][2]+.006)+V(0,-.012,0)
m.add(dome(c,V(0,.2,1),.017,.7,16,5),'jade','chest');m.add(tube([c+V(math.cos(a)*.020,math.sin(a)*.020,.002) for a in np.linspace(0,6.283,24)],.0034,6,cap=False),'gold','chest')
for x in(1,-1): m.add(rope(spline([c,c+V(.02*x,-.03,.006),c+V(.012*x,-.075,.004)],20),.0032,2,5,5),'cloth_teal','chest');m.add(merge([tube([c+V(.012*x,-.075,.004),c+V(.012*x+math.cos(a)*.007,-.10,.004+math.sin(a)*.006),c+V(.012*x+math.cos(a)*.009,-.15,.004+math.sin(a)*.008)],[.002,.0024,.0008],4) for a in np.linspace(0,6.283,12)]),'cloth_light','chest')
# ---- arms (left built, then mirrored)
st=len(m.parts);HA=lambda x,y,z:wr+AR@V(x,y,z)
m.sdf(cut(hand_sdf(j,.96,.0010),(wr-D45*.03,-D45)),wr+V(-.06,-.14,-.07),wr+V(.13,.06,.08),.0032,'leather',['hand.L'],tris=6500)
def brac(p):
    h,a,L=limb_uv(p,el,wr);s=h/L;d=rc(p,el+D45*.085,wr-D45*.012,.041,.031);return smax(d-.0012*np.sin(a*3+s*4)-.0022*np.exp(-((s-.33)/.02)**2)-.0026*np.exp(-((s-.95)/.03)**2),np.maximum((.26-s)*L,(s-.99)*L),.004)
m.sdf(brac,np.minimum(el,wr)-.07,np.maximum(el,wr)+.07,.0042,'leather','foarm.L',tris=4000);fr=lambda t,g:lerp(.046,.036,(t-.3)/.7)
for i in range(6):   # overlapping feather plates along the forearm
    limb_shell(m,el,wr,.24+.115*i,.44+.115*i,-58+3*i,58-3*i,lambda t,g,i=i:fr(t,g)+.0035+.028*(t-(.24+.115*i))+.0025*np.cos(g*2),'feather' if i%2 else 'steel','foarm.L',14,5,.0030,.0018,face=BK)
for t in(.30,.58,.90):
    P=[el+(wr-el)*t+(fr(np.array(t),0)+.0015)*(AR@V(0,math.cos(a),math.sin(a))) for a in np.linspace(0,6.283,30)];N=nrm(np.array(P)-(el+(wr-el)*t));m.add(band(P,N,.010,.004,3,closed=True),'cloth_teal','foarm.L');m.add(dome(P[15]+N[15]*.004,N[15],.0046,.7,8,2),'gold','foarm.L')
m.add(shell(lambda u,v:np.stack([.010+.066*v,.018+.004*np.cos((u-.5)*3),(u-.5)*(.062+.010*v)*(1-.35*v**3)],-1)@AR.T+wr,9,8,.0032,.0018,ref=wr),'steel','hand.L')
for z in(.033,.011,-.011,-.031): m.add(dome(HA(.092,.011,z),BK*.8+D45*.6,.0078,.8,8,3),'steel','hand.L')
P=[ua+D45*.235+(AR@V(0,math.cos(a),math.sin(a)))*.0555 for a in np.linspace(0,6.283,34)];m.add(band(P,nrm(np.array(P)-(ua+D45*.235)),.026,.004,5,closed=True),'trim','uparm.L',mask=1)
# ---- legs
def leg(p):
    h,a,L=limb_uv(p,th,kn_);s=h/L;d=smin(rc(p,th+V(-.004,.02,0),kn_,.086,.058),rc(p,kn_,kn_+(an-kn_)*.32,.060,.056),.03);y=p[:,1];return d-.0042*np.sin(a*5+y*24+1.6*np.sin(y*15))*ss(.98,.8,y)-.0045*np.sin(y*92+a*1.4+np.sin(a*3))*ss(.60,.46,y)
m.sdf(cut(leg,(V(0,1.03,0),V(0,1,0)),(V(-.004,.9,0),V(-1,0,0))),(-.02,.30,-.13),(.21,1.05,.13),.0078,'cloth_mid',['hips','thigh.L','shin.L'],tris=11000,k=.03)
def boot(p):
    d=smin(rc(p,kn_+(an-kn_)*.02,kn_+(an-kn_)*.55,.058,.050),rc(p,kn_+(an-kn_)*.55,an,.050,.037),.03);f=un(.03,rc(p,an+V(0,-.035,-.03),to+V(0,.010,-.03),.037,.031),rc(p,to+V(0,.006,-.03),to+V(.002,-.004,.074),.031,.016),ell(p,an+V(0,-.04,-.032),(.034,.045,.040)));d=smin(d,f,.03)
    y=p[:,1];a=np.arctan2(p[:,0]-an[0],p[:,2]-an[2]);d=d-.0026*np.sin(y*120+a*1.5)*ss(.22,.12,y)*ss(.07,.1,y);return smax(d,-(y-.012),.006)
m.sdf(cut(boot,(V(0,.545,-.03),V(0,1,-.35))),(.02,0,-.12),(.21,.60,.22),.0055,'leather',['shin.L','foot.L','toe.L'],tris=8500,k=.02)
sole=[(math.cos(a),math.sin(a)) for a in np.linspace(0,6.283,40,endpoint=False)];cx=an[0]+.004
ctr=np.array([[cx+x*(.037 if z>0 else .031)*(1-.12*z),0,.055+z*.135] for x,z in sole]);v=np.concatenate([ctr,ctr+V(0,.020,0)]);m.add((v,[(i,(i+1)%40,40+(i+1)%40,40+i)[::-1] for i in range(40)]+[tuple(range(40)),tuple(range(40,80))[::-1]]),'lacquer',['foot.L','toe.L'])
sh=lambda y:kn_+(an-kn_)*((kn_[1]-y)/(kn_[1]-an[1]))
for i in range(5): limb_shell(m,kn_,an,.02+.145*i,.24+.145*i,-52+4*i,52-4*i,lambda t,g,i=i:lerp(.066,.046,t)+.003+.030*(t-(.02+.145*i))+.006*np.cos(g*2),'feather' if i%2 else 'steel','shin.L',14,6,.0032,.002,face=V(0,0,1))
limb_shell(m,kn_,an,-.17,.10,-58,58,lambda t,g:.071-.30*t**2+.012*np.cos(g),'steel','shin.L',16,9,.0040,.0025,face=V(0,0,1));m.add(dome(kn_+V(0,.012,.083),V(0,0,1),.012,.7,12,4),'jade','shin.L')
for y in(.47,.33,.18):
    P,D=surf_loop(boot,sh(y),(0,1,0),(0,0,-1),40,off=.004,rmax=.12);m.add(band(P,D,.014,.004,5,closed=True),'cloth_teal','shin.L');m.add(dome(P[10]+D[10]*.004,D[10],.007,.7,10,3),'gold','shin.L')
for t in(.2,.55):
    P,D=surf_loop(boot,an+(to-an)*t+V(0,-.005,.01),(0,.25,1),(0,-1,0),40,off=.003,rmax=.12);m.add(band(P,D,.013,.004,5,closed=True),'cloth_teal','foot.L')
g=ell;a_=th+(kn_-th)*.45;P,D=surf_loop(leg,a_,(0,1,0),(0,0,-1),44,off=.003,rmax=.16);m.add(band(P,D,.020,.004,5,closed=True),'leather','thigh.L')
for i in(20,24,28): m.add(tube([P[i]+D[i]*.008+V(0,.05,0),P[i]+D[i]*.010,P[i]+D[i]*.008-V(0,.05,0)],[.003,.0085,.0008],6,flat=.3,up=D[i]),'steel','thigh.L')
m.mirror(st)
# ribbons streaming from both wrists
for S_,x in(('L',1),('R',-1)):
    f=V(x,1,1);b0=(el+(wr-el)*.86+BK*.036)*f
    for k,(l,dx) in enumerate(((.46,0),(.34,.02))):
        d_=nrm(V(.35,-1,-.25-.3*k)*f);pts=[b0+d_*l*q for q in np.linspace(0,1,5)];bs=m.chain(f'rib{S_}{k}','foarm.'+S_,pts,kind='scarf',stiff=.012);A0,Bn=pts[0],d_
        S=lambda u,v,A0=A0,Bn=Bn,l=l:A0+Bn*(v*l)[...,None]+np.stack([.006*np.sin(v*9+u*3),0*u,(u-.5)*(.026+.018*v)],-1);m.add(shell(S,7,26,.0024,ref=(0,1.2,0)),'cloth_light' if k else 'cloth_teal',bs,k=.03)
for p in m.parts: p['v']=p['v']*SC
for n,(a,b,c) in list(m.bones.items()): m.bones[n]=(a,b*SC,c*SC)
for c in m.chains: c['tip']=[q*SC for q in c['tip']]
for i,p in enumerate(m.parts):
    if not np.isfinite(p['v']).all(): print('Error NaN part',i,p['mat'])
print('tris',m.tris());export(m,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/swallow.glb'))
