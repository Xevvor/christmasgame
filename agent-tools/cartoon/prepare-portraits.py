"""Author layered 64×64 portraits using the Winter Crossing sprite palette."""

from pathlib import Path

from PIL import Image, ImageDraw

DEST = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/dialogue"
INK = "#272038"
SKIN = "#f4bc93"
LIGHT = "#ffdab0"
SHADE = "#d98273"
ROSE = "#e79a83"
CREAM = "#fff0d6"


def portrait(elin):
    base = Image.new("RGBA", (64, 64))
    d = ImageDraw.Draw(base)
    if elin:
        d.polygon([(3,63),(6,54),(13,48),(21,44),(45,43),(55,50),(61,63)], fill=INK)
        d.polygon([(6,63),(10,54),(23,47),(43,46),(54,52),(58,63)], fill="#a23d55")
        d.polygon([(7,63),(13,55),(20,54),(24,63)], fill="#713153")
        d.polygon([(40,51),(47,51),(55,55),(58,63),(49,63)], fill="#c75d69")
        d.line([(37,53),(41,63)], fill="#ffd365", width=2)
        d.polygon([(5,63),(13,59),(16,61),(19,60),(22,63)], fill="#ebcba5")
        d.polygon([(8,37),(12,27),(17,16),(23,11),(28,7),(33,8),(36,13),(45,17),(54,28),(57,37),(53,44),(46,47),(18,48),(9,44)], fill=INK)
        d.polygon([(10,39),(14,26),(21,16),(31,9),(35,15),(45,19),(52,28),(55,37),(52,43),(45,45),(17,46),(10,42)], fill="#713153")
        d.polygon([(14,32),(20,21),(31,13),(32,16),(24,24),(20,36),(17,42),(12,42)], fill="#a23d55")
        d.polygon([(38,18),(47,22),(52,31),(49,30),(44,24)], fill="#a23d55")
        d.ellipse((25,2,35,12), fill=INK)
        d.polygon([(27,5),(30,3),(33,5),(34,9),(31,11),(27,10),(26,8)], fill=CREAM)
        d.line([(28,10),(32,10)], fill="#b8b2cd", width=1)
        d.polygon([(16,34),(21,29),(26,26),(40,25),(48,29),(52,37),(48,44),(41,48),(27,48),(20,45)], fill="#55405a")
        d.polygon([(21,32),(27,27),(39,27),(46,30),(49,36),(47,42),(40,46),(28,46),(23,43),(20,38)], fill=SKIN)
        d.polygon([(22,33),(28,28),(36,28),(39,30),(30,31),(25,36),(22,39)], fill=LIGHT)
        d.line([(21,39),(24,43),(30,45),(41,45),(46,41)], fill=SHADE, width=2)
        d.line([(20,33),(23,30),(26,29)], fill=CREAM, width=2)
        d.line([(43,29),(47,32),(49,35)], fill=CREAM, width=2)
        d.polygon([(15,46),(22,44),(28,48),(42,48),(48,44),(51,48),(46,53),(25,54),(17,51)], fill=INK)
        d.polygon([(17,47),(23,46),(30,50),(42,50),(48,46),(49,48),(44,52),(27,53),(18,50)], fill="#41858c")
        d.line([(20,48),(28,51),(36,51)], fill="#62adb1", width=2)
        d.polygon([(23,51),(28,53),(28,60),(22,58),(19,59),(20,52)], fill="#41858c")
        d.line([(21,55),(26,57)], fill="#62adb1", width=2)
        d.rectangle((43,56,45,58), fill="#ffd365")
    else:
        d.polygon([(4,63),(8,52),(17,47),(25,44),(43,44),(53,49),(60,63)], fill=INK)
        d.polygon([(7,63),(11,53),(23,48),(42,46),(52,51),(57,63)], fill="#d89b53")
        d.polygon([(8,63),(14,54),(20,54),(23,63)], fill="#a77545")
        d.polygon([(42,48),(50,51),(55,55),(57,61),(52,60),(48,54)], fill="#f3bc75")
        d.polygon([(46,48),(51,50),(42,58),(36,63),(30,63),(35,58)], fill="#573451")
        d.line([(47,50),(38,58)], fill="#a2687d", width=2)
        d.rectangle((33,58,37,61), fill="#ffd365")
        d.rectangle((34,59,36,60), fill="#713153")
        d.polygon([(13,27),(18,20),(29,18),(45,19),(54,28),(53,38),(46,45),(33,48),(22,45),(13,39)], fill=INK)
        d.polygon([(15,29),(21,23),(42,22),(52,28),(51,36),(46,43),(34,46),(24,44),(17,39)], fill="#82506b")
        d.polygon([(21,33),(26,27),(37,25),(46,28),(49,35),(47,41),(40,46),(29,46),(23,42)], fill=SKIN)
        d.polygon([(22,34),(27,29),(37,27),(42,29),(32,31),(26,34),(24,39)], fill=LIGHT)
        d.line([(23,40),(29,45),(39,45),(46,41)], fill=SHADE, width=2)
        d.polygon([(17,29),(26,24),(33,25),(27,31),(24,36),(21,35),(19,39),(16,34)], fill="#573451")
        d.polygon([(43,25),(50,26),(53,32),(49,34),(46,30)], fill="#573451")
        d.polygon([(10,27),(12,19),(20,12),(30,9),(41,12),(50,14),(56,21),(55,26),(49,30),(37,26),(23,28),(14,31)], fill=INK)
        d.polygon([(12,26),(14,20),(23,13),(31,11),(41,14),(49,15),(54,21),(52,25),(47,27),(37,24),(24,26),(15,29)], fill="#41858c")
        d.polygon([(15,20),(22,15),(31,13),(37,16),(31,18),(23,18),(19,24),(14,25)], fill="#62adb1")
        d.line([(25,19),(23,23),(24,25)], fill="#326970", width=2)
        d.line([(34,17),(34,22)], fill="#326970", width=2)
        d.line([(43,16),(45,21)], fill="#326970", width=2)
        d.line([(14,27),(23,24),(34,22),(44,23),(50,25)], fill="#77bebe", width=2)
        d.ellipse((9,9,22,22), fill=INK)
        d.polygon([(12,12),(16,10),(20,12),(21,16),(18,20),(13,20),(10,17)], fill=CREAM)
        d.line([(12,18),(17,19)], fill="#b8b2cd", width=2)
        d.polygon([(13,46),(21,43),(27,46),(39,47),(49,43),(52,47),(47,52),(31,54),(18,51)], fill=INK)
        d.polygon([(16,46),(21,45),(29,48),(39,49),(49,45),(50,47),(44,51),(30,52),(18,49)], fill="#e46563")
        d.line([(19,48),(27,50),(36,50)], fill="#ed927e", width=2)
        d.polygon([(18,50),(23,51),(23,57),(16,59),(13,55)], fill="#e46563")
    d.line([(33,38),(35,37),(37,39),(35,40)], fill=SHADE, width=1)
    d.line([(23,39),(26,39)], fill=ROSE, width=2)
    d.line([(44,39),(46,39)], fill=ROSE, width=2)
    return base


