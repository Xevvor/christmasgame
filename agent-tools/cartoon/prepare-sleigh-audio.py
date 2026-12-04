"""Original sleigh bells, synthesized without samples."""
from math import exp, sin, tau
from pathlib import Path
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


def bell(t, note, decay):
    if t<0:
        return 0.0
    return (1-exp(-t*650))*exp(-t*decay)*(.14*sin(tau*note*t)+.049*sin(tau*note*2.63*t)
                                        +.024*sin(tau*note*4.08*t)*exp(-t*9))


def bells(notes, end, t):
    gain = min(1.0, max(0.0,(end-t)/.10))
    return gain*sum(bell(t-onset,note,decay) for onset,note,decay in notes)


save("sleigh-gift.wav",1.38,lambda t,_: bells(((0,523,4),(.13,659,4.2),(.27,784,4.6),
                                            (.43,1047,4.0),(.57,1319,5.1)),1.38,t))
save("sleigh-travel.wav",1.73,lambda t,_: bells(((0,784,9),(.14,988,8),(.23,831,8),
                                            (.42,1175,8),(.53,988,7),(.74,659,4.4)),1.73,t))
