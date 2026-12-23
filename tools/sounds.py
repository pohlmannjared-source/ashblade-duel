"""Synthesises every sound effect and the music loop."""
import numpy as np,wave,os
from concurrent.futures import ProcessPoolExecutor as PE
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../assets/audio/');SR=44100
r=np.random.default_rng(1)
def T(d): return np.arange(int(d*SR))/SR
def bp(x,lo,hi):
    f=np.fft.rfft(x);w=np.fft.rfftfreq(len(x),1/SR);g=1/(1+(lo/np.maximum(w,1))**4)/(1+(w/hi)**4);return np.fft.irfft(f*g,len(x))
def sv(n,x,pk=.9):
    if x.ndim==1:x=np.stack([x,x],1)
    x=np.tanh(x/np.abs(x).max()*1.25)*pk
    with wave.open(O+n+'.wav','wb') as w: w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes((x*32767).astype('<i2').tobytes())
def rev(x,d=.8,mix=.25,seed=3):
    q=np.random.default_rng(seed);t=T(d);n=len(x)+len(t);o=[]
    for c in(0,1):
        h=bp(q.normal(size=len(t)),200,5000)*np.exp(-t*6/d);y=np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(h,n),n);y/=np.abs(y).max()+1e-9;z=np.zeros(n);z[:len(x)]=x;o.append(z+y*mix*np.abs(x).max())
    return np.stack(o,1)
def whoosh(d,f0,f1,pk=.45):
    t=T(d);n=r.normal(size=len(t));o=np.zeros_like(t);env=np.exp(-((t/d-pk)/.17)**2)
    for k in range(8): c=f0*(f1/f0)**(k/7);w=np.exp(-((t/d*7-k)/1.6)**2);o+=bp(n,c*.7,c*1.5)*w
    return o*env
def ring(fs,d,dec):
    t=T(d);return sum(a*np.sin(2*np.pi*f*t+r.uniform(0,6))*np.exp(-t*dec*(1+f/6000)) for f,a in fs)
def clash(seed,b=1.,d=.9,dec=7):
    q=np.random.default_rng(seed);fs=[(b*f*q.uniform(.96,1.04),a) for f,a in((1730,.7),(2610,.9),(3480,.8),(4390,.7),(5570,.6),(7240,.45),(9100,.3))];x=ring(fs,d,dec);t=T(d);x+=bp(q.normal(size=len(t)),1800,12000)*np.exp(-t*70)*4;x+=np.sin(2*np.pi*170*t)*np.exp(-t*38)*1.4;return rev(x,.7,.22,seed)
def flesh(seed,low=95):
    q=np.random.default_rng(seed);t=T(.45);x=np.sin(2*np.pi*(low+70*np.exp(-t*40))*t)*np.exp(-t*17)*1.3+bp(q.normal(size=len(t)),500,4200)*np.exp(-t*34)*1.5+bp(q.normal(size=len(t)),2500,9000)*np.exp(-((t-.03)/.02)**2)*.8;return rev(x,.4,.15,seed)
def drum(f=62,d=1.0,c=1.):
    t=T(d);return np.sin(2*np.pi*(f*t+f*.9*(1-np.exp(-t*22))/22))*np.exp(-t*5.5)+bp(r.normal(size=len(t)),200,2600)*np.exp(-t*60)*c
def pluck(f,d=2.2,br=.5):
    N=int(SR/f);b=r.uniform(-1,1,N);n=int(d*SR);y=np.zeros(n+N);y[:N]=b
    for i in range(N,n+N,N-1):
        e=min(N-1,n+N-i);p=y[i-N:i-N+e];q=y[i-N+1:i-N+1+e];y[i:i+e]=(.5*p+.5*q)*.996
    y=y[:n];return y*np.minimum(1,(n-np.arange(n))/2000)