def eyes(elin, mood, state):
    layer = Image.new("RGBA", (64, 64))
    d = ImageDraw.Draw(layer)
    for x, y in ((28,35),(42,34)):
        if mood == 1:
            brow = [(x-3,y-5),(x-1,y-7),(x+2,y-6)]
        elif mood == 2:
            direction = 1 if x < 35 else -1
            brow = [(x-3*direction,y-4),(x,y-6),(x+2*direction,y-7)]
        else:
            brow = [(x-3,y-5),(x-1,y-6),(x+2,y-5)]
        d.line(brow, fill="#614056" if elin else "#573451", width=1)
        if state == 1:
            d.line([(x-2,y),(x,y+1),(x+2,y)], fill=INK)
        else:
            d.rectangle((x-2,y-1,x+2,y+2), fill=CREAM)
            d.rectangle((x-2,y-1,x+2,y-1), fill=INK)
            offset = 1 if state == 2 else 0
            d.rectangle((x-1+offset,y,x+offset,y+2), fill="#42384e")
    if elin:
        for x,y in ((28,35),(42,34)):
            d.line([(x-5,y-2),(x-3,y-4),(x+3,y-4),(x+5,y-2),(x+5,y+2),
                    (x+2,y+4),(x-3,y+4),(x-5,y+2),(x-5,y-2)], fill="#53364a")
            d.point((x-3,y-3), fill="#cc945c")
        d.line([(33,34),(36,33),(37,33)], fill="#53364a")
    return layer


def mouth(mood, shape):
    layer = Image.new("RGBA", (64, 64))
    d = ImageDraw.Draw(layer)
    y = 42
    bounds = [(32,38,0),(32,38,1),(32,38,3),(31,39,2),(34,38,3),(33,38,1)]
    x0,x1,depth = bounds[shape]
    color = "#65374c"
    if not shape:
        bends = [(x0,y),(34,y+1),(37,y+1),(x1,y)] if mood == 1 else [(x0,y),(35,y-(mood == 2)),(x1,y)]
        d.line(bends, fill=color)
    else:
        d.polygon([(x0,y),(x0+2,y-1),(x1-1,y-1),(x1,y),(x1-1,y+depth),
                   (x0+2,y+depth),(x0,y+1)], fill=color)
        if shape in (3,5):
            d.line([(x0+2,y),(x1-1,y)], fill=CREAM)
        if depth >= 2:
            d.line([(x0+2,y+depth),(x1-1,y+depth)], fill="#bb6674")
    return layer


for name in ("elin", "mika"):
    sheet = Image.new("RGBA", (64 * 7, 64 * 3))
    sheet.paste(portrait(name == "elin"), (0, 0))
    for mood in range(3):
        for state in range(3):
            sheet.paste(eyes(name == "elin", mood, state), ((state+1)*64, mood*64))
        for shape in range(6):
            # Speaking layers share their silhouettes. Rest mouths carry mood.
            if shape == 0:
                sheet.paste(mouth(mood, 0), (4*64, mood*64))
            else:
                index = shape - 1
                sheet.paste(mouth(0, shape), ((5+index%2)*64, (index//2)*64))
    sheet.save(DEST / f"{name}-portrait.png")
