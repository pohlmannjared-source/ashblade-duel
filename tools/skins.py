"""Skin, eye, brow, lash and hair-strand textures:  tools/bl.sh tools/skins.py [names]"""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from human import *
from people import PEOPLE,SKINS
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','textures')+os.sep
A=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [];v,vt,gr=base()
w=json.load(open(os.path.join(D,'rigs','standard','weights.default.json')))['weights'];B0={}
for n,L in w.items():
    a=B0.setdefault(bone_of(n),np.zeros(len(v)))
    for i,x in L: a[int(i)]+=x
def region(names):
    k=sum((a for n,a in B0.items() if n.split('.')[0] in names),np.zeros(len(v)))>.05;return [f for f in gr['body'] if any(k[c[0]] for c in f)]
for n,s in SKINS.items():
    if A and n not in A: continue
    a=sum(pix(glob.glob(os.path.join(glob.escape(MH),'skins',k,'*.png'))[0])[...,:3]*x for k,x in s['mix'].items());F=region(s.get('show',('head','jaw','neck','eye','hand','thumba','thumbb','finga','fingb','fingc','fotw')))
    M=paint(a.shape[:2],[[vt[c[1]] for c in f] for f in F]);M=(blur(M,6)>.02).astype(np.float32);avg=(a*M[...,None]).sum((0,1))/M.sum()
    if 'pull' in s: c,k=s['pull'];a=a*(1-k)+np.array(c)*(a.mean(2,keepdims=True)/avg.mean())*k
    a=avg*(1-M[...,None])+a*M[...,None];l=a.mean(2);H=(l-blur(l,5))*1.0+(l-blur(l,1))*1.2;H*=M;k=s.get('relief',9.0)
    gx=(np.roll(H,-1,1)-np.roll(H,1,1))*k;gy=(np.roll(H,-1,0)-np.roll(H,1,0))*k;N=nrm(np.stack([-gx,-gy,np.ones_like(gx)],-1))*.5+.5
    save(OUT+f'skin_{n}.png',a);save(OUT+f'skin_{n}_n.png',N[::2,::2]);print('skin',n,'shown %.2f'%M.mean())
if not A or 'hair' in A:
    for n in {'eyebrow001','eyebrow006','eyebrow010','eyebrow009'}: save(OUT+f'brow_{n[-3:]}.png',pix(os.path.join(MH,'eyebrows',n,n+'.png'))[::2,::2])
    save(OUT+'lash.png',pix(os.path.join(MH,'eyelashes','eyelashes01','eyelashes01.png'))[::2,::2])
    for n in('brown','grey','ice','green'): save(OUT+f'eye_{n}.png',pix(os.path.join(MH,'eyes','materials',n+'_eye.png'))[...,:3])
    # strands: 4 lock types side by side, root at the bottom. r: light and dark strands, g: depth, b: how far along, a: cover
    W_,H_=1024,1024;im=np.zeros((H_,W_,4),np.float32);rg=np.random.default_rng(3);y=np.linspace(0,1,H_);X=np.arange(W_)
    for c in range(4):
        x0=c*256+128
        for d in range(150 if c<3 else 46):
            q=rg.normal()*.42;q=np.clip(q,-1,1)*(108 if c<3 else 112);bend=rg.normal()*14;conv=.35+.3*c*.5;end=rg.uniform(.62,1.0)-.22*abs(q)/112
            cx=x0+q*(1-conv*y**2)+bend*np.sin(y*rg.uniform(1.5,4)+rg.uniform(0,6))*y;r=rg.uniform(1.0,3.1)*np.clip((end-y)/.35,0,1)**.6;sh=rg.uniform(.25,1);dep=rg.random()
            for j in np.nonzero(r>.15)[0]:
                a0=max(int(cx[j]-r[j]-1),c*256+2);a1=min(int(cx[j]+r[j]+2),c*256+254)
                if a1<=a0: continue
                t=np.clip(r[j]+.5-np.abs(X[a0:a1]+.5-cx[j]),0,1);R=im[j,a0:a1];b=t[:,None];R[:]=R*(1-b)+np.array([sh,dep,0,1],np.float32)*b;R[:,3]=np.maximum(R[:,3],t)
    im[...,2]=y[:,None];sh=im[...,0]
    al=im[...,3];br=blur(al,4);im[...,0]=np.where(al>.05,sh,.5)
    save(OUT+'hair_d.png',im);print('hair done')
