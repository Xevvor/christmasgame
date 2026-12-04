"""Original 44.1 kHz PCM shrine effects. No external samples."""
from math import cos, exp, sin, tau
from pathlib import Path
from random import Random
from struct import pack
import wave

OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/audio"
RATE = 44100
rng = Random(177)
noise = [rng.uniform(-1, 1) for _ in range(RATE * 4)]
lo, mid = [], []
l, m = 0.0, 0.0
for n in noise:
    l = .989*l+.011*n
    m = .78*m+.22*n
    lo.append(l)
    mid.append(m)


def fade(t, attack, end, release):
    return min(1,t/attack,max(0,(end-t)/release))


def rock(t, duration, seed=0):
    i = int(t*RATE)+seed
    wheel = .70+.18*sin(tau*(10*t+1.6*t*t))+.12*cos(tau*22*t)
    groan = .15*sin(tau*(71*t-1.6*t*t))+.075*sin(tau*123*t)
    friction = 2.4*lo[i]+.67*mid[i]+.22*noise[i]
    return (groan+friction*.68)*wheel*fade(t,.036,duration,.10)


def hit(t, mass):
    i=int(t*RATE)
    attack=1-exp(-t*1450)
    body=(.44*sin(tau*(54*t+1.3*(1-exp(-t*25))))) * exp(-t*(6.8/mass))
    clack=(1.9*lo[i]+.55*mid[i]+.28*noise[i])*exp(-t*(19/mass))
    return attack*(body+clack)


def bell(t, f, dye=1.0, decay=4.2):
    if t<0:
        return 0
    return (1-exp(-t*330))*exp(-t*decay)*(
        .65*sin(tau*f*t)+.21*sin(tau*f*2.00*t)+.085*sin(tau*f*2.74*t)*exp(-t*15))*dye


def make(name, length, sample, peak):
    raw = [sample(i/RATE)*fade(i/RATE,.009,length,.045) for i in range(round(RATE*length))]
    gain = peak/max(map(abs,raw))
    with wave.open(str(OUT/name),"wb") as stream:
        stream.setparams((1,2,RATE,0,"NONE","not compressed"))
        stream.writeframes(b"".join(pack("<h",round(value*gain*32767)) for value in raw))


def descent(t):
    chunks = sum(hit(t-onset,.48)*gain for onset,gain in ((.26,.36),(.82,.31),
                 (1.39,.40),(1.85,.30),(2.42,.37),(3.04,.46),(3.27,.33)) if t>=onset)
    return rock(t,3.55,8575)+chunks


make("rune-stone-turn.wav", .52, lambda t: rock(t,.52)+.23*hit(t,.27), .62)
make("rune-stone-match.wav", .66, lambda t: bell(t,932.33)+.3*bell(t-.04,1396.91), .49)
make("shrine-activate.wav", .80, lambda t: bell(t,392,.74,2.4)+bell(t-.12,587,.62,3)+
     bell(t-.23,783.99,.60,3.0), .54)
make("shrine-awaken.wav", 1.20, lambda t: rock(t,1.20,862)+sum(hit(t-a,.38)*.25
     for a in (.14,.45,.79) if t>=a), .54)
make("shrine-descend.wav", 3.55, descent, .63)
make("shrine-impact.wav", .82, lambda t: hit(t,1.1)+(.22*hit(t-.13,.45) if t>.13 else 0), .72)
make("shrine-reveal.wav", 1.12, lambda t: bell(t,523.25,.84,3.0)+bell(t-.13,659.25,.75,3.4)+
     bell(t-.26,783.99,.81,3.1)+bell(t-.38,1046.5,.67,3.8), .56)
