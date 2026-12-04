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
    # Round face, curled cranberry cap, copper fringe and a post satchel.
    if not back:
        d.line([(8,17+bob),(11,20+bob),(15,24+bob)],fill="#c89159")
        poly([(1,23),(5,22),(6,25),(5,27),(2,27),(1,26)], "#9b5942")
        d.point((x+shift+4,24+bob),fill=GOLD)
    else:
        poly([(-4,20),(-1,18),(3,19),(5,23),(4,25),(-3,25)], "#9b5942")
    poly([(-5,9),(-7,9),(-8,10),(-7,13),(-5,13),(-4,15),(-2,16),
          (2,16),(5,14),(6,12),(8,11),(8,9),(6,9),(4,8),(-4,8)],
         HAIR if back else SKIN)
    if not back:
        poly([(-5,10),(-3,8),(3,8),(5,10),(3,10),(2,9),(0,11),(-2,10),
              (-4,12)], "#a15840", None)
        for eye in ((3,) if side else (-2, 3 if diagonal else 2)):
            d.line((x+shift+eye,11+bob,x+shift+eye,12+bob),fill=INK)
        d.point((x+shift-3,13+bob),fill="#db917a")
        d.point((x+shift+4,13+bob),fill="#db917a")
        d.line((x+shift,14+bob,x+shift+1,14+bob),fill="#92515a")
    poly([(-7,9),(-6,6),(-3,4),(-1,2),(2,1),(4,2),(6,4),(8,4),
          (9,3),(9,6),(7,7),(4,6),(5,8),(6,9),(4,10),(-3,10)],RED)
    d.line([(x+shift-4,6+bob),(x+shift,3+bob),(x+shift+3,3+bob)],fill=LIT_RED)
    d.line((x+shift-5,8+bob,x+shift+4,8+bob),fill="#ffe2aa")
    d.point((x+shift+9,4+bob),fill=GOLD)
    d.line((9,17+bob,15,17+bob),fill="#ecc889")
    return ImageOps.mirror(im) if mirror else im


for suffix, directions in [("",("down","right","up","left")),
        ("-diagonal",("down_right","up_right","up_left","down_left"))]:
    sheet=Image.new("RGBA",(216,152))
    for row,direction in enumerate(directions):
        for column in range(9):
            sheet.paste(elf(direction,column),(24*column,38*row))
    sheet.save(ART/f"elf-messenger{suffix}.png")


def portrait(d):
    d.polygon([(7,63),(10,56),(16,52),(24,49),(39,49),(49,52),(55,56),
               (58,63)],fill=COAT,outline=INK,width=2)
    d.line([(13,60),(19,55),(24,54)],fill=LIT_COAT,width=3)
    d.polygon([(18,55),(22,54),(37,63),(29,63)],fill="#8d513e",outline=INK)
    d.line([(21,55),(32,62)],fill="#cb8a5a",width=2)
    d.polygon([(23,48),(38,48),(43,53),(37,57),(32,54),(26,57),(21,53)],
              fill="#f3d09a",outline=INK)
    d.point((33,56),fill=GOLD)
    # Ears sit behind the cheeks, with soft stepped tips.
    d.polygon([(19,31),(13,30),(10,31),(11,35),(14,39),(19,40),
               (45,39),(50,38),(53,34),(54,31),(51,30),(45,32)],
              fill="#df997d",outline=INK,width=2)
    d.line([(13,33),(15,35),(18,36)],fill="#f3b18d")
    d.line([(50,33),(48,35),(45,36)],fill="#f3b18d")
    d.polygon([(19,24),(26,21),(37,21),(44,25),(47,32),(47,40),(44,46),
               (40,49),(35,51),(28,51),(23,49),(19,46),(16,41),(16,33)],
              fill="#f6c49c",outline=INK,width=2)
    d.line([(17,39),(19,44),(23,47),(29,49),(35,49),(41,47),(45,42),(46,38)],
           fill="#df997d",width=2)
    d.ellipse((18,38,23,41),fill="#e69f87")
    d.ellipse((40,38,45,41),fill="#e69f87")
    d.line([(30,36),(29,39),(31,40),(33,39)],fill="#cc8b77")
    d.point((30,38),fill="#ffe2b7")
    d.polygon([(16,32),(16,26),(21,22),(43,22),(46,25),(47,32),(44,34),
               (43,28),(39,29),(35,26),(29,30),(24,29),(20,34),(18,35)],
              fill="#a5533d",outline="#613845")
    d.line([(19,29),(23,27),(27,27),(31,25)],fill="#dc895f",width=2)
    d.polygon([(13,27),(15,21),(21,17),(25,12),(31,7),(39,6),(44,8),
               (47,12),(50,15),(54,14),(56,10),(58,12),(58,16),(55,20),
               (50,21),(44,19),(42,17),(40,18),(43,23),(48,27),(45,30),
               (37,28),(28,28),(19,31),(14,30)],fill=RED,outline=INK,width=2)
    d.line([(19,22),(24,19),(29,13),(34,10),(40,10),(44,13)],fill=LIT_RED,width=3)
    d.line([(18,27),(26,25),(34,24),(42,25),(46,27)],fill="#eeb27c",width=3)
    d.line([(19,27),(26,26),(33,25),(41,26)],fill="#ffe0a6")
    d.ellipse((54,9,60,15),fill="#e4a95c",outline=INK)
    d.point((56,11),fill="#ffebac")
    return (24,35),(39,35),(32,44),"#93535a"


portraits = run_path(str(HERE/"prepare-character-portraits.py"))
portraits["paint"]("elf-messenger",portrait)
portrait_path = PROJECT/"art/dialogue/elf-messenger-portrait.png"
sheet = Image.open(portrait_path).convert("RGBA")
# Keep the dialogue atlas layout and mouth phonemes while giving Gilius his own expressions.
for mood in range(3):
    for state in range(3):
        layer = Image.new("RGBA",(64,64))
        d = ImageDraw.Draw(layer)
        for x in (24,39):
            lift = 1 if mood == 1 and x == 39 else 0
            d.line([(x-3,31),(x-1,30-lift),(x+1,30-lift),(x+2,31)],fill="#854635")
            if state == 1:
                d.line([(x-3,36),(x-1,35),(x+1,35),(x+3,36)],fill="#593647")
            else:
                d.polygon([(x-3,35),(x-2,33),(x+1,33),(x+3,35),(x+3,37),
                           (x+1,38),(x-2,38),(x-3,37)],fill="#fff1d7")
                d.line([(x-3,35),(x-2,33),(x+1,33),(x+3,34)],fill="#633b44")
                iris = x + int(state == 2)
                d.rounded_rectangle((iris-1,34,iris+1,37),radius=1,fill="#436657")
                d.point((iris,35),fill=INK)
                d.point((iris-1,34),fill="#fff1d7")
        sheet.paste(layer,((state+1)*64,mood*64))
    layer = Image.new("RGBA",(64,64))
    d = ImageDraw.Draw(layer)
    d.line([(28,43),(30,45),(34,45),(36,43+int(mood==2))],fill="#93535a")
    d.line([(31,44),(33,44)],fill="#ffe0b6")
    sheet.paste(layer,(256,mood*64))
sheet.save(portrait_path)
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
sleigh.save(ART/"magic-sleigh.png")
