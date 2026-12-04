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


if __name__ == "__main__":
    save("cave-air.wav", 8, ambience)
    save("rune-touch.wav", .48, chime)
