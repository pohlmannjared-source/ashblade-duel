"""Reads the CMU recordings (../sources/cmu/*.bvh) and turns them into the game's pose channels.  Runs in Blender's Python."""
import sys,os,math,json;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
HERE=os.path.dirname(os.path.abspath(__file__));SRC='\\\\?\\'+os.path.abspath(os.path.join(HERE,'..','..','sources','cmu'))+'\\'
def nrm(v): v=np.asarray(v,float);return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def rx(a): c,s,o,i=np.cos(a),np.sin(a),0*a,0*a+1;return np.stack([np.stack([i,o,o],-1),np.stack([o,c,-s],-1),np.stack([o,s,c],-1)],-2)
def ry(a): c,s,o,i=np.cos(a),np.sin(a),0*a,0*a+1;return np.stack([np.stack([c,o,s],-1),np.stack([o,i,o],-1),np.stack([-s,o,c],-1)],-2)
def rz(a): c,s,o,i=np.cos(a),np.sin(a),0*a,0*a+1;return np.stack([np.stack([c,-s,o],-1),np.stack([s,c,o],-1),np.stack([o,o,i],-1)],-2)
def smooth(x,sec,fps=60.):
    """gaussian, ends held"""
    k=max(1,int(sec*fps*3));w=np.exp(-.5*(np.arange(-k,k+1)/(sec*fps))**2);w/=w.sum();y=np.concatenate([np.repeat(x[:1],k,0),x,np.repeat(x[-1:],k,0)]);return np.apply_along_axis(lambda a:np.convolve(a,w,'valid'),0,y)
class Clip:
    """world joint positions at 60 per second, sizes in leg lengths (hips stand at 1.0), y up"""
    def __init__(s,name):
        L=open(SRC+name+'.bvh').read().split('\n');i=0;J=[];st=[];s.name=name
        while not L[i].startswith('MOTION'):
            a=L[i].split();i+=1
            if not a: continue
            if a[0] in('ROOT','JOINT'): J.append(dict(n=a[1],p=st[-1] if st else -1,o=None,ch=[]));st.append(len(J)-1)
            elif a[0]=='End': J.append(dict(n=J[st[-1]]['n']+'_end',p=st[-1],o=None,ch=[]));st.append(len(J)-1)
            elif a[0]=='OFFSET': J[st[-1]]['o']=np.array(a[1:4],float)
            elif a[0]=='CHANNELS': J[st[-1]]['ch']=a[2:]
            elif a[0]=='}': st.pop()
        n=int(L[i+1].split()[1]);dt=float(L[i+2].split()[2]);D=np.array([l.split() for l in L[i+3:i+3+n]],float);D=D[1:];step=max(1,round(1/60/dt));D=D[::step];s.n=len(D);k=0;P=[];R=[]
        for j in J:
            M=np.broadcast_to(np.eye(3),(s.n,3,3));t=np.broadcast_to(j['o'],(s.n,3)).copy()
            for c in j['ch']:
                x=D[:,k];k+=1
                if c[1:]=='position': t[:,'XYZ'.index(c[0])]=x+(0 if j['p']<0 else j['o']['XYZ'.index(c[0])])
                else: M=M@{'X':rx,'Y':ry,'Z':rz}[c[0]](np.radians(x))
            if j['p']<0: P.append(t);R.append(M)
            else: P.append(P[j['p']]+np.einsum('nij,nj->ni',R[j['p']],t));R.append(R[j['p']]@M)
        s.ix={j['n']:q for q,j in enumerate(J)};s.par=[j['p'] for j in J];P=np.stack(P,1);l=np.linalg.norm(J[s.ix['LeftLeg']]['o'])+np.linalg.norm(J[s.ix['LeftFoot']]['o'])
        fl=np.percentile(P[:,[s.ix['LeftToeBase'],s.ix['RightToeBase']],1],4);P[...,1]-=fl;s.P=P/(l*1.10);s.R=R
    def __getitem__(s,n): return s.P[:,s.ix[n]]
if __name__=='__main__':
    from human import save
    A=sys.argv[sys.argv.index('--')+1:]
    for a in A:   # name:from:to:step -> strip of stick figures seen from the side of the first pose and a list of peaks
        n,f0,f1,st=(a.split(':')+['0','999','0.25'])[:4] if ':' in a else (a,'0','999','0.5');c=Clip(n);f0=int(float(f0)*60);f1=min(int(float(f1)*60),c.n-1);fr=list(range(f0,f1,max(1,int(float(st)*60))));W,H=110,130;co=16;ro=(len(fr)+co-1)//co;im=np.ones((ro*H,co*W,4),np.float32);im[...,:3]=.12
        for q,f in enumerate(fr):
            p=c.P[f];h=p[0]*np.array([1,0,1]);lat=nrm(((c['LeftUpLeg']-c['RightUpLeg'])[f])*np.array([1,0,1]));fw=np.cross(lat,[0,1,0])
            if q==0: V0=nrm(fw+.6*lat)
            u=np.cross([0,1,0],V0);ox=(q%co)*W+W//2;oy=(ro-1-q//co)*H+14
            for j,pa in enumerate(c.par):
                if pa<0: continue
                a_,b_=p[pa]-h,p[j]-h;nm=[k for k,v in c.ix.items() if v==j][0];col=(1,.45,.3) if nm.startswith('Right') else (.35,.7,1) if nm.startswith('Left') else (.95,.95,.9)
                for t in np.linspace(0,1,40):
                    z=a_*(1-t)+b_*t;x=int(ox+(z@u)*56);y=int(oy+z[1]*56)
                    if 0<=x<im.shape[1]-1 and 0<=y<im.shape[0]-1: im[y:y+2,x:x+2,:3]=col
        save(__import__('os').environ['TEMP']+'/mc_'+n+'.png',im);sp=lambda k:np.linalg.norm(np.gradient(smooth(c[k]-c['Hips'],.03),axis=0),axis=1)*60;o=[]
        for k,t in(('RightHand',3.2),('LeftHand',3.2),('RightFoot',5.0),('LeftFoot',5.0)):
            v=sp(k);pk=[i for i in range(8,c.n-8) if v[i]>t and v[i]==v[max(0,i-12):i+13].max()];o.append(k[0]+k.replace('Right','').replace('Left','')[0]+':'+' '.join('%.2f(%.0f)'%(i/60,v[i]) for i in pk[:24]))
        print('CLIP',n,'%.1fs'%(c.n/60),' | '.join(o))