def sfx():
    sv('swing1',whoosh(.28,700,3200),.55);sv('swing2',whoosh(.30,900,2600),.55);sv('swing_heavy',whoosh(.5,260,1500,.5)+.35*whoosh(.5,900,3000,.5),.75)
    for i in range(3): sv('clash%d'%(i+1),clash(10+i,.85+.12*i),.7)
    t=T(1.6);p=ring([(2093,.9),(3136,.8),(4186,.7),(6272,.6),(8372,.4)],1.6,2.6);p+=bp(r.normal(size=len(t)),2500,14000)*np.exp(-t*45)*3+np.sin(2*np.pi*110*t)*np.exp(-t*20)*1.6;sv('parry',rev(p,1.2,.3),.9)
    for i in range(3): sv('hit%d'%(i+1),flesh(20+i,85+14*i),.85)
    t=T(1.1);sv('hit_heavy',rev(np.sin(2*np.pi*(48+90*np.exp(-t*25))*t)*np.exp(-t*7)*1.6+bp(r.normal(size=len(t)),300,5000)*np.exp(-t*22)*1.5,.8,.25),.95)
    t=T(1.5);x=sum(bp(r.normal(size=len(t)),900*k,2600*k)*np.exp(-np.maximum(t-.03*k,0)*16)*(t>.03*k) for k in range(1,5));sv('guard_break',rev(x*1.2+np.sin(2*np.pi*(40+120*np.exp(-t*14))*t)*np.exp(-t*5)*1.5,1.2,.4),.95)
    sv('dodge',whoosh(.34,300,1100,.35),.5);t=T(1.1);rise=bp(r.normal(size=len(t)),400,6000)*np.exp(-((t-.45)/.2)**2);sv('veil',rev(rise+.6*np.sin(2*np.pi*(1400*np.exp(-t*3)+120)*t)*np.exp(-t*4),1.4,.5)[::1],.8)
    t=T(.8);sv('azure',rev((np.sin(2*np.pi*880*t)+.7*np.sin(2*np.pi*1320*t)+.5*np.sin(2*np.pi*1764*t))*np.exp(-t*6)*np.minimum(t*60,1),1,.4),.7);sv('crimson',rev(np.tanh(3*(np.sin(2*np.pi*196*t)+np.sin(2*np.pi*207*t)+.6*np.sin(2*np.pi*415*t)))*np.exp(-t*4.5)*np.minimum(t*40,1),1,.4),.75)
    for i in range(3): t=T(.16);sv('step%d'%(i+1),(np.sin(2*np.pi*(70+12*i)*t)*np.exp(-t*45)+bp(np.random.default_rng(i).normal(size=len(t)),600,3000)*np.exp(-t*55)*.7),.35)
    t=T(1.2);sv('thud',rev(np.sin(2*np.pi*(36+70*np.exp(-t*18))*t)*np.exp(-t*7)*1.6+bp(r.normal(size=len(t)),100,1500)*np.exp(-t*14),.7,.2),.9)
    x=drum(48,2.4,1.)*1.4;t=T(2.4);x+=ring([(233,.5),(311,.4),(466,.35),(587,.3),(932,.2)],2.4,1.3)*.8;sv('gong',rev(x,2.2,.5),.9);sv('ui',ring([(1046,.6),(1568,.5)],.25,16),.35);sv('quake',rev(bp(r.normal(size=int(1.2*SR)),30,500)*np.exp(-T(1.2)*4),.8,.3),.95)
def wind():
    d=16;n=d*SR;f=np.fft.rfft(r.normal(size=n));w=np.fft.rfftfreq(n,1/SR);t=np.arange(n)/n*2*np.pi;x=sum(np.fft.irfft(f*np.exp(-((w-c)/(c*.35))**2),n)*(.5+.5*np.sin(t*k+p))**2 for c,k,p in((180,2,0),(340,3,1),(620,5,2.4),(1100,4,4)));sv('wind',np.stack([x,np.roll(x,9000)],1),.4)
def music():
    bpm=96;b=60/bpm;L=int(32*b*SR);m=np.zeros((L*2,2))
    def put(x,beat,g,pan=0):
        i=int(beat*b*SR);x=x if x.ndim==2 else np.stack([x*(1-pan*.5),x*(1+pan*.5)],1);e=min(len(x),len(m)-i);m[i:i+e]+=x[:e]*g
    big=drum(50,1.4);mid=drum(88,.7,1.2);tk=bp(r.normal(size=int(.09*SR)),1800,7000)*np.exp(-T(.09)[:int(.09*SR)]*60)
    for bar in range(8):
        for q,g in((0,1),(1.5,.55),(2.5,.7),(3.5,.4 if bar%2 else 0)): put(big,bar*4+q,g*.9)
        for q in((.75,1.25,2,3,3.25) if bar%2 else (1,2,3,3.75)): put(mid,bar*4+q,.30,.4)
        for q in np.arange(0,4,.5): put(tk,bar*4+q,.05+.05*(q%1==0),-.5)
        if bar%4==3:
            for k in range(8): put(mid,bar*4+3+k/8,.12+.05*k,-.3)
    sc=[146.8,174.6,196.0,220.0,261.6,293.7,349.2,392.0]
    ph=[(0,0),(1,3),(1.5,4),(2,3),(4,2),(5,1),(5.5,2),(6,0),(8,5),(9,4),(9.5,5),(10,6),(12,4),(13,3),(13.75,2),(14,3)]
    for rep in(0,16):
        for q,n in ph: put(rev(pluck(sc[n]),1,.3),q+rep,.42,.3);put(pluck(sc[n]*2,1.2),q+rep+.02,.12,-.3)
    n=L;t=np.arange(n)/n*2*np.pi
    for f,g in((73.4,.10),(110,.07),(146.8,.05)): k=round(f*n/SR);x=np.sin(t*k)+.4*np.sin(2*t*k)+.25*np.sin(3*t*k+np.sin(t*4));x*=.7+.3*np.sin(t*3);m[:n]+=np.stack([x,np.roll(x,400)],1)*g
    m[:L]+=m[L:];sv('music',m[:L],.6)
if __name__=='__main__':
    os.makedirs(O,exist_ok=True)
    with PE(3) as p:
        for f in[p.submit(x) for x in(sfx,wind,music)]: f.result()
    print('audio ok',len(os.listdir(O)))
