"""Paint an asymmetric star splinter and synthesize its original glass chime."""
from pathlib import Path
import math
import struct
import wave
from PIL import Image, ImageDraw

PROJECT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star"
image = Image.new("RGBA", (16, 20))
draw = ImageDraw.Draw(image)
draw.polygon([(10,0),(12,5),(11,8),(15,10),(10,13),(9,17),(3,19),
              (4,13),(0,10),(6,7)], fill="#68415b")
draw.polygon([(10,2),(11,6),(10,9),(13,10),(9,12),(8,16),(5,17),
              (6,12),(2,10),(7,8)], fill="#f3b957")
draw.polygon([(10,3),(10,8),(8,11),(5,12),(3,10),(7,9)], fill="#fff2b0")
draw.polygon([(9,9),(12,10),(8,13),(7,16),(6,15),(7,12)], fill="#db804d")
draw.line([(9,4),(8,7),(7,8)], fill="#fffdf3")
image.save(PROJECT / "art/cartoon/star-shard.png")

rate = 44100
samples = []
for i in range(round(rate * .49)):
    t = i / rate
    sample = 0.0
    for start, pitch in [(0, 784.0), (.061, 1174.66), (.123, 1567.98)]:
        age = t - start
        if age >= 0:
            attack = min(1.0, age / .009)
            sample += attack * math.exp(-age * 13.0) * (
                math.sin(math.tau * pitch * age) +
                .22 * math.sin(math.tau * pitch * 2.71 * age) * math.exp(-age * 17))
    tail = min(1.0, (.49 - t) / .055)
    samples.append(round(32767 * .21 * tail * sample))
with wave.open(str(PROJECT / "art/audio/star-shard.wav"), "wb") as file:
    file.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    file.writeframes(struct.pack(f"<{len(samples)}h", *samples))
