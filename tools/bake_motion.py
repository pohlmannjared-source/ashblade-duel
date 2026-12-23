"""assets/motion/clips.json from the recordings:  tools/bl.sh tools/bake_motion.py
clips: whole-body pieces at 60 per second, moved into the game's channels.  gait: one walking and one jogging cycle, 32 steps, left foot furthest forward at 0"""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from mocap import *
CH=['hx','hy','hz','hyaw','hpit','hrol','cyaw','cpit','crol','raz','rr','rh','laz','lr','lh','lfx','lfz','lfl','lfy','lfp','rfx','rfz','rfl','rfy','rfp','air','flip','tilt'];ANK=.088
unw=lambda a:np.degrees(np.unwrap(a))
def basis(lat,up): x=nrm(lat);y=nrm(up-x*(x*up).sum(-1,keepdims=True));return np.stack([x,y,np.cross(x,y)],-1)
def eul(R): return unw(np.arctan2(R[:,0,2],R[:,2,2])),np.degrees(-np.arcsin(np.clip(R[:,1,2],-1,1))),unw(np.arctan2(R[:,1,0],R[:,1,1]))
def flip_lr(ch):
    o={}
    for k,a in ch.items():
        if k in('hx','hyaw','hrol','cyaw','crol','tilt'): o[k]=-a
        elif k[0]=='r' and k in('raz','rr','rh'): o[{'raz':'laz','rr':'lr','rh':'lh'}[k]]=-a if k=='raz' else a
        elif k in('laz','lr','lh'): o[{'laz':'raz','lr':'rr','lh':'rh'}[k]]=-a if k=='laz' else a
        elif k[1:3] in('fx','fz','fl','fy','fp'): o[('r' if k[0]=='l' else 'l')+k[1:]]=-a if k[2] in 'xy' else a
        else: o[k]=a
    return o
def take(name,a,b,ahead,whole=None,origin='hips',still=(0,.3)):
    """ahead: seconds,(dx,dz) function or joint pair giving the forward direction"""
    c=Clip(name);i0,i1=int(a*60),min(int(b*60),c.n);P=c.P.copy();G=lambda n:P[:,c.ix[n]]
    up0=np.median(nrm(G('Spine1')-G('Hips'))[int(still[0]*60):max(1,int(still[1]*60))],0)
    f=ahead(c);yw=math.atan2(f[0],f[2]);R=ry(np.array(-yw));P=P@R.T
    if origin=='hips': o=smooth(P[:,0]*[1,0,1],.30)
    else: o=np.repeat((G(origin)[int(i0+(i1-i0)*.35):int(i0+(i1-i0)*.65)].mean(0)*[1,0,1])[None],c.n,0)
    P=(P-o[:,None])[i0:i1];n=len(P);H=G('Hips').copy();ch={}
    lat=G('LeftUpLeg')-G('RightUpLeg');up=G('Spine')-H if 'Spine' in c.ix else G('Spine1')-H
    W=np.broadcast_to(np.eye(3),(n,3,3));turn=np.zeros(n)
    if whole=='flip': u=G('Neck')-(G('LeftLeg')+G('RightLeg'))/2;turn=np.unwrap(np.arctan2(u[:,2],u[:,1]));turn=smooth(turn[:,None],.04)[:,0];turn-=round(turn[0]/(2*math.pi))*2*math.pi;W=rx(turn)
    if whole=='tilt': u=G('Neck')-(G('LeftLeg')+G('RightLeg'))/2;turn=np.unwrap(np.arctan2(-u[:,0],u[:,1]));turn=smooth(turn[:,None],.04)[:,0];turn-=round(turn[0]/(2*math.pi))*2*math.pi;W=rz(turn)
    hy=H[:,1]-1;ch['hx'],ch['hz']=H[:,0],H[:,2]
    if whole: P=np.einsum('nji,nkj->nki',W,P-H[:,None])+H[:,None]*[1,0,1]+np.stack([0*hy,1+np.minimum(hy,0),0*hy],1)[:,None];ch['hy']=np.minimum(hy,0);ch['air']=np.maximum(hy,0)
    else: ch['hy']=hy;ch['air']=0*hy
    ch['flip']=np.degrees(turn) if whole=='flip' else 0*hy;ch['tilt']=np.degrees(turn) if whole=='tilt' else 0*hy
    H=G('Hips');lat=G('LeftUpLeg')-G('RightUpLeg');mid=G('Spine1');ch['hyaw'],ch['hpit'],ch['hrol']=eul(basis(lat,mid-H));ch['cyaw'],ch['cpit'],ch['crol']=eul(basis(G('LeftArm')-G('RightArm'),(G('LeftArm')+G('RightArm'))/2-G('Spine')))
    for k,s in(('r','Right'),('l','Left')):
        d=G(s+'Hand')-mid;ch[k+'az']=unw(np.arctan2(d[:,0],d[:,2]));ch[{'r':'rr','l':'lr'}[k]]=np.hypot(d[:,0],d[:,2])*1.05;ch[k+'h']=G(s+'Hand')[:,1]
        ft=G(s+'Foot');t=G(s+'ToeBase')-ft;ch[k+'fx'],ch[k+'fz']=ft[:,0],ft[:,2];ch[k+'fl']=np.maximum(ft[:,1]-ANK,0);ch[k+'fy']=unw(np.arctan2(t[:,0],t[:,2]));ch[k+'fp']=np.degrees(np.arctan2(-t[:,1],np.hypot(t[:,0],t[:,2])))
    for k in('lfp','rfp'): ch[k]=ch[k]-REST
    ch['hpit']=ch['hpit']-BH;ch['cpit']=ch['cpit']-BC
    for k in ch: ch[k]=smooth(np.asarray(ch[k],float)[:,None],.016)[:,0]
    for k in('hyaw','cyaw','lfy','rfy','raz','laz','hrol','crol'): ch[k]=ch[k]-360*np.round(np.median(ch[k])/360)
    return ch
