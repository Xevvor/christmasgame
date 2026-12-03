"""Synthesize short parchment friction from layered, modulated noise."""
from math import exp, pi, sin, tau
from pathlib import Path
from random import Random
from struct import pack
import wave

RATE = 44100
OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/audio"


def rustle(name, duration, seed, folds, opening):
    random = Random(seed)
    slow = mid = fast = fibers = 0.0
    samples = []
    for i in range(round(RATE * duration)):
        t = i / RATE
        p = i / (round(RATE * duration) - 1)
        grain = random.uniform(-1, 1)
        slow += .036 * (grain - slow)
        mid += (.12 + .04 * (1 - p if opening else p)) * (grain - mid)
        fast += .28 * (grain - fast)
        fibers += .0024 * (random.uniform(-1, 1) - fibers)
        folds_level = sum(weight * exp(-((p - at) / width) ** 2)
                          for at, width, weight in folds)
        envelope = sin(pi * p) ** 1.65
        rub = (mid - slow) * (.30 + folds_level + 2.8 * abs(fibers))
        crackle = (fast - mid) * folds_level * (.28 + .11 * sin(tau * (27 * t + 39 * t * t)))
        samples.append(round(32767 * .53 * envelope * (rub + crackle)))
    with wave.open(str(OUT / name), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(pack(f"<{len(samples)}h", *samples))
    print(name, len(samples) / RATE, max(map(abs, samples)))


rustle("parchment-roll.wav", .16, 203, [(.35, .18, .32), (.69, .105, .52)], False)
rustle("parchment-unroll.wav", .185, 509, [(.24, .12, .48), (.53, .16, .43), (.79, .10, .22)], True)
