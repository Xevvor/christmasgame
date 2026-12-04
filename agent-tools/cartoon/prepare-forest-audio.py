"""Synthesize the cave bed and rune chime from original harmonic material."""
from math import cos, exp, sin, tau
from pathlib import Path
from random import Random
from struct import pack
import wave

AUDIO = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/audio"
RATE = 22050


def save(name, seconds, sample):
    data = bytearray()
    for i in range(round(RATE * seconds)):
        level = sample(i / RATE)
        data.extend(pack("<h", round(32767 * level)))
    with wave.open(str(AUDIO / name), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(data)


rng = Random(71)
# Integer multiples of the loop length give the low air a seamless period.
partials = [(rng.randint(300, 1120) / 8, rng.uniform(0, tau), rng.uniform(.002, .008))
            for _ in range(24)]


def ambience(t):
    air = sum(a * sin(tau * f * t + p) for f, p, a in partials)
    air *= .65 + .18 * cos(tau * t / 8) + .13 * sin(tau * t / 4)
    for start, pitch in ((.9, 580), (3.4, 710), (5.8, 460)):
        for delay, gain in ((0, 1), (.12, .23), (.26, .12)):
            age = t - start - delay
            if age > 0:
                air += .075 * gain * (1-exp(-age*850)) * exp(-age*15) * (
                    sin(tau*pitch*age) + .43*sin(tau*pitch*2.08*age))
    return air


def chime(t):
    return min(t*400, 1) * exp(-t*7) * min(1, (.48-t)*65) * (
        .22*sin(tau*523.25*t) + .065*sin(tau*1048*t) + .024*sin(tau*1582*t))


def stone_texture(seed, samples, memory):
    random = Random(seed)
    value = 0.0
    result = []
    for _ in range(samples):
        value = memory*value + (1-memory)*random.uniform(-1,1)
        result.append(value)
    return result


grit = stone_texture(187, RATE, .62)
bed = stone_texture(26, RATE*2, .92)


def grind(t):
    envelope=min(1,t/.025)*max(0,1-t/.33)**.6
    grain=.57+.23*sin(tau*22*t)+.18*sin(tau*51*t)
    return envelope*(grit[int(t*RATE)]*.43*grain+.047*sin(tau*(93*t-34*t*t)))


def rumble(t):
    envelope=min(1,t/.06)*min(1,(1.48-t)/.37)
    pulse=.62+.38*cos(tau*7*t)
    return envelope*(bed[int(t*RATE)]*.28+.095*sin(tau*(58*t-7*t*t))*pulse)


if __name__ == "__main__":
    save("cave-air.wav", 8, ambience)
    save("rune-touch.wav", .48, chime)
    save("rune-grind.wav", .33, grind)
    save("shrine-rumble.wav", 1.48, rumble)
