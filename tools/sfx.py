import numpy as np, subprocess, os
R=44100; rng=np.random.default_rng(4)
def t(d): return np.arange(int(R*d))/R
def env(x,a,d): n=len(x);k=np.arange(n)/R; return x*np.minimum(1,k/a)*np.exp(-k/d)
def sw(f0,f1,d,p=1): x=t(d); f=f0+(f1-f0)*(x/d)**p; return np.sin(2*np.pi*np.cumsum(f)/R)
def lp(x,c):
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/R); return np.fft.irfft(X/(1+(f/c)**4),len(x))
def bp(x,a,b):
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/R); return np.fft.irfft(X*np.exp(-((np.log(f+1)-np.log((a*b)**.5))/np.log(b/a))**2*4),len(x))
def nz(d): return rng.standard_normal(int(R*d))
def pad(*a):
    n=max(o+len(x) for o,x in a); y=np.zeros(n)
    for o,x in a: y[o:o+len(x)]+=x
    return y
def save(n,x,v=.8):
    x=x/np.max(np.abs(x))*v; x[-200:]*=np.linspace(1,0,200)
    import wave
    w=wave.open('sfx/%s.wav'%n,'wb'); w.setparams((1,2,R,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
S=lambda s:int(s*R)
save('step',env(lp(nz(.09),900),.002,.018)+.5*env(sw(190,90,.09),.002,.02),.5)
save('jump',env(sw(150,430,.24,.6),.004,.09)+.35*env(bp(nz(.24),500,2200),.01,.05),.55)          # rubber stretch
save('flap',env(bp(nz(.4),250,900),.02,.10)+.4*env(sw(120,80,.4),.01,.1),.55)
save('grab',env(bp(nz(.12),700,2600),.002,.02)+.5*env(sw(260,170,.12),.002,.03),.45)
save('wind',env(sw(300,900,.2),.01,.09)+.5*env(bp(nz(.2),800,3000),.03,.08),.4)
save('slam',pad((0,env(sw(130,38,.6,.4),.002,.18)),(0,.7*env(lp(nz(.5),1400),.002,.07)),(S(.03),.3*env(bp(nz(.4),200,700),.01,.12))),.95)
save('snap',pad((0,env(bp(nz(.05),1500,5000),.0005,.006)),(S(.004),.8*env(sw(1900,1500,.09),.0005,.012)),(S(.03),.25*env(bp(nz(.3),900,3000),.005,.06))),.8)
save('flick',pad((0,env(sw(700,240,.12),.002,.03)),(S(.01),env(bp(nz(.12),900,3500),.001,.02))),.7)
save('hit',pad((0,env(sw(320,70,.25,.5),.001,.06)),(0,.8*env(lp(nz(.2),2500),.001,.03)),(S(.05),.4*env(sw(900,1400,.16),.004,.05))),.85)
save('coin',pad((0,env(np.sin(2*np.pi*1318*t(.3)),.002,.05)),(S(.055),env(np.sin(2*np.pi*1975*t(.5))+.35*np.sin(2*np.pi*3950*t(.5)),.002,.13))),.42)
save('boing',env(np.sin(2*np.pi*np.cumsum(170+190*t(.7)**.5+60*np.sin(2*np.pi*13*t(.7))*np.exp(-t(.7)*4))/R),.004,.22),.7)
save('splash',env(lp(nz(.7),2200),.01,.16)+.3*env(sw(200,600,.7),.05,.1),.6)
save('blip',env(np.sign(np.sin(2*np.pi*330*t(.05)))*.5+np.sin(2*np.pi*330*t(.05)),.002,.015),.3)
save('key',env(np.sin(2*np.pi*740*t(.12)),.002,.04),.4)
save('no',pad((0,env(np.sign(np.sin(2*np.pi*140*t(.16))),.004,.09)),(S(.17),env(np.sign(np.sin(2*np.pi*105*t(.3))),.004,.12))),.4)
save('yes',pad(*[(S(.08*i),env(np.sin(2*np.pi*f*t(.35))+.3*np.sin(4*np.pi*f*t(.35)),.003,.1)) for i,f in enumerate([523,659,988])]),.45)
save('door',env(lp(nz(.9),500),.05,.35)+.4*env(sw(70,110,.9),.05,.4),.7)
save('crack',pad(*[(S(rng.uniform(0,.22)),rng.uniform(.3,1)*env(bp(nz(.2),700,4000),.0005,rng.uniform(.01,.05))) for _ in range(16)],(0,env(sw(150,50,.4),.001,.1))),.9)
save('alert',pad((0,env(sw(420,640,.12),.003,.08)),(S(.12),env(sw(640,980,.25),.003,.10))),.55)
save('stamp',pad((0,env(sw(110,45,.5,.4),.001,.13)),(0,env(lp(nz(.3),3000),.0005,.035)),(S(.10),.35*env(bp(nz(.4),300,900),.01,.1))),1.)
# a deed changes hands: stamp, then a big sour-sweet organ chord unrolling
def org(f,d,det=1.004): x=t(d); return sum(np.sin(2*np.pi*f*h*x*k)/h**1.3 for h in (1,2,3,4) for k in (1,det))
ch=[(0,130.8),(.0,196),(.12,311.1),(.24,392),(.36,466.2),(.48,587.3),(.62,740),(.78,1174.7)]
save('deed',pad(*[(S(o+.1),env(org(f,3.6),.02,1.1)) for o,f in ch],(0,6*env(sw(110,40,.6,.4),.001,.16)),(0,3*env(lp(nz(.3),2500),.0005,.04))),.9)
z=nz(2.0); z=bp(z,700,2600)*(1+.4*np.sin(2*np.pi*27*t(2.0))); f=S(.3); z[:f]=z[:f]*np.linspace(0,1,f)+z[-f:]*np.linspace(1,0,f); save('zip',z[:-f]+0,.35)
# music: a lounge that has been open too long. 94bpm, 5/4 leaning on 3+2, 24 bars, loops cleanly
bpm=94; b=60/bpm; bars=24; L=S(b*5*bars); M=np.zeros((L,2))
def put(x,at,v,pan=0):
    i=S(at)%L; idx=(np.arange(len(x))+i)%L; np.add.at(M[:,0],idx,x*v*(1-max(0,pan))); np.add.at(M[:,1],idx,x*v*(1+min(0,pan)))
hz=lambda m:440*2**((m-69)/12)
def ep(m,d): x=t(d); f=hz(m); w=1+.0035*np.sin(2*np.pi*4.7*x); return env(np.sin(2*np.pi*f*x*w+1.6*np.exp(-x*5)*np.sin(2*np.pi*f*2*x))+.25*np.sin(2*np.pi*f*4.01*x)*np.exp(-x*9),.004,d*.42)
def bass(m,d): x=t(d); f=hz(m); return env(np.sin(2*np.pi*f*x)+.45*np.sin(4*np.pi*f*x)*np.exp(-x*7)+.2*np.sin(6*np.pi*f*x)*np.exp(-x*14),.006,d*.6)
def saw(m,d): x=t(d); f=hz(m); y=sum(((f*k*x+p)%1)-.5 for k,p in ((1,0),(1.006,.3),(.994,.7))); y=lp(y,1500); e=np.minimum(1,x/.05)*np.minimum(1,(d-x)/.08); return y*e
pr=[(38,[60,65,69,76]),(43,[59,65,69,76]),(36,[59,64,67,74]),(41,[60,64,69,76]),(35,[57,62,65,74]),(40,[56,62,66,73]),(45,[60,64,67,71]),(44,[58,62,66,72])]
mel=[[(0,76,1.4),(1.5,74,.5),(2,72,1),(3,69,2)],[(0,71,1),(1,72,.5),(1.5,74,1.5),(3,77,1),(4,76,1)],[(0,74,2),(3,71,1),(4,67,1)],[(.5,69,.5),(1,72,1),(2,76,1),(3,79,1.6)],[(0,77,1),(1,74,1),(2,71,1),(3,69,.5),(3.5,68,1.4)],[(0,66,1.5),(1.5,68,.5),(2,73,1),(3,74,2)],[(0,72,3),(3,71,1),(4,72,1)],[(0,70,1.5),(2,66,1),(3,65,1),(4,62,1)]]
for bar in range(bars):
    T=bar*5*b; r,c=pr[bar%8]; sec=bar//8
    for q,m,d in ((0,r,1.4),(1.5,r+7,.6),(3,r+12,.9),(4,r+7,.8)): put(bass(m,d*b*1.3),T+q*b,.34)
    for q in ((1,2.5,4) if sec!=1 else (0,1.5,3,4.5)):
        for k,m in enumerate(c): put(ep(m,1.5),T+q*b+k*.012,.085,(-.4+k*.25))
    for q in range(10):
        a=(.055 if q%2 else .10)*(1.3 if q in(2,8) else 1); put(env(bp(nz(.12),4000,12000),.002,.02+.02*(q%2)),T+(q*.5+(.08 if q%2 else 0))*b,a,.3)
    for q in (0,3): put(env(sw(120,45,.25,.5),.002,.07),T+q*b,.5)
    for q in (2,4): put(env(bp(nz(.18),900,3500),.001,.04),T+q*b,.16,-.2)
    if sec!=0 or bar%4>1:
        for q,m,d in mel[bar%8]:
            if sec==2: put(saw(m-12,d*b),T+q*b,.10,.25)
            else: put(ep(m+12*(sec==1),d*b*1.6),T+q*b,.11,-.3); put(ep(m+12*(sec==1),d*b*1.4),T+q*b+.19,.04,.5)
    if bar%8==7:
        for i in range(8): put(ep(74+[0,3,6,9,8,5,2,-1][i],.5),T+(3+i*.25)*b,.07,i/8-.5)
M=M/np.max(np.abs(M))*.85
import wave
w=wave.open('/tmp/m.wav','wb'); w.setparams((2,2,R,0,'NONE','')); w.writeframes((M*32767).astype('<i2').tobytes()); w.close()
subprocess.run('ffmpeg -y -loglevel error -i /tmp/m.wav -c:a libvorbis -q:a 4 sfx/lounge.ogg',shell=True)