def peak(ch,k,score=None): return int(np.argmax(ch[k+'fz']+.6*ch[k+'fl'] if score is None else score))
r=Clip('74_03');q=lambda R:float(np.median(eul(R)[1][:30]));BH=q(basis(r['LeftUpLeg']-r['RightUpLeg'],r['Spine1']-r['Hips']));BC=q(basis(r['LeftArm']-r['RightArm'],(r['LeftArm']+r['RightArm'])/2-r['Spine']));print('rest pitch',BH,BC);t=r['RightToeBase']-r['RightFoot'];REST=float(np.degrees(np.arctan2(-t[:30,1],np.hypot(t[:30,0],t[:30,2]))).mean())
def tofoot(foot,at): return lambda c:(c[foot][int(at*60)]-c['Hips'][int(at*60)])
out={'clips':{}}
def put(name,ch,pk):
    if ch['flip'].any() or ch['tilt'].any():
        for k in('hyaw','cyaw','hrol','crol'): ch[k]=ch[k]*0
        ch['cpit']=np.clip((ch['cpit']+180)%360-180,-45,60)
    out['clips'][name]=dict(peak=round(pk/60,3),n=len(ch['hx']),ch={k:[round(float(x),3) for x in ch[k]] for k in CH});print('CLIP',name,'%.2fs peak %.2f'%(len(ch['hx'])/60,pk/60),{k:(round(float(ch[k].min()),2),round(float(ch[k].max()),2)) for k in('hx','hy','hz','hyaw','hpit','hrol','cpit','crol','air','flip','tilt','rfz','rfl','lfz','lfl')})
def best(name,a,b,foot='RightFoot'):
    c=Clip(name);i=np.arange(int(a*60),int(b*60));d=c[foot]-c['Hips'];return (i[0]+int(np.argmax(np.hypot(d[i,0],d[i,2])+.9*c[foot][i,1])))/60
for nm,src,a,b in(('front','86_01',27.2,28.6),('snap','74_05',.9,1.9),('swing','74_04',.8,1.8),('high','85_06',5.2,6.0)):
    p=best(src,a,b);a_,b_=max(0,p-.42),p+.45;ch=take(src,a_,b_,tofoot('RightFoot',p),origin='LeftFoot');put(nm,ch,(p-a_)*60)
