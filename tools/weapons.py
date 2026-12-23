import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/models/')
def blade(ys,xb,xe,th,mid=.5,double=False):
    n=len(ys);xm=lerp(xb,xe,mid);prof=[(xe,0*th),(lerp(xm,xe,.72),th*.42),(xm,th),(lerp(xm,xb,.8),th*(.4 if double else .95)),(xb,0*th if double else th*.55)]
    pts=[(x,z) for x,z in prof]+[(x,-z) for x,z in prof[::-1][(1 if double else 0):-1]];k=len(pts)
    v=np.concatenate([np.stack([x,ys,z],1) for x,z in pts]);F=[tuple(q) for q in gridfaces(k,n,True)]+[tuple(np.arange(k)*n),tuple(np.arange(k)*n+n-1)[::-1]]
    c=v.mean(0);f=F[0];nn=np.cross(v[f[1]]-v[f[0]],v[f[2]]-v[f[0]])
    if (v[f[0]]-V(0,v[f[0]][1],0))@nn<0:F=[q[::-1] for q in F]
    return v,F,np.stack([v[:,0],v[:,1]],1)
# ---- jian
m=Model('Jian');y=np.concatenate([np.linspace(.085,.80,40),np.linspace(.81,.895,12)]);t=np.clip((y-.80)/.095,0,1);w=(.0195-.005*(y-.085)/.7)*np.sqrt(np.maximum(1-t**1.7,.0004))
m.add(blade(y,-w,w,.0046*(1-.6*t),double=True),'blade','r')
def guard(p):
    q=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);d=un(.008,ell(q,(0,.068,0),(.030,.020,.016)),rc(q,(0,.066,0),(.052,.078,0),.0115,.0075),ell(q,(.056,.082,0),(.011,.012,.0105)));return d-.0014*np.sin(q[:,0]*420)*np.exp(-((q[:,1]-.068)/.012)**2)
v,q=sdf_mesh(guard,(-.08,.04,-.025),(.08,.105,.025),.0024);m.add((v,q),'gold','r');m.add(dome(V(0,.068,.013),V(0,0,1),.008,.8,14,4),'jade','r');m.add(dome(V(0,.068,-.013),V(0,0,-1),.008,.8,14,4),'jade','r')
m.add(tube([V(0,-.085,0),V(0,-.03,0),V(0,.02,0),V(0,.055,0)],[.0125,.0145,.0135,.0125],14,flat=.8),'lacquer','r')
for s in(1,-1):
    a=np.linspace(0,6.283*7,150)*s;m.add(tube(np.stack([np.cos(a)*.0150,np.linspace(-.08,.052,150),np.sin(a)*.0135],1),.0026,5),'cloth_red','r')
v,q=sdf_mesh(lambda p:un(.006,ell(p,(0,-.105,0),(.020,.017,.015)),rc(p,(0,-.09,0),(0,-.083,0),.015)),(-.03,-.13,-.025),(.03,-.07,.025),.0024);m.add((v,q),'gold','r')
c=[V(0,-.12,0),V(.012,-.17,.0),V(.0,-.22,.004)];m.add(rope(spline(c,30),.0036,3,7,5),'cloth_red','r');m.add(dome(c[2]+V(0,-.004,0),V(0,1,0),.010,1,12,4),'jade','r')
m.add(merge([tube([c[2],c[2]+V(math.cos(a)*r,-.03,math.sin(a)*r),c[2]+V(math.cos(a)*r*1.2,-.17,math.sin(a)*r*1.2)],[.002,.0024,.0008],4) for a in np.linspace(0,6.283,16) for r in(.005,.011)]),'cloth_red','r')
export(m,A+'jian.glb',ao_dist=.05,skinned=False);print('jian',m.tris())
# ---- swallow saber (a pair is carried): curved, forked back, winged knuckle guard
m=Model('Yan');y=np.linspace(.070,.760,80);t=(y-.070)/.690;bow=-.060*t**2.1+.012*np.sin(t*3.14)
xe=bow+.0165+.0125*np.sin(np.clip((t-.25)/.75,0,1)*2.6)-.041*np.clip((t-.80)/.20,0,1)**2.0;xb=bow-.0150-.013*np.exp(-((t-.735)/.030)**2)+.007*np.exp(-((t-.785)/.022)**2);xb=np.minimum(xb,xe-.0018)
m.add(blade(y,xb,xe,.0050*(1-.50*t),mid=.38),'blade','r')
for z in(1,-1):
    P=np.stack([lerp(xb,xe,.30),y,z*.0050*(1-.50*t)],1)[3:58];m.add(tube(P,.0013,5,flat=.6),'gold','r')
    for i in range(5):  # feathers inlaid along the fuller
        k=8+i*9;c=np.array([lerp(xb[k],xe[k],.55),y[k],z*.0047*(1-.50*t[k])]);m.add(tube([c+V(-.007,-.010,0),c+V(0,.004,0),c+V(.006,.020,0)],[.0004,.0018,.0003],5,flat=.5),'glow','r')
def g3(p):
    d=un(.006,ell(p,(0,.058,0),(.027,.016,.014)),rc(p,(0,.058,0),(-.050,.078,0),.0085,.0040),rc(p,(0,.056,0),(.046,.040,0),.0090,.0062),rc(p,(.046,.040,0),(.050,-.030,0),.0062,.0050),rc(p,(.050,-.030,0),(.026,-.086,0),.0050,.0045));return d-.0010*np.sin(p[:,0]*380+p[:,1]*200)*np.exp(-((p[:,1]-.058)/.012)**2)
