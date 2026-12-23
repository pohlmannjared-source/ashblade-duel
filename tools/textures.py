"""Tileable PBR detail maps. *_n = normal, *_d = (R cavity/height, G roughness variation, B pattern)."""
import numpy as np,zlib,struct,os,sys
from concurrent.futures import ProcessPoolExecutor as PE
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/textures/')
def png(n,a):
    a=(np.clip(a,0,1)*255+.5).astype(np.uint8);h,w,c=a.shape;raw=np.concatenate([np.zeros((h,1),np.uint8),a.reshape(h,-1)],1).tobytes()
    ch=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d))
    open(OUT+n+'.png','wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,{1:0,3:2,4:6}[c],0,0,0))+ch(b'IDAT',zlib.compress(raw,6))+ch(b'IEND',b''))
    open(OUT+n+'.png.import','w').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/textures/%s.png"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=false\ncompress/normal_map=%d\nmipmaps/generate=true\n'%(n,1 if n.endswith('_n') else 2))
def noise(N,b,seed,lo=1,aniso=(1,1)):
    r=np.random.default_rng(seed);f=np.fft.fftfreq(N)*N;X,Y=np.meshgrid(f*aniso[0],f*aniso[1]);k=np.hypot(X,Y);k[0,0]=1
    s=np.fft.fft2(r.normal(size=(N,N)))*k**(-b)*(k>=lo);s[0,0]=0;o=np.fft.ifft2(s).real;return (o-o.mean())/o.std()
def nmap(h,s):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*s;dy=(np.roll(h,-1,0)-np.roll(h,1,0))*s;n=np.stack([-dx,dy,np.ones_like(h)],-1);return n/np.linalg.norm(n,axis=-1,keepdims=True)*.5+.5
def voro(N,n,seed,jit=.9,sx=1):
    r=np.random.default_rng(seed);ny=n//sx;off=r.uniform(-jit/2,jit/2,(ny,n,2));idv=r.random((ny,n));y,x=np.mgrid[0:N,0:N];gx=x/N*n;gy=y/N*ny;ix=gx.astype(int);iy=gy.astype(int)
    d1=np.full((N,N),9.);d2=d1.copy();cid=np.zeros((N,N))
    for a in(-1,0,1):
        for b in(-1,0,1):
            jx=(ix+a)%n;jy=(iy+b)%ny;o=off[jy,jx];d=np.hypot(ix+a+.5+o[...,0]-gx,iy+b+.5+o[...,1]-gy);m=d<d1;d2=np.where(m,d1,np.minimum(d2,d));cid=np.where(m,idv[jy,jx],cid);d1=np.where(m,d,d1)
    return d1,d2,cid
def st(x): return (x-x.min())/(x.max()-x.min())
def save(n,h,s,rough,pat=None,cav=None):
    png(n+'_n',nmap(h,s));png(n+'_d',np.stack([st(h) if cav is None else cav,rough,np.zeros_like(h) if pat is None else pat],-1))
def fabric():
    N=1024;y,x=np.mgrid[0:N,0:N]/N*2*np.pi;w=noise(N,1.2,1,2)*.35;k=80
    a=np.abs(np.sin(x*k/2+w*.25));b=np.abs(np.sin(y*k/2+w*.25));c=np.sin(x*k/2)*np.sin(y*k/2)>0;h=np.where(c,a**.6*(.7+.3*b),b**.6*(.7+.3*a))
    f=noise(N,1.4,3,3,(1,.15))+noise(N,1.4,4,3,(.15,1));h2=h+.12*f
    save('fabric',h2,2.2,np.clip(.55+.08*noise(N,1.5,5,2)-.2*h+.1,0,1),pat=np.clip(.5+.22*noise(N,1.8,9,1),0,1),cav=st(h*.75+.09*noise(N,1.3,8,2)))
def leather():
    N=1024;d1,d2,_=voro(N,58,3);e=np.clip((d2-d1)*3.2,0,1)**.6;d3,d4,_=voro(N,17,5);cr=np.clip((d4-d3)*9,0,1);h=e*.6+cr*.35+.15*noise(N,1.6,3,2)
    save('leather',h,2.6,np.clip(.5+.18*noise(N,1.5,6,2)-.12*e,0,1),pat=np.clip(.5+.25*noise(N,2,7,1),0,1),cav=st(e*.6+cr*.6))
def scratches(N,n,seed,L=(.05,.4)):
    r=np.random.default_rng(seed);o=np.zeros((N,N))
    for _ in range(n):
        l=r.uniform(*L)*N;a=r.normal(0,.6) if r.random()<.7 else r.uniform(0,3.14);t=np.arange(int(l));c=r.uniform(-.0008,.0008);x=(r.uniform(0,N)+t*np.cos(a+c*t)).astype(int)%N;y=(r.uniform(0,N)+t*np.sin(a+c*t)).astype(int)%N;o[y,x]=np.maximum(o[y,x],np.sin(t/l*3.14)*r.uniform(.2,1))
    return o
def metal():
    N=1024;s=scratches(N,520,2);d1,_,_=voro(N,13,9);dent=np.exp(-(d1/.38)**2);g=noise(N,1.1,4,8);h=-s*.55-.30*dent+.06*g+.25*noise(N,2.2,5,1)*.3
    pit=np.clip(noise(N,1.0,12,20)-2.0,0,1);h=h-pit*.5
    save('metal',h,3.0,np.clip(.45+.17*noise(N,1.6,7,1)+.25*s+.3*pit,0,1),pat=np.clip(.5+.28*noise(N,1.9,8,1),0,1),cav=np.clip(.85-.5*s-.6*pit+.08*g,0,1))
def brocade():
    N=1024;y,x=np.mgrid[0:N,0:N]/N;n=4;gx=x*n;gy=y*n;o=(np.floor(gy)%2)*.5;u=(gx+o)%1-.5;v=gy%1-.5;r=np.hypot(u,v);a=np.arctan2(v,u);L=lambda d,w:np.clip(1-np.abs(d)/w,0,1)
    p=L(np.sin((r*46-a*1)*1.0)*.02,.012)*(r<.36)*(r>.05);p=np.maximum(p,L(r-(.40+.035*np.cos(a*8)),.016));p=np.maximum(p,L(r-(.455+.03*np.cos(a*8)),.008));p=np.maximum(p,(r<.05)*1.)
    u2=(gx+o+.5)%1-.5;v2=(gy+.0)%1-.5;q=np.abs(u2)+np.abs(v2);p=np.maximum(p,L(q-.10,.02));p=np.maximum(p,(q<.045)*1.);p=st(p)**.6;y2,x2=np.mgrid[0:N,0:N]/N*2*np.pi;th=np.abs(np.sin(x2*150+y2*150));p=np.clip(p,0,1);wv=np.abs(np.sin(x2*60))*.5+np.abs(np.sin(y2*60))*.5
    save('brocade',p*(.7+.3*th)+.25*wv,3.0,np.clip(.75-.38*p+.05*noise(N,1.4,3,2),0,1),pat=p,cav=np.clip(.55+.45*p+.1*wv,0,1))
def stone():
    N=2048;n=6;y,x=np.mgrid[0:N,0:N]/N*n;row=np.floor(y).astype(int);r=np.random.default_rng(4);sh=r.uniform(0,1,n)[row%n]
    cuts=r.uniform(-.18,.18,(n,4));X=(x+sh*1.7)%n;W=1.5;i=np.floor(X/W).astype(int)%4;c0=i*W+cuts[row%n,i];lt=X<c0;i=np.where(lt,(i-1)%4,i);c0=np.where(lt,np.where(i==3,3*W+cuts[row%n,3]-n,i*W+cuts[row%n,i]),c0);c1=np.where(i==3,n+cuts[row%n,0],(i+1)*W+cuts[row%n,(i+1)%4])
    nb=noise(N,1.7,3,3)*.013;fx=np.minimum(X-c0,c1-X)+nb;fy=np.minimum(y%1,1-y%1)+nb;e=np.minimum(fx,fy);ed=np.clip((e-.018)/.05,0,1);ed=ed*ed*(3-2*ed);idv=r.random((n,4))[row%n,i]
    big=noise(N,2.1,8,1);fine=noise(N,1.25,9,10);ck1,ck2,_=voro(N,7,11);ck=ck2-ck1+.05*noise(N,1.6,13,4);cr=np.clip(1-ck/.018,0,1)*(noise(N,2,14,1)>.6);chip=np.clip(noise(N,1.6,15,6)-1.3,0,1)*np.clip(1-e/.14,0,1)
    h=ed*(1+.25*(idv-.5))+.05*fine*ed+.09*big*.5-.55*cr-.5*chip;g=(h/1.0)
    save('stone',g,9.0,np.clip(.62+.10*big+.06*fine+.25*(1-ed)-.15*idv,0,1),pat=np.clip(idv*.75+.12*big+.12,0,1),cav=np.clip(ed*(.82+.09*fine)-.6*cr-.35*chip,0,1))
def rock():
    N=1024;h=noise(N,1.9,3,1)*.5;d1,d2,_=voro(N,6,8);w=np.abs(noise(N,1.8,5,2));h=h-.5*np.exp(-w*5)+.35*(d2-d1)+.07*noise(N,1.1,6,12)
    save('rock',h,7,np.clip(.8+.07*noise(N,1.5,4,2),0,1),pat=np.clip(.5+.25*noise(N,2,7,1),0,1),cav=np.clip(.35+.55*st(h),0,1))
def wood():
    N=1024;y,x=np.mgrid[0:N,0:N]/N;g=noise(N,1.5,3,2,(1,.06));r=np.sin((x*22+.35*noise(N,2,5,1,(1,.15)))*6.283)*.35;pl=np.abs(((x*4)%1)-.5);gap=np.clip((.5-pl)/.02,0,1);h=(.3*g+r*.4)*gap+gap
    save('wood',h,4,np.clip(.6+.12*g,0,1),pat=np.clip(.5+.2*g+r*.2,0,1),cav=np.clip(gap*(.7+.14*g),0,1))
def fxn():
    N=256;y,x=np.mgrid[0:N,0:N]/N*2-1;r=np.hypot(x,y);g=np.clip(1-r,0,1);a=np.arctan2(y,x)
    png('fx_glow',np.stack([np.ones_like(r)]*3+[g**2.2],-1));n=noise(N,1.7,4,1)
    png('fx_smoke',np.stack([np.ones_like(r)]*3+[np.clip(g*1.5-.35+.25*n,0,1)*np.clip(g*3,0,1)],-1))
    rr=.42+.13*np.sin(a*3+1)+.1*np.sin(a*7+2)+.12*np.sin(a*13)+.08*np.sin(a*21+4);png('fx_ink',np.stack([np.ones_like(r)]*3+[np.clip((rr-r)*14,0,1)],-1))
    leaf=np.clip((np.cos(a*2.5)**2*.55+.32-r)*14,0,1);png('fx_leaf',np.stack([np.ones_like(r)]*3+[leaf],-1))
    N=512;png('noise',np.stack([st(noise(N,1.6,1,1)),st(noise(N,1.6,2,3)),st(noise(N,1.2,3,8))],-1))
def foliage():
    """bamboo blades and a pine branch: R shade, G where frost sits, A shape"""
    N=512;y,x=np.mgrid[0:N,0:N]/N*2-1;y=-y;A=np.zeros((N,N));R=np.zeros((N,N))
    for a,L,o in((0,1.75,-.92),(24,1.35,-.9),(-27,1.45,-.9),(46,.95,-.85),(-50,1.0,-.85)):
        t=np.radians(a);u=(y-o)*np.cos(t)+x*np.sin(t);v=x*np.cos(t)-(y-o)*np.sin(t);k=np.clip(u/L,0,1);w=.105*np.sin(np.pi*k**.55)**.9*(u>0)*(u<L);m=np.clip((w-np.abs(v))*60,0,1);R=np.where(m>.5,.55+.45*np.clip(1-np.abs(v)/np.maximum(w,1e-3),0,1)*(np.abs(v)>.006)+.1*np.sin(v*420),R);A=np.maximum(A,m)
    png('fx_blade',np.stack([R,R*0,R*0,A],-1));A=np.zeros((N,N));R=A.copy();r=np.random.default_rng(5);A=np.maximum(A,np.clip((.022-np.abs(x))*80,0,1)*(np.abs(y)<.95));R=A*.35
    for i in range(420):
        s=r.choice([-1,1]);y0=r.uniform(-.98,.80);L=r.uniform(.45,.95)*(1-.55*((y0+1)/2)**1.5);t=np.radians(r.uniform(28,62));ux,uy=s*np.sin(t),np.cos(t);u=x*ux+(y-y0)*uy;v=x*uy-(y-y0)*ux;m=np.clip((.0105*(1-.6*np.clip(u/L,0,1))-np.abs(v))*200,0,1)*(u>0)*(u<L);sh=r.uniform(.45,1);R=np.where(m>.4,sh,R);A=np.maximum(A,m)
    png('fx_needle',np.stack([R,st(noise(N,1.6,3,2)),R*0,A],-1))
if __name__=='__main__':
    if 'foliage' in sys.argv: foliage();sys.exit()
    os.makedirs(OUT,exist_ok=True)
    with PE(6) as p:
        for f in [p.submit(g) for g in(stone,fabric,leather,metal,brocade,rock,wood,fxn,foliage)]: f.result()
    print('textures ok')
