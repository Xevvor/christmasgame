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
        if name == "hud":
            tile = Image.new("RGBA", size)
            draw = ImageDraw.Draw(tile)
            bevel(draw, (0, 0, 29, 24), 5, "#312437")
            bevel(draw, (1, 1, 28, 22), 4, "#ffe4a9" if state == 1 else
                  "#b88968" if state != 3 else "#81707d")
            bevel(draw, (2, 2, 27, 21), 3, fill)
            draw.line((6, 2, 23, 2), fill="#cc9c85" if state != 3 else "#88757e")
            draw.line((6, 21, 23, 21), fill="#513246" if state != 3 else "#443a49")
        atlas.paste(tile, (state * w, 0))
    atlas.save(ART / f"sleigh-{name}-states.png")

key = Image.new("RGBA", (13, 12))
draw = ImageDraw.Draw(key)
bevel(draw, (0, 0, 12, 11), 2, "#382637")
bevel(draw, (1, 0, 11, 9), 2, "#af7f63")
bevel(draw, (2, 1, 10, 8), 1, "#f1d5a5")
key.save(ART / "sleigh-keycap.png")

# Crop the existing unstarred sleigh body for the dock.
source = ART / "magic-sleigh.png"
icon = Image.open(source).convert("RGBA")
dock = icon.crop((2, 5, 41, 31)).resize((24, 16), Image.Resampling.NEAREST)
dock.save(ART / "sleigh-dock-icon.png")


# Three hand-placed sparkle sequences: a long twinkle, an ember, and a tiny mote.
atlas = Image.new("RGBA", (45, 27))
amber = "#d8904d"
gold = "#ffca72"
cream = "#fff1bd"
sparkles = [
    [
        [(0, 0, gold), (0, 1, amber)],
        [(0, -2, amber), (0, -1, gold), (-2, 0, amber), (-1, 0, gold),
         (0, 0, cream), (1, 0, gold), (2, 0, amber), (0, 1, gold), (0, 2, amber)],
        [(0, -4, amber), (0, -3, gold), (0, -2, gold), (-1, -1, gold),
         (0, -1, cream), (1, -1, gold), (-3, 0, amber), (-2, 0, gold),
         (-1, 0, cream), (0, 0, cream), (1, 0, cream), (2, 0, gold),
         (3, 0, amber), (-1, 1, gold), (0, 1, cream), (1, 1, gold),
         (0, 2, gold), (0, 3, amber)],
        [(-2, -1, amber), (0, -2, gold), (0, 0, cream), (1, 0, gold),
         (2, 1, amber), (0, 2, amber)],
        [(1, -1, amber), (-1, 1, gold)],
    ],
    [[(0, 0, amber)], [(0, -1, gold), (0, 0, cream), (1, 0, amber)],
     [(0, -1, cream), (-1, 0, gold), (0, 0, cream), (1, 0, gold), (0, 1, amber)],
     [(0, 0, gold), (0, 1, amber)], [(0, 0, amber)]],
    [[(0, 0, amber)], [(0, 0, gold)], [(0, 0, cream)],
     [(0, 0, gold)], [(0, 0, amber)]],
]
for row, frames in enumerate(sparkles):
    for frame, pixels in enumerate(frames):
        for x, y, color in pixels:
            atlas.putpixel((frame * 9 + x + 4, row * 9 + y + 4),
                           tuple(bytes.fromhex(color[1:])) + (255,))
atlas.save(ART / "sleigh-sparkles.png")

# A frosty companion palette for snow swept up during travel.
snow = atlas.copy()
ice_colors = {amber: "#6d9fc6", gold: "#b3dff0", cream: "#f6fbf2"}
palette = {tuple(bytes.fromhex(warm[1:])): tuple(bytes.fromhex(cool[1:]))
           for warm, cool in ice_colors.items()}
for y in range(snow.height):
    for x in range(snow.width):
        r, g, b, alpha = snow.getpixel((x, y))
        if alpha:
            snow.putpixel((x, y), palette[(r, g, b)] + (alpha,))
snow.save(ART / "sleigh-snow.png")


# Uneven, stepped pools of light tucked behind the sleigh, with transparent edges.
glow = Image.new("RGBA", (88, 62))
for y in range(62):
    for x in range(88):
        left = max(0, 1 - ((x-34)/41)**2 - ((y-37)/23)**2)
        right = max(0, 1 - ((x-56)/32)**2 - ((y-25)/24)**2)
        intensity = min(1, .68 * left + .68 * right)
        level = int(intensity * 62)
        if level >= 4:
            glow.putpixel((x, y), (246, 165 + level, 79 + level, level))
glow.save(ART / "sleigh-gift-glow.png")
