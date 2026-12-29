"""Generate deterministic, non-musical Foley cues and matching Roblox regions."""
import wave, json, pathlib, numpy as np
rng=np.random.default_rng(411)
sr=48000
clips={}
def cue(name,d,*layers):
    t=np.arange(round(d*sr))/sr
    x=t/d
    mix=0*t
    for start,end,amplitude,attack,decay,delay in layers:
        a=np.maximum(0,t-delay)
        env=np.minimum(1,a/attack)*np.exp(-decay*a)
        if start<0:
            samples=rng.normal(size=len(t))
            spec=np.fft.rfft(samples)
            freq=np.fft.rfftfreq(len(t),1/sr)
            spec*=np.exp(-((freq+start)/end)**2)
            signal=np.fft.irfft(spec,n=len(t))
            signal/=signal.std()*2
        else:
            signal=np.sin(2*np.pi*np.cumsum(end+(start-end)*np.exp(-a*16))/sr)
        mix+=signal*env*amplitude
    mix*=np.minimum(1,(d-t)/.018)
    clips[name]=np.tanh(1.12*mix/max(abs(mix)))*.86
def hit(f,v=1,s=.0,k=33):return (f*1.58,f,v,.002,k,s)
def air(f,b,v=1,s=.0,k=12,a=.005):return (-f,b,v,a,k,s)
def tap(n,f,g):
    cue(n,.19,hit(f,1,0,49),hit(g,.43,.015,42),air(g,1300,.51,0,97))
for spec in [('click',540,1420),('open',710,1660),('close',420,245),('page',880,1260),('switch',1220,620),('action',320,840),('trade',590,1140),('gear',750,350),('bag',405,1310),('pet',1040,1650),('owner',630,2140),('focus',1250,2480)]:tap(*spec)
cue('nope',.32,hit(122,.83,0,21),hit(96,1,.088,18),air(480,380,.45))
cue('buy',.47,hit(1200),hit(2297,.67,.046,11),air(4800,2300,.33,.06))
cue('swing',.46,air(850,760,1,0,13,.114),air(3010,1500,.48,.105,15,.07),hit(105,.42,.125,31))
cue('zoom',.85,air(420,420,1,0,5,.21),air(3100,2250,.34,.12,6,.22),(195,710,.08,.2,6,0))
cue('boom',1.33,hit(51,1,0,4),air(151,212,1,0,5),air(2100,2300,.48,0,13))
cue('tunnel',1.68,air(200,240,1,0,2,.48),air(900,600,.42,.16,3,.54),(280,63,.12,.19,2,.1))
cue('era',.63,air(3600,2700,.58,0,11,.12),hit(1470,.5,.133,10),hit(3970,.2,.17,12))
cue('riser',1.08,air(500,340,1,0,1,.75),air(4600,2500,.73,.41,1,.51),(105,1650,.053,.54,.1,0))
cue('copy',.34,hit(675),hit(1070,.7,.089),air(1600,1300,.5,.061))
cue('found',.68,hit(428,.5,0,12),hit(1630,.7,.04,9),air(3200,2100,.4,.06,8,.066))
cue('jackpot',1.52,hit(75,.7,0,6),air(3800,2900,.5,.04,4,.13),*[hit(rng.uniform(1350,5200),.21,rng.uniform(.08,.83),12) for _ in range(24)])
cue('sparkle',.64,*[hit(rng.uniform(2160,5900),.45,rng.uniform(0,.27),14) for _ in range(8)])
cue('slam',.55,hit(89),air(435,505,1),air(3250,3250,.63,0,36))
cue('crack',.41,*[air(1700,2200,1,i,85) for i in [0,.021,.065,.114]],hit(185,.7))
cue('shatter',1,*[air(rng.integers(2300,6400),715,.85,rng.uniform(0,.32),28) for _ in range(21)],hit(3400,.32))
cue('heart',.62,hit(66,1,0,15),hit(55,.7,.156,16))
cue('tick',.101,hit(2010,1,0,88),air(6620,1900,.77,0,122))
cue('bell',1.08,hit(963,1,0,6),hit(2495,.49,0,8),hit(4887,.19,0,12))
cue('rubble',1.34,air(129,149,1,0,3),*[hit(rng.uniform(80,240),.47,rng.uniform(0,.84),49) for _ in range(26)])
cue('event',.87,air(820,650,1,0,5,.146),hit(290,.69,.14,10),hit(1981,.36,.15,9))
cue('coin',.38,hit(2050,1,0,15),hit(4613,.47,.03,18),air(5100,2400,.25))
cue('pop',.15,(326,1395,1,.002,34,0))
regions={}
with wave.open('effects.wav','wb') as w:
    w.setparams((1,2,sr,0,'NONE','NONE'))
    for n,s in clips.items():
        w.writeframes(bytes(int(.14*sr)*2))
        a=w.getnframes()/sr
        w.writeframes((s*32767).astype('<i2').tobytes())
        regions[n]=[a,w.getnframes()/sr]
    w.writeframes(bytes(int(.14*sr)*2))
pathlib.Path('regions.json').write_text(json.dumps(regions))
print(len(regions))
