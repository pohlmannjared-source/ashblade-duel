"""Everything the fighters share: body, skin, gloves, trousers, boots, jackets and hanging cloth, all fitted to one person."""
from tailor import *
from body import surf_loop,band,skirt_skin,lamellar,limb_shell,cut,D45,BK,AR,Z,ray_surface
from kit import ball,turned,links,onto,crack,patch,even,arclen,at
from people import PEOPLE
FING=('thumba','thumbb','finga','fingb','fingc')
class Look:
    def __init__(s,name,**over):
        s.name=name;s.h=h=Human(**{**PEOPLE[name],**over});s.m=Model(name.title());s.j=j=h.rig(s.m);s.hc=V(0,j['eye'][1]-.005,j['eye'][2]-.0815);s.F=[tuple(c[0] for c in f) for f in h.faces()]
        s.body=field(h.v,s.F,h=.012);hd=[f for f in s.F if h.v[f[0],1]>j['neck'][1]-.06 and abs(h.v[f[0],0])<.14];s.head=field(h.v,hd,s.hc-V(.13,.19,.19),s.hc+V(.13,.17,.17),h=.005);s.R=j['neck']
        n=normals(h.v,s.F);y=h.v[:,1];s.fat=(h.v+n*(.012+.022*ss(.62,.50,y))[:,None],[f for f in s.F if h.v[f[0],1]<1.25 and abs(h.v[f[0],0])<.30]);s.sheets=[]
        s.solids=[(h.v,s.F)];t=s.arm_t(h.v);s.trunk=field(*capped(h.v,[f for f in s.F if t[f[0]]<.16]),h=.012)
    def w(s,*n): return sum((a for k,a in s.h.W.items() if k.split('.')[0] in n),np.zeros(len(s.h.v)))
    def skin(s,names,thr=.35,mat='skin',off=0.,side='',**kw):
        k=s.w(*names)>thr
        if side: k&=(s.h.v[:,0]>0) if side=='.L' else (s.h.v[:,0]<0)
        F=[f for f in s.h.faces() if all(k[c[0]] for c in f)];p=s.h.part(s.m,F,mat,**kw)
        if off: p['v']=p['v']+normals(p['v'],p['F'])*off
        return p
    def face(s,**kw): face(s.m,s.h,**kw)
    def legf(s):
        if not hasattr(s,'lf'): s.lf=field(*capped(*s.fat),h=.012)
        return s.lf
    def eyesF(s): return s.h.faces('helper-l-eye')+s.h.faces('helper-r-eye')
    def arm_t(s,v,r=.085):
        """0 at the shoulder joint, 1 at the wrist. Negative on the trunk"""
        d=s.j['wr']-s.j['ua'];q=np.stack([np.abs(v[:,0]),v[:,1],v[:,2]],1)-s.j['ua'];t=(q@d)/(d@d);k=ss(r,r+.03,np.linalg.norm(q-t[:,None]*d,axis=1));return t*(1-k)-.2*k
    def jacket(s,out,inn=None,ease=.012,sleeve=.022,cuff=.62,hem=.985,collar=None,belt=1.075,let_out=.10,opening=None,frames=36,parts=2,cuffs=None,puff=.012,thick=.0024,solids=None,stiff=6.,bend=.06,belt_w=.032,self_=False,crease=1.0,wide=0.,gravity=9.8):
        h,j=s.h,s.j;collar=j['neck'][1]+.012 if collar is None else collar
        v,F,(nm,W)=cut_from(h,lambda p:(p[:,1]>hem-.02)&(p[:,1]<collar+.03)&(s.arm_t(p)<cuff+.03),parts);v0=v
        n=normals(v,F);t=s.arm_t(v);arm=ss(-.05,.12,t);wd=wide*ss(.40,cuff,t);y=v[:,1];e=ease*(1-arm)+(sleeve+puff*np.sin(np.pi*np.clip((t-.1)/(cuff-.05),0,1)))*arm
        held=ss(cuff-.07,cuff-.01,t)*(0 if wide else 1);e=e+wd;wa=(1-arm)*np.exp(-((y-belt)/belt_w)**4);nk=ss(collar-.03,collar,y)*(1-arm);hm=ss(hem+.02,hem,y)*(1-arm)
        tight=.0055 if cuffs is None else cuffs;e=e*(1-held)+tight*held;e=e*(1-wa)+.009*wa;e=e*(1-nk)+.007*nk
        a=np.arctan2(v[:,0],v[:,2]);e=e+crease*(1-arm)*(1-wa)*(1-nk)*(.0045*np.sin(y*70+3.0*a+2.2*np.sin(y*19+a*2))*ss(collar-.10,1.16,y)+.004*np.sin(a*11+y*26+1.5*np.sin(y*31))*np.exp(-((y-belt)/.10)**2))+crease*arm*(1-held)*.004*np.sin(t*34+2*np.sin(np.arctan2(v[:,2],v[:,1]-1.2)*3))
        v=v+n*e[:,None];v=soften(v,F,1);pin=np.clip(np.maximum.reduce([held,wa,nk,hm*.6]+([.30*ss(.5,.9,t)] if wide else [])),0,1)
        v=drape(v,F,solids or s.solids,pin,frames,let_out,stiff=stiff,bend=bend,self_=self_,gravity=gravity);v=soften(v,F,1,.35);v=keep_out(v,s.body,.003)
        if opening is not None:
            k=opening(v);F=[f for f in F if not all(k[i] for i in f)]
        two_sided(s.m,v,F,out,inn,(nm,W),flat_uv(v,j,F),thick) if out else None;s.cloth=(v,F);return v,F,(nm,W)
    def over(s,h=.012,extra=()):
        """solid of the body with what it wears so far"""
        v,F=s.cloth;t=s.arm_t(v,.11);g=field(*capped(v,[f for f in F if t[f[0]]<.16]),h=h);b=s.trunk;return lambda p:np.minimum(b(p),np.where(b(p)<.05,g(p),9.)-.0)
    def trousers(s,out,ease=.012,top=1.0,end=.40,let_out=.12,puff=.012,frames=32,parts=2,gather=True,thick=.002):
        h,j=s.h,s.j;v,F,(nm,W)=cut_from(h,lambda p:(p[:,1]<top+.02)&(p[:,1]>end-.03)&(np.abs(p[:,0])<.30),parts);n=normals(v,F);y=v[:,1];t=np.clip((top-y)/(top-end),0,1);c=ss(end+.05,end+.01,y) if gather else 0*y
        e=(ease+puff*np.sin(np.pi*t**1.6)*ss(j['th'][1],j['th'][1]-.15,y))*(1-c)+.007*c;v=v+n*e[:,None];x=v[:,0];pin=np.clip(np.maximum(ss(top-.03,top,y),c),0,1)
        v=drape(v,F,s.solids,pin,frames,let_out);v=soften(v,F,1,.35);v=keep_out(v,s.body,.002);s.m.add((v,F,np.stack([v[:,0]+v[:,2]*np.sign(v[:,0]),v[:,1]],1)),out,(nm,W));return v,F
    def boots(s,mat='leather',sole='leather',top=.42,fat=.007,tris=8000):
        j=s.j;to=j['to'];an=j['an'];b=s.body;tip=V(to[0]+.008,.026,to[2]+.078)
        def f(p):
            d=smin(b(p)-fat,rc(p,V(to[0],.036,to[2]-.01),tip,.039,.022),.022);d=smin(d,rc(p,an+V(0,-.02,-.02),V(to[0],.036,to[2]-.02),.040,.040),.03);y=p[:,1];a=np.arctan2(p[:,0]-an[0],p[:,2]-an[2])
            d=d-.0030*np.sin(y*115+a*1.5)*ss(.22,.13,y)*ss(.07,.1,y)-.0016*np.sin(y*60+a*2+2*np.sin(y*21))*ss(.18,.3,y);return smax(d,-(y-.014),.006)
        s.boot=f;s.m.sdf(cut(f,(V(0,top,0),V(0,1,0)),(V(.012,0,0),V(-1,0,0))),(.01,0,-.16),(.28,top+.02,.30),.0056,mat,['shin.L','foot.L','toe.L'],tris=tris,k=.02)
        o=[(math.cos(a),math.sin(a)) for a in np.linspace(0,6.283,44,endpoint=False)];cz=(tip[2]+an[2]-.05)/2;L=(tip[2]-an[2]+.05)/2+.030
        c=np.array([[lerp(an[0],to[0],.5)+x*(.047 if z>-.1 else .037)*(1-.14*max(z,0)),0,cz+z*L] for x,z in o]);v=np.concatenate([c,c*V(1,1,1)+V(0,.022,0)]);s.m.add((v,[(i,(i+1)%44,44+(i+1)%44,44+i)[::-1] for i in range(44)]+[tuple(range(44)),tuple(range(44,88))[::-1]]),sole,['foot.L','toe.L']);return f
    def scalp(s,line,off=.0035,tris=4500):
        """dark skin of the head under the hair. line: height of the hairline over the middle of the head, by angle from the front"""
        hs,hc=s.head,s.hc
        def f(p): q=p-hc;a=np.arctan2(q[:,0],q[:,2]);return smax(hs(p)-off,line(a)+.004-q[:,1],.004)
        s.m.sdf(f,hc+V(-.11,-.12,-.18),hc+V(.11,.16,.13),.0048,'scalp','head',tris=tris)
    def on_head(s,P,o,floor=False):
        for _ in range(4): d=s.head(P)-o;P=P-(np.minimum(d,0) if floor else d)[:,None]*nrm(grad(s.head,P))
        return P
    def swept(s,line,knot,layers=((60,.030,.006),(66,.024,.0105),(44,.017,.015)),seed=5,v1=.62):
        """hair combed from the hairline to one point"""
        hc=s.hc;rg=np.random.default_rng(seed);cl=[]
        for lay,(n,w,o) in enumerate(layers):
            for i in range(n):
                a=((i+.5)/n*2-1)*math.pi*.98+rg.normal()*.05;y=line(np.array(a))+rg.uniform(-.004,.010)+.022*lay*rg.random();st=hc+V(math.sin(a)*.12,y,math.cos(a)*.13);md=st*.42+knot*.58+V(math.sin(a)*.05,.045*max(0,math.cos(a))+.012,0);P=spline([st,st*.8+md*.2,md,knot],14);t=np.linspace(0,1,14)
                P=s.on_head(P,o*np.minimum(1,.25+t*4)+.004*np.sin(t*3.1)*rg.random());P[-3:]=lerp(P[-3:],knot+rg.normal(size=3)*.006,np.array([.35,.7,1])[:,None]);cl.append(lock(P,w*rg.uniform(.8,1.2),nrm(grad(s.head,P)),rg.integers(0,3),.04,taper=.3,v1=v1))
        groom(s.m,cl,'head')
    def out(s,P): return nrm(np.asarray(P)-s.hc+V(0,.03,0))
    def hands(s,mat,side='.L',off=.0014,up=('fotw',)): return s.skin(('hand',)+FING+up,.5,mat,off,side)
    def handfield(s): 
        if not hasattr(s,'hf'): s.hf=field(s.h.v,[f for f in s.F if s.h.v[f[0],0]>s.j['wr'][0]-.05],h=.005,pad=.03)
        return s.hf
    def backplate(s,mat,a=.016,b=.082,w=.060,w1=.078,off=.006,th=.0035,f=V(1,1,1),bone='hand.L'):
        hf=s.handfield();wr=s.j['wr']
        def S(u,v):
            P=np.stack([a+(b-a)*v,.05+0*u,(u-.5)*(w+(w1-w)*v)],-1).reshape(-1,3)@AR.T+wr
            for _ in range(30): P=P-BK*(np.clip(hf(P)-off,-.01,.02)*.8)[:,None]
            return (P*f).reshape(np.shape(u)+(3,))
        s.m.add(shell(S,9,8,th,.002,ref=wr*f),mat,bone)
    def knuckles(s,mat,r=.0095,row=1,h=.7):
        for f in(2,3,4,5): p=s.j[f'f{f}{row}'];s.m.add(dome(p+BK*(.012 if row==1 else .008),BK*.8+D45*.4,r,h,10,4),mat,'hand.L' if row==1 else 'finga.L' if row==2 else 'fingb.L')
    def fingerplates(s,mat,r=.0125,thumb=True):
        """a ring of plate on every finger joint, moving with the finger"""
        j=s.j
        for f in range(2 if not thumb else 1,6):
            for k in(1,2,3):
                if f==1 and k==3: continue
                a,b=j[f'f{f}{k}'],j[f'f{f}{k+1}'];bn=('thumba' if k==1 else 'thumbb') if f==1 else 'fing'+'abc'[k-1];rr=r*(1.12 if f==1 else .86 if f==5 else 1)*(1-.10*k);s.m.add(tube([lerp(a,b,t) for t in(.10,.35,.70,.95)],[rr,rr*1.08,rr*1.04,rr*.90],10,up=BK),mat,bn+'.L')
    def lapels(s,robe,vx,deep,mat,edge=None,w=.044,y1=1.05,slope=.60,over=1,ew=.012):
        t0=s.trunk;nk=s.j['neck'];z=nk[2]
        for x in(over,-over):
            ys=np.linspace(nk[1]-.020,y1,34);xs=np.where(ys>deep,vx(ys)+.006,(ys-deep)*slope+.006)*x;P=np.stack([xs,ys,np.full(34,.32)],1)
            for _ in range(60): P[:,2]-=np.clip(robe(P)-(.006 if x==over else .003),-.01,.02)*.9
            back=[V(0,nk[1]+.012,z-.080),V(.040*x,nk[1]+.012,z-.066),V(.066*x,nk[1]+.006,z-.022),V(.072*x,nk[1]-.004,z+.018)];P=spline(np.concatenate([spline(np.array(back),9),P[2:]])[::3],70);N=nrm(grad(t0,P)*V(1,.4,1));sk=['chest','spine','hips','neck'];s.m.add(band(P,N,w,.0052,9),mat,sk,mask=float(mat=='trim'))
            if edge: s.m.add(band(P+N*.0036,N,ew,.0045,3),edge,sk)
    def shirt(s,mat,vx,deep=1.2,pad=.035):
        v,F,(n,W)=s.jacket(None,None,ease=.004,sleeve=.004,cuff=.10,hem=1.10,belt=1.09,let_out=.02,frames=5,parts=1,puff=0);F=[f for f in F if all(v[i][2]>.0 and abs(v[i][0])<vx(v[i][1])+pad and v[i][1]>deep-.05 for i in f)];s.m.add((v,F,v[:,:2]),mat,(n,W))
    def legs(s,trou,boot,wrap,sole='leather',stud=None,top=.43,ease=.012,puff=.018,end=.40):
        s.trousers(trou,ease=ease,puff=puff,end=end);s.legstart=len(s.m.parts);f=s.boots(boot,sole,top);s.wraps(f,wrap,np.linspace(top-.03,.15,9),w=.030);an,to=s.j['an'],s.j['to']
        for t in(.15,.42,.68): P,D=surf_loop(f,an+(to-an)*t+V(0,.004,.005),(0,.25,1),(0,-1,0),40,off=.003,rmax=.12);s.m.add(band(P,D,.020,.004,5,closed=True),wrap,'foot.L')
        if stud:
            P,D=surf_loop(f,s.shin(top-.01),(0,1,0),(0,0,-1),40,off=.006,rmax=.14);s.m.add(band(P,D,.018,.005,5,closed=True),'leather','shin.L')
            for i in range(0,40,5): s.m.add(dome(P[i]+D[i]*.004,D[i],.0052,.7,8,3),stud,'shin.L')
        return f
    def shin(s,y): k,a=s.j['kn'],s.j['an'];return k+(a-k)*((k[1]-y)/(k[1]-a[1]))
    def wraps(s,f,mat,ys,w=.029,off=.0025,tilt=.013,th=.0034,bone='shin.L'):
        for i,y in enumerate(ys): P,D=surf_loop(f,s.shin(y),(0,1,0),(0,0,-1),40,off=off+.001*(i%2),rmax=.14,tilt=lambda a,i=i:tilt*np.sin(a+i*2.6));s.m.add(band(P,D,w,th,5,closed=True),mat,bone)
    def hang(s,top=1.05,ln=.70,flare=.20,angs=(24,68,112,158,-158,-112,-68,-24),stiff=.10,nj=4,off=.022,name='sk',kind='skirt'):
        s.K=Hang(s,top,ln,flare,angs,stiff,nj,off,name,kind);return s.K
