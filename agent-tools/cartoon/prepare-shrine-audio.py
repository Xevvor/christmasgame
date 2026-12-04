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


def scrape(t):
    # Short dry grit catches and releases under an uneven hand turn.
    i = int(t*RATE)
    shape = fade(t, .046, .52, .12)
    grains = sum(exp(-((t-at)/width)**2)*gain for at,width,gain in (
        (.08,.039,.50),(.17,.032,.48),(.26,.061,.55),(.39,.035,.28)))
    texture = 6.8*lo[i]+.65*(mid[i]-lo[i])+.045*noise[i]
    return texture*(.43+grains)*shape+.12*hit(t,.22)


def descent(t):
    # The floor bears a much larger load: slow pressure changes, irregular
    # low impacts and muffled grit, with little of the small stone's bite.
    i = int(t*RATE)+6027
    pressure = .69+.16*sin(tau*(1.15*t+.11*t*t))+.11*sin(tau*2.7*t)
    weight = (.085*sin(tau*(43*t-.72*t*t))+.035*sin(tau*(57*t-.41*t*t))
              +3.5*lo[i]+.17*mid[i])*pressure
    chunks = sum(hit(t-onset,.64)*gain for onset,gain in ((.33,.16),(.91,.20),
                 (1.52,.23),(2.0,.13),(2.69,.25),(3.10,.19)) if t>=onset)
    return weight*fade(t,.16,3.55,.19)+chunks


make("rune-stone-turn.wav", .52, scrape, .38)
make("rune-stone-match.wav", .66, lambda t: bell(t,932.33)+.3*bell(t-.04,1396.91), .49)
make("shrine-activate.wav", .80, lambda t: bell(t,392,.74,2.4)+bell(t-.12,587,.62,3)+
     bell(t-.23,783.99,.60,3.0), .54)
make("shrine-awaken.wav", 1.20, lambda t: rock(t,1.20,862)+sum(hit(t-a,.38)*.25
     for a in (.14,.45,.79) if t>=a), .54)
make("shrine-descend.wav", 3.55, descent, .43)
make("shrine-impact.wav", .82, lambda t: hit(t,1.1)+(.22*hit(t-.13,.45) if t>.13 else 0), .72)
make("shrine-reveal.wav", 1.12, lambda t: bell(t,523.25,.84,3.0)+bell(t-.13,659.25,.75,3.4)+
     bell(t-.26,783.99,.81,3.1)+bell(t-.38,1046.5,.67,3.8), .56)
