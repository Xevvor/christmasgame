"""Draw the sleigh HUD and confirmation panel at native viewport resolution."""
from pathlib import Path
from random import Random

from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon"


def bevel(draw, box, cut, fill):
    x, y, right, bottom = box
    draw.polygon(
        [(x + cut, y), (right - cut, y), (right, y + cut), (right, bottom - cut),
         (right - cut, bottom), (x + cut, bottom), (x, bottom - cut), (x, y + cut)],
        fill=fill,
    )


panel = Image.new("RGBA", (230, 114))
draw = ImageDraw.Draw(panel)
bevel(draw, (0, 3, 229, 113), 6, "#201525")
bevel(draw, (0, 0, 229, 109), 6, "#382339")
bevel(draw, (2, 1, 227, 107), 5, "#a26a5b")
bevel(draw, (3, 3, 226, 105), 5, "#693d47")
bevel(draw, (6, 6, 223, 101), 4, "#cc936c")
bevel(draw, (7, 7, 222, 100), 4, "#ecd09b")
bevel(draw, (9, 8, 220, 98), 3, "#f7e4ba")
grain = Random(19)
for _ in range(80):
    draw.point((grain.randrange(12, 218), grain.randrange(11, 96)), fill="#eed8ac")
for x, step in [(8, 1), (221, -1)]:
    for y, down in [(8, 1), (99, -1)]:
        draw.line([(x, y + down * 8), (x + step * 2, y + down * 2),
                   (x + step * 8, y)], fill="#b87963", width=1)
        draw.point((x + step * 4, y + down * 4), fill="#a16b61")
bevel(draw, (36, 10, 193, 32), 4, "#be8b6a")
bevel(draw, (37, 10, 192, 30), 4, "#714655")
draw.line((43, 11, 186, 11), fill="#c48973")
for x in (47, 182):
    draw.polygon([(x, 17), (x + 2, 20), (x, 23), (x - 2, 20)], fill="#ebbb82")
draw.line((84, 69, 145, 69), fill="#d5aa86")
panel.save(ART / "sleigh-confirmation-panel.png")

for name, size, palette in [
    ("hud", (30, 26), ("#633b4b", "#87536a", "#583145", "#cca071")),
    ("travel", (82, 20), ("#85484b", "#a8605c", "#763e45", "#d9a577")),
    ("cancel", (82, 20), ("#58546b", "#706d85", "#4d465c", "#b8a0a1")),
]:
    w, h = size
    atlas = Image.new("RGBA", (w * 4, h))
    for state, fill in enumerate((*palette[:3], "#514857")):
        tile = Image.new("RGBA", size)
        draw = ImageDraw.Draw(tile)
        bevel(draw, (0, 0, w - 1, h - 1), 4, "#332435")
        bevel(draw, (1, 1, w - 2, h - 3), 3, "#ffe4a9" if state == 1 else palette[3] if state != 3 else "#81707d")
        bevel(draw, (2, 2, w - 3, h - 4), 2, fill)
        draw.line((5, 2, w - 6, 2), fill="#cfaa94" if state != 3 else "#92838c")
        for x in (3, w - 4):
            draw.point((x, h // 2), fill="#e4b780" if state != 3 else "#81707d")
        atlas.paste(tile, (state * w, 0))
    atlas.save(ART / f"sleigh-{name}-states.png")

key = Image.new("RGBA", (13, 12))
draw = ImageDraw.Draw(key)
bevel(draw, (0, 0, 12, 11), 2, "#382637")
bevel(draw, (1, 0, 11, 9), 2, "#af7f63")
bevel(draw, (2, 1, 10, 8), 1, "#f1d5a5")
key.save(ART / "sleigh-keycap.png")

# The original gold runner and painted sleigh body, with the old cross removed.
source = ART / "magic-sleigh.png"
icon = Image.open(source).convert("RGBA")
draw = ImageDraw.Draw(icon)
draw.rectangle((23, 5, 29, 11), fill=(0, 0, 0, 0))
dock = icon.crop((2, 5, 41, 31)).resize((24, 16), Image.Resampling.NEAREST)
dock.save(ART / "sleigh-dock-icon.png")
icon.save(source)