class Hang:
    """cloth hung from the waist, moved in the game by a ring of chains"""
    def __init__(s,L,top,ln,flare,angs,stiff,nj,off,name,kind):
        s.L=L;s.T=top;s.n=ln;s.fl=flare;s.off=off;A=np.arange(-180,181,5.);s.A=A
        P,D=surf_loop(L.trunk,V(0,top,0),(0,1,0),(0,0,1),73,-180,180);s.r0=np.linalg.norm(P-V(0,top,0),axis=1);k=[]
        for y in np.linspace(top,top-.16,6): Q,_=surf_loop(L.trunk,V(0,y,0),(0,1,0),(0,0,1),73,-180,180);k.append(np.linalg.norm((Q-V(0,y,0)),axis=1))
        s.r1=np.max(k,0);s.r1=np.convolve(np.concatenate([s.r1[-7:-1],s.r1,s.r1[1:7]]),np.ones(13)/13,'valid');N=[f'{name}{chr(65+i)}' for i in range(len(angs))]
        for n,a in zip(N,angs): L.m.chain(n,'hips',[s.at(np.array([a]),np.array([v]),.012)[0] for v in np.linspace(0,1,nj+1)],kind=kind,stiff=stiff)
        s.W=skirt_skin(L.m,N,angs,top,ln,njoint=nj);s.names=N
    def at(s,a,v,o=0.):
        a=np.asarray(a,float);v=np.asarray(v,float);w=(a+180)%360-180;r=lerp(np.interp(w,s.A,s.r0),np.interp(w,s.A,s.r1),ss(0,.22,v))+s.fl*np.maximum(v,0)**.85+o+s.off*ss(0,.06,v)*.3;g=np.radians(a);return np.stack([np.sin(g)*r,s.T-s.n*v,np.cos(g)*r],-1)
    def panel(s,a0,a1,out,inn,v1=1.,v0=0.,off=.012,full=.22,folds=.012,nu=80,nv=44,trim='trim',edge=(1,1,1),rag=.02,taper=0.,frames=40,th=.0026,trim_w=.022,solids=None,bend=.35,stiff=5.,seed=0,hemf=None,gravity=9.8):
        """a0..a1 degrees around the body, a1>a0. full: how much wider the cloth is than the space it covers"""
        c=(a0+a1)/2;hw=(a1-a0)/2;ph=seed*1.7
        def S(u,v):
            x=(u-.5)*2;w=lerp(v0,v1,v);a=c+x*(hw+taper*v)+0*u;w=w+(rag*np.sin(a*.12+1+ph)+(hemf(x) if hemf else 0))*ss(.6,1,v);g=np.radians(a);f=folds*(.25+1.6*np.clip(w,0,1))*(np.sin(g*9+ph+.9*np.sin(w*3.5+ph))+.45*np.sin(g*19+2*ph+w*2));return s.at(a,w,off+f)
        P,F,u,v=sheet(S,nu,nv);pin=np.clip(1-v*(nv-1)/2.2,0,1);Q=drape(P,F,solids or [s.L.fat]+s.L.sheets,pin,frames,full,gravity=gravity,stiff=stiff,bend=bend);Q=soften(Q,F,1,.3);Q=keep_out(Q,s.L.body,.004);b=np.nonzero(Q[:,1]<s.T-.12)[0];lf=s.L.legf()
        for _ in range(26):   # always outwards, never between the legs
            e=lf(Q[b])-(.004+.3*off);k=e<0
            if not k.any(): break
            q=Q[b[k]];Q[b[k]]=q+nrm(q*V(1,0,1))*np.maximum(-e[k],.003)[:,None]
        Q=soften(Q,F,1,.3);m=s.L.m;s.L.sheets.append((Q,F,1))
        W=s.W(Q);uv=cloth_uv(Q,nu,nv);n=normals(Q,F);two_sided(m,Q,F,out,inn or out,W,uv,th)
        if trim:   # sewn-on borders follow the draped cloth
            q=Q.reshape(nu,nv,3);N=n.reshape(nu,nv,3);wt=(W[0],W[1])
            du=np.linalg.norm(np.diff(q,axis=0),axis=2).mean();dv=np.linalg.norm(np.diff(q,axis=1),axis=2).mean();ku=max(1,round(trim_w/du));kv=max(1,round(trim_w/dv))
            for on,sl in zip(edge,((slice(0,ku+1),slice(None)),(slice(-ku-1,None),slice(None)),(slice(None),slice(-kv-1,None)))):
                if not on: continue
                p=q[sl];nn=N[sl];a,b=p.shape[:2];x=p.reshape(-1,3);y=nn.reshape(-1,3);uv=cloth_uv(x,a,b);G=[tuple(f) for f in gridfaces(a,b)];sk=(W[0],W[1].reshape(nu,nv,-1)[sl].reshape(a*b,-1));m.add((x+y*th*1.1,[f[::-1] for f in G],uv),trim,sk,mask=1.);m.add((x-y*th*1.1,G,uv),trim,sk,mask=1.)
        return Q.reshape(nu,nv,3),n.reshape(nu,nv,3),W
