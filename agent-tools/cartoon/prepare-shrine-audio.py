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
    # Dry broadband grit rides on four uneven contacts during the hand turn.
    i = int(t * RATE)
    bite = sum(exp(-((t - onset) / width)**2) * strength
               for onset, width, strength in (
                   (.07, .039, .58), (.14, .018, .27), (.24, .061, .7),
                   (.36, .031, .45), (.43, .021, .22)))
    rough = (2.1 * lo[i] + 1.7 * (mid[i] - lo[i]) + .12 * noise[i])
    chatter = .7 + .30 * abs(mid[i + 731] - mid[i + 449])
    return rough * bite * chatter * fade(t, .027, .52, .08)


def descent(t):
    # Slow pressure under the floor, broken up by shudders and buried debris.
    i = int(t * RATE)
    pressure = .51 + .49 * smooth_contact(t)
    weight = (10.0 * deep[i] + .55 * lo[i] + .035 * mid[i]) * pressure
    chunks = 0.0
    for onset, gain in ((.21, .22), (.66, .13), (1.22, .17), (1.54, .23),
                        (2.00, .14), (2.49, .24), (2.91, .21), (3.20, .15)):
        age = t - onset
        if age >= 0:
            j = int(age * RATE) + 171
            chunks += gain * (9.0 * deep[j] + .65 * lo[j]) * exp(-age * 9) * min(age * 75, 1)
    return (weight + chunks) * fade(t, .19, 3.55, .25)


def smooth_contact(t):
    return sum(exp(-((t - onset) / width)**2) * strength
               for onset, width, strength in ((.34, .27, .61), (1.4, .45, .90),
                                              (2.44, .41, 1.0), (3.21, .19, .47)))


deep = []
pressure_sample = 0.0
for sample in lo:
    pressure_sample = .9965 * pressure_sample + .0035 * sample
    deep.append(pressure_sample)


make("rune-stone-turn.wav", .52, scrape, .31)
make("rune-stone-match.wav", .66, lambda t: bell(t,932.33)+.3*bell(t-.04,1396.91), .49)
make("shrine-activate.wav", .80, lambda t: bell(t,392,.74,2.4)+bell(t-.12,587,.62,3)+
     bell(t-.23,783.99,.60,3.0), .54)
make("shrine-awaken.wav", 1.20, lambda t: rock(t,1.20,862)+sum(hit(t-a,.38)*.25
     for a in (.14,.45,.79) if t>=a), .54)
make("shrine-descend.wav", 3.55, descent, .37)
make("shrine-impact.wav", .82, lambda t: hit(t,1.1)+(.22*hit(t-.13,.45) if t>.13 else 0), .72)
make("shrine-reveal.wav", 1.12, lambda t: bell(t,523.25,.84,3.0)+bell(t-.13,659.25,.75,3.4)+
     bell(t-.26,783.99,.81,3.1)+bell(t-.38,1046.5,.67,3.8), .56)