def travel(name,a,b): return lambda c:(c['Hips'][int(b*60)]-c['Hips'][int(a*60)])*np.array([1,0,1])
face=lambda t:(lambda c:np.cross(c['LeftUpLeg'][int(t*60)]-c['RightUpLeg'][int(t*60)],[0,1,0]))
put('backflip',take('87_03',.95,1.85,face(.4),'flip'),30)
put('cartwheel',take('90_02',2.95,4.25,face(2.7),'tilt'),40)
put('getup',take('113_08',10.6,13.6,face(14.2),origin='hips'),90)
put('punch',take('113_13',1.25,2.2,face(1.73)),29)
# ---- gait
out['gait']={}
GC=['hx','hy','hyaw','hpit','hrol','cyaw','cpit','crol','lfz','lfl','lfp','rfz','rfl','rfp','lsw','rsw']
for nm,src,a,b in(('walk','86_02',1.0,8.4),('jog','86_08',41.5,48)):
    c=Clip(src);i=np.arange(int(a*60),int(b*60));P=c.P[i];G=lambda n:P[:,c.ix[n]];v=np.gradient(smooth(G('Hips')*[1,0,1],.35),axis=0);hd=np.unwrap(np.arctan2(v[:,0],v[:,2]));R=ry(-hd);o=smooth(G('Hips')*[1,0,1],.45);P=np.einsum('nij,nkj->nki',R,P-o[:,None]);H=G('Hips');mid=G('Spine1');d={}
    d['hx']=H[:,0];d['hy']=H[:,1];d['hyaw'],d['hpit'],d['hrol']=eul(basis(G('LeftUpLeg')-G('RightUpLeg'),mid-H));d['cyaw'],d['cpit'],d['crol']=eul(basis(G('LeftArm')-G('RightArm'),(G('LeftArm')+G('RightArm'))/2-G('Spine')))
    for k,s in(('r','Right'),('l','Left')):
        ft=G(s+'Foot');t=G(s+'ToeBase')-ft;d[k+'fz']=ft[:,2]-H[:,2];d[k+'fl']=np.maximum(ft[:,1]-ANK,0);d[k+'fp']=np.degrees(np.arctan2(-t[:,1],np.hypot(t[:,0],t[:,2])))-REST;d[k+'sw']=G(s+'Hand')[:,2]-mid[:,2]
    z=smooth(d['lfz'][:,None],.03)[:,0];pk=[q for q in range(10,len(z)-10) if z[q]==z[q-10:q+11].max() and z[q]>.15];print('PK',nm,pk,np.round(z[::12],2).tolist());cy=[(p,q) for p,q in zip(pk,pk[1:]) if 24<q-p<110];o_={}
    sp=np.linalg.norm(v,axis=1)*60
    for k in GC:
        A=np.array([np.interp(np.linspace(p,q,33)[:32],np.arange(len(z)),d[k]) for p,q in cy]);A=np.median(A,0);A=np.real(np.fft.ifft(np.fft.fft(A)*(np.minimum(np.arange(32),32-np.arange(32))<7)))
        if k in('hx','hy','hyaw','hrol','cyaw','crol','hpit','cpit','lsw','rsw'): A=A-A.mean()
        o_[k]=A
    # both sides move alike: average each side with the other, half a cycle later
    for l_,r_,sg in(('lfz','rfz',1),('lfl','rfl',1),('lfp','rfp',1),('lsw','rsw',1)): m=(o_[l_]+np.roll(o_[r_],16))/2;o_[l_]=m;o_[r_]=np.roll(m,-16)
    for k in('hx','hyaw','hrol','cyaw','crol'): o_[k]=(o_[k]-np.roll(o_[k],16))/2
    for k in('hy','hpit','cpit'): o_[k]=(o_[k]+np.roll(o_[k],16))/2
    g=o_['lfl']<.022;stance=float(g.mean());print('ON THE GROUND',nm,round(stance,2),np.round(o_['lfz'],2).tolist(),np.round(o_['lfl'],2).tolist())
    m=(o_['lfz'].max()+o_['lfz'].min())/2;amp=(o_['lfz'].max()-o_['lfz'].min())/2
    for k in('lfz','rfz'): o_[k]=(o_[k]-m)/amp
    for k in('lfl','rfl'): o_[k]=np.maximum(0,o_[k]-o_[k].min()-.01)
    out['gait'][nm]={k:[round(float(x),4) for x in o_[k]] for k in GC};out['gait'][nm]['amp']=round(float(amp),3)
    print('GAIT',nm,'cycles',len(cy),'step %.2f speed %.2f'%(amp,np.median(sp)),{k:(round(float(o_[k].min()),2),round(float(o_[k].max()),2)) for k in GC})
os.makedirs(os.path.join(HERE,'..','assets','motion'),exist_ok=True);json.dump(out,open(os.path.join(HERE,'..','assets','motion','clips.json'),'w'),separators=(',',':'))
