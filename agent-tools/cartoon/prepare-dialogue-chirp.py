"""Prepare the CC0 dialogue sample from the original OpenGameArt archive."""

import io
import struct
import sys
import wave
from math import cos, exp, pi
from pathlib import Path
from zipfile import ZipFile

PROJECT = Path(__file__).resolve().parents[2] / "GodotFiles" / "shattered-star"

with ZipFile(sys.argv[1]) as archive:
    with wave.open(io.BytesIO(archive.read("Talk 1.wav"))) as source:
        rate = source.getframerate()
        assert source.getnchannels() == 1 and source.getsampwidth() == 2
        samples = struct.unpack(f"<{source.getnframes()}h", source.readframes(source.getnframes()))

length = round(rate * 0.076)
attack = round(rate * 0.006)
release = round(rate * 0.023)
coefficient = 1 - exp(-2 * pi * 1150 / rate)
filtered = 0.0
output = []
for index, sample in enumerate(samples[:length]):
    filtered += coefficient * (sample - filtered)
    envelope = min(1.0, index / attack, (length - 1 - index) / release)
    output.append(filtered * (1 - cos(pi * envelope)) * 0.5)

gain = 21000 / max(map(abs, output))
with wave.open(str(PROJECT / "art/dialogue/chirp.wav"), "wb") as target:
    target.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    target.writeframes(struct.pack(f"<{length}h", *(round(x * gain) for x in output)))
