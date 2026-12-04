"""Original long cave ambience, synthesized without samples."""
from math import cos, exp, sin, tau
from pathlib import Path
from random import Random
from struct import pack
import wave

ART = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/audio"
RATE = 22050


def save(name, seconds, sample):
    with wave.open(str(ART / name), "wb") as stream:
        stream.setparams((1,2,RATE,0,"NONE","not compressed"))
        frames = bytearray()
        for i in range(round(RATE*seconds)):
            frames.extend(pack("<h",round(32767*sample(i/RATE, i))))
        stream.writeframes(frames)


# A seamless 48-second damp air bed. Shape the noise in two broad bands,
# then add a handful of irregular wet ticks with short filtered reflections.
rng = Random(1807)
duration = 48
count = RATE*duration
noise = [rng.uniform(-1,1) for _ in range(count)]
l,m=0.0,0.0
for n in noise[-18000:]:
    l=.996*l+.004*n
    m=.947*m+.053*n
damp=[]
for n in noise:
    l=.996*l+.004*n
    m=.947*m+.053*n
    damp.append(2.15*l+.24*m)
ticks=((2.7,.020),(8.44,.012),(17.9,.021),(19.17,.010),
       (29.48,.018),(36.08,.015),(43.61,.011))


def cave(t,i):
    room=.68+.16*cos(tau*t/16)+.10*sin(tau*t/24)+.07*sin(tau*t/9.6)
    air=damp[i]*room*.7 + .016*sin(tau*46*t)*(.62+.16*cos(tau*t/24))
    for onset,gain in ticks:
        age=t-onset
        if 0<=age<.56:
            for delay,reflection in ((0,1.0),(.076,.29),(.173,.15)):
                tt=age-delay
                if tt>=0:
                    wet = damp[(int(tt*RATE)+12833)%count]*4.7
                    air+=gain*reflection*wet*exp(-tt*21)*min(tt*950,1.0)
    return air


save("cave-air.wav",duration,cave)
