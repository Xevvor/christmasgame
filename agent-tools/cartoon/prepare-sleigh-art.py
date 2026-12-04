"""Original winter messenger, animated portrait and sleigh badge at world scale."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
from runpy import run_path

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[1] / "GodotFiles/shattered-star"
ART = PROJECT / "art/cartoon"
INK, RED, LIT_RED = "#2b253c", "#ad455d", "#dc7380"
COAT, LIT_COAT, GOLD = "#336b57", "#6bac78", "#f7cf80"
SKIN, SHADE, HAIR = "#f4c18e", "#c48a74", "#8c5549"


def elf(direction, column):
    mirror = "left" in direction
    direction = direction.replace("left", "right")
    side, back = direction == "right", direction.startswith("up")
    diagonal = "_" in direction
    frame = column-3
    pose = frame % 6
    step = (3, 0, -3, -2, 0, 2)
    lift = (0, 0, 0, 1, 2, 0)
    bob = int(column == 2 or frame >= 0 and pose in (1, 4))
    x = 12
    im = Image.new("RGBA", (24, 38))
    d = ImageDraw.Draw(im)
    dx = 1 if side else (.7 if diagonal else 0)
    dy = 0 if side else (-.72 if back else .72)
    for j in range(2):
        n = (pose + j*3) % 6
        reach = step[n] if frame >= 0 else 0
        foot_x = x + (2*j-1)*2 + round(dx*reach)
        foot_y = 29 + round(dy*reach) - (lift[n] if frame >= 0 else 0)
        d.line((x+(2*j-1)*2,23+bob,foot_x,foot_y-1),fill=INK,width=3)
        d.polygon([(foot_x-2,foot_y-2),(foot_x+1,foot_y-2),
                   (foot_x+3 if side else foot_x+2,foot_y),(foot_x-2,foot_y)], fill=INK)
        d.point((foot_x+1,foot_y-1),fill="#8d6164")
    d.polygon([(8,15+bob),(16,15+bob),(18,20+bob),(17,26+bob),
               (12,25+bob),(7,26+bob),(6,21+bob)],fill=COAT,outline=INK)
    d.line([(8,17+bob),(8,21+bob),(7,24+bob)],fill=LIT_COAT,width=2)
    d.line((8,22+bob,16,22+bob),fill=INK,width=2)
    d.point((12,22+bob),fill=GOLD)
    for j in range(2):
        if side and j == 0:
            continue
        arm = 7+10*j
        swing = step[(pose+(1-j)*3)%6] if frame >= 0 else 0
        hand = (arm+round(swing*dx*.4), 22+bob+round(swing*dy*.4))
        d.line([(arm,17+bob),hand],fill=INK,width=3)
        d.line([(arm,18+bob),(hand[0],hand[1]-1)],fill=LIT_COAT,width=1)
        d.point(hand,fill=SHADE)
    shift = 1 if side or diagonal else 0
    def poly(pts, fill, outline=INK):
        d.polygon([(x+shift+px,py+bob) for px,py in pts],fill=fill,outline=outline)
    poly([(-7,10),(-9,9),(-7,14),(-4,15),(3,16),(7,13),(9,9),(6,10),
          (5,8),(-5,8)],HAIR if back else SKIN)
    if not back:
        d.line((x+shift-4,14+bob,x+shift+4,15+bob),fill=SHADE)
        for eye in ((3,) if side else (-2,3 if diagonal else 2)):
            d.point((x+shift+eye,11+bob),fill=INK)
        d.point((x+shift+(3 if side else 1),13+bob),fill="#a75e60")
    poly([(-7,10),(-6,6),(-1,4),(1,1),(4,1),(7,4),(9,6),(6,6),(4,5),
          (4,8),(6,10),(2,9),(-1,11),(-4,10)],RED)
    d.line([(x+shift-4,7+bob),(x+shift,5+bob),(x+shift+2,2+bob)],fill=LIT_RED)
    d.line((x+shift-5,9+bob,x+shift+3,8+bob),fill=GOLD,width=2)
    d.point((x+shift+8,6+bob),fill=GOLD)
    d.line((9,17+bob,15,17+bob),fill="#efd89e")
    return ImageOps.mirror(im) if mirror else im


for suffix, directions in [("",("down","right","up","left")),
        ("-diagonal",("down_right","up_right","up_left","down_left"))]:
    sheet=Image.new("RGBA",(216,152))
    for row,direction in enumerate(directions):
        for column in range(9):
            sheet.paste(elf(direction,column),(24*column,38*row))
    sheet.save(ART/f"elf-messenger{suffix}.png")


def portrait(d):
    d.polygon([(5,63),(9,53),(22,46),(42,46),(55,53),(60,63)],fill=COAT,outline=INK,width=2)
    d.line([(12,58),(23,52),(37,53),(52,59)],fill=LIT_COAT,width=3)
    d.polygon([(13,29),(6,24),(10,36),(17,41),(21,48),(32,52),
        (44,48),(48,41),(54,36),(58,24),(48,29),(43,22),(19,22)],fill=SKIN,outline=INK,width=2)
    d.polygon([(16,31),(11,28),(14,36),(18,38),(23,46),(32,49),(39,47),
        (46,42),(49,35),(53,30),(48,32),(45,38),(42,42),(31,45),(21,41)],fill=SHADE)
    d.polygon([(11,28),(14,19),(23,15),(30,12),(37,5),(44,5),(53,12),(59,19),
        (52,19),(45,14),(43,14),(44,21),(50,27),(43,29),(34,27),(26,31),(19,29)],
        fill=RED,outline=INK,width=2)
    d.line([(17,22),(28,17),(39,9),(45,8),(52,14)],fill=LIT_RED,width=3)
    d.line([(14,27),(23,28),(33,25),(43,25),(47,26)],fill=GOLD,width=3)
    d.ellipse((54,17,60,23),fill=GOLD,outline=INK)
    d.line((19,48,29,53,42,51,48,48),fill="#efd89e",width=3)
    d.rounded_rectangle((29,54,35,59),radius=1,fill=GOLD,outline=INK)
    return (22,34),(40,34),(32,43),"#985a5d"


run_path(str(HERE/"prepare-character-portraits.py"))["paint"]("elf-messenger",portrait)
sleigh=Image.new("RGBA",(42,32))
d=ImageDraw.Draw(sleigh)
d.line([(4,26),(8,28),(28,28),(36,24),(39,19),(39,15),(37,13),(34,14)],
       fill=INK,width=4)
d.line([(4,26),(8,27),(28,27),(35,24),(38,19),(38,15),(36,14)],fill=GOLD,width=2)
d.line([(11,20),(11,27),(22,21),(24,27)],fill="#955666",width=2)
d.polygon([(5,8),(9,6),(13,8),(17,14),(26,14),(31,10),(34,11),(34,17),(29,23),
           (12,24),(7,20),(6,13)],fill=RED,outline=INK,width=2)
d.polygon([(8,9),(11,9),(16,16),(25,16),(31,12),(32,14),(28,18),(14,19),(10,16)],
          fill=LIT_RED)
d.line([(8,19),(13,22),(27,21),(31,17)],fill=GOLD,width=2)
d.point((22,19),fill="#f7dec3")
d.line([(26,5),(26,11)],fill=GOLD)
d.line([(23,8),(29,8)],fill=GOLD)
sleigh.save(ART/"magic-sleigh.png")