v,q=sdf_mesh(g3,(-.07,-.11,-.022),(.075,.10,.022),.0023);m.add((v,q),'gold','r')
for z in(1,-1): m.add(dome(V(0,.058,.0125*z),V(0,0,z),.0078,.8,14,4),'jade','r')
for i in range(4): m.add(tube([V(.050,.030-.018*i,0),V(.064-.002*i,.034-.018*i,0),V(.078-.004*i,.046-.018*i,0)],[.0042,.0032,.0004],6,flat=.5),'steel','r')
m.add(tube([V(0,-.082,0),V(0,-.03,0),V(0,.02,0),V(0,.050,0)],[.0118,.0136,.0128,.0120],14,flat=.8),'leather','r')
for s in(1,-1): a=np.linspace(0,6.283*8,160)*s;m.add(tube(np.stack([np.cos(a)*.0142,np.linspace(-.078,.046,160),np.sin(a)*.0124],1),.0023,5),'cloth_teal','r')
m.add(tube([V(math.cos(a)*.017,-.103+math.sin(a)*.017,0) for a in np.linspace(0,6.283,26)],.0046,8,cap=False),'gold','r')
c=[V(0,-.120,0),V(-.010,-.165,.0),V(.004,-.205,.004)];m.add(rope(spline(c,26),.0030,3,6,5),'cloth_teal','r');m.add(dome(c[2]+V(0,-.004,0),V(0,1,0),.008,1,12,4),'jade','r')
m.add(merge([tube([c[2],c[2]+V(math.cos(a)*r,-.025,math.sin(a)*r),c[2]+V(math.cos(a)*r*1.2,-.13,math.sin(a)*r*1.2)],[.0018,.0021,.0007],4) for a in np.linspace(0,6.283,14) for r in(.004,.009)]),'cloth_light','r')
export(m,A+'yan.glb',ao_dist=.05,skinned=False);print('yan',m.tris())
# ---- nine-ring great dao
m=Model('Dao');y=np.linspace(.17,1.27,90);t=(y-.17)/1.10
xb=-.030-.012*np.sin(t*3)-.018*np.clip((t-.80)/.05,0,1)*(t<.93)+.075*np.clip((t-.90)/.10,0,1)**1.5;xe=.045+.088*t**1.5-.02*np.sin(t*3.14)-.125*np.clip((t-.84)/.16,0,1)**2.2
nt=rng.normal(size=90)*.0012;xe=xe+nt-.007*np.exp(-((t-.44)/.008)**2)-.006*np.exp(-((t-.63)/.007)**2);xb=np.minimum(xb,xe-.004)
m.add(blade(y,xb,xe,.0115*(1-.45*t),mid=.45),'blade','r')
for z in(1,-1):
    P=np.stack([lerp(xb,xe,.24),y,z*.0118*(1-.45*t)+0*y],1)[4:74];m.add(tube(P,.0032,6,flat=.6),'gold','r')
    for i in range(7):  # ember runes
        yy=.32+i*.105;k=int((yy-.17)/1.10*89);c=V(lerp(xb[k],xe[k],.46),yy,z*(.0117*(1-.45*t[k])));r=np.random.default_rng(i+3);pts=[c+V(a,b,0) for a,b in((-.016,.026),(.013,.018),(-.010,.0),(.016,-.010),(-.004,-.028))]
        m.add(tube([p+V(r.uniform(-.004,.004),0,0) for p in pts],.0021,4,flat=.6),'glow','r');m.add(tube([c+V(-.014,-.016,0),c+V(.014,.004,0)],.0018,4),'glow','r')
for i in range(7):
    yy=.36+i*.1;k=int((yy-.17)/1.10*89);c=V(xb[k]-.012,yy,0);m.add(tube([c+V(math.cos(a)*.024,math.sin(a)*.024*.5,math.sin(a)*.024) for a in np.linspace(0,6.283,22)],.0036,7,cap=False),'gold','r')
def g2(p):
    q=np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1);d=un(.015,ell(q,(0,.15,0),(.060,.034,.030)),rc(q,(0,.15,0),(.088,.172,0),.022,.012),ell(q,(.095,.186,0),(.014,.02,.013)));d=smax(d,-ell(q,(.022,.158,.032),(.011,.008,.012)),.004);return d-.0025*np.clip(np.sin(q[:,1]*300+q[:,0]*90),0,1)
v,q=sdf_mesh(g2,(-.13,.10,-.045),(.13,.22,.045),.0042);m.add((v,q),'gold','r')
for z in(1,-1):
    for x in(1,-1): m.add(dome(V(.022*x,.157,.0225*z),V(0,0,z),.0075,.8,10,3),'glow','r')
m.add(tube([V(0,-.34,0),V(0,-.1,0),V(0,.12,0)],[.0165,.0185,.018],14,flat=.85),'leather','r')
for s in(1,-1): a=np.linspace(0,6.283*13,300)*s;m.add(tube(np.stack([np.cos(a)*.0185,np.linspace(-.32,.10,300),np.sin(a)*.0165],1),.0036,5),'cord','r')
m.add(tube([V(math.cos(a)*.038,-.385+math.sin(a)*.038,0) for a in np.linspace(0,6.283,30)],.0095,10,cap=False),'gold','r');m.add(dome(V(0,-.335,0),V(0,-1,0),.024,.8,14,4),'gold','r')
P=spline([V(0,-.42,0),V(.03,-.50,.02),V(.02,-.60,.02),V(.05,-.72,.01)],24);m.add(shell(lambda u,v:np.stack([np.interp(v,np.linspace(0,1,24),P[:,0])+(u-.5)*.05*(1+.5*v),np.interp(v,np.linspace(0,1,24),P[:,1])+.02*np.sin(u*20)*(v>.95),.02+.006*np.sin(u*9+v*8)],-1),8,22,.002),'cloth_red','r')
export(m,A+'dao.glb',ao_dist=.06,skinned=False);print('dao',m.tris())
