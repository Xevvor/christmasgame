"""Original 72-second cave air loop, synthesized without samples."""
from math import cos, exp, sin, tau
from pathlib import Path
from random import Random
from struct import pack
import wave

ART = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/audio"
RATE = 22050
DURATION = 72
COUNT = RATE * DURATION
rng = Random(1907)

# Pre-roll the filters from the end of the same noise sequence to join the loop.
noise = [rng.uniform(-1, 1) for _ in range(COUNT)]
low, air = 0.0, 0.0
for sample in noise[-20000:]:
    low += .0028 * (sample - low)
    air += .023 * (sample - air)
flow = []
breath = []
for sample in noise:
    low += .0028 * (sample - low)
    air += .023 * (sample - air)
    flow.append(low)
    breath.append(air - low)

SEEPAGE = ((7.3, .017), (22.81, .012), (24.3, .008), (39.63, .014),
           (52.19, .011), (66.1, .013))


def cave(t, i):
    phase = tau * t / DURATION
    hollow = .74 + .15 * cos(phase + .3) + .09 * sin(phase * 3)
    draft = .52 + .16 * sin(phase * 2 + 1.1) + .1 * cos(phase * 5 + .4)
    sample = 2.45 * flow[i] * hollow + .39 * breath[i] * draft
    for onset, gain in SEEPAGE:
        age = t - onset
        if 0 <= age < .5:
            for delay, reflection in ((0, 1.0), (.061, .27), (.147, .12)):
                wet_age = age - delay
                if wet_age >= 0:
                    swatch = int(wet_age * RATE) + int(onset * 173)
                    sample += (3 * breath[swatch] + flow[swatch]) * gain * reflection * (
                        exp(-wet_age * 22) * min(wet_age * 420, 1.0))
    return sample


with wave.open(str(ART / "cave-air.wav"), "wb") as stream:
    stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
    stream.writeframes(b"".join(pack("<h", round(32767 * cave(i / RATE, i))) for i in range(COUNT)))
