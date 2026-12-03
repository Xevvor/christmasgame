"""Town architecture at native resolution. Draw the roof structure before its snow."""
from math import sin
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon/town"
INK = "#30263f"
WOOD = "#91646b"
SHADE = "#674a60"
TIMBER = "#55394f"
SNOW = "#f4e8e9"
COLD = "#d9d3e6"
LIP = "#a9a7c7"
AMBER = "#ffdaa0"


class Building:
    def __init__(self, size):
        self.image = Image.new("RGBA", size)
        self.d = ImageDraw.Draw(self.image)

    def wall(self, bounds, side=10, stone="#7b6b81", plaster=False):
        x, y, right, base = bounds
        d = self.d
        d.polygon([(right-1,y),(right+side,y-7),(right+side,base-7),(right,base)], fill=SHADE, outline=INK)
        d.line([(right,base-2),(right+side-1,base-8)], fill="#958096",width=2)
        for row in range(y+4,base-5,5):
            d.line([(right,row),(right+side-1,row-6)],fill=TIMBER)
        d.rectangle(bounds, fill=INK)
        d.rectangle((x+1,y+1,right-1,base-4), fill="#c6a19b" if plaster else WOOD)
        if not plaster:
            for row in range(y+5,base-4,5):
                d.line((x+1,row,right-1,row),fill=TIMBER)
                d.line((x+2,row+1,right-3,row+1),fill="#ab7f80")
        for post in (x+2,right-3):
            d.line((post,y,post,base-4),fill=TIMBER,width=3)
            d.line((post+1,y,post+1,base-4),fill="#74505e")
        d.line((x+1,base-3,right-1,base-3),fill=stone,width=3)
        for seam in range(x+6,right-1,8):
            d.line((seam,base-3,seam-1,base-1),fill="#55475d")
        for edge in (x+1,right-7):
            d.polygon([(edge,base-1),(edge+2,base-3),(edge+5,base-3),(edge+8,base),
                       (edge+7,base+1),(edge,base+1)],fill=LIP)
            d.line((edge+2,base-2,edge+5,base-2), fill=SNOW)

    def roof(self, ridge_left, ridge_right, eave_left, eave_right, far=8, phase=0, hip=None):
        """Project tile courses and snow onto the same two sloping planes."""
        d = self.d
        a,b,c,e = ridge_left,ridge_right,eave_right,eave_left
        back = [(a[0]+7,a[1]+far),(b[0]+7,b[1]+far)]
        d.polygon([a,b,*reversed(back)],fill="#655064",outline=INK)
        d.polygon([(a[0]+3,a[1]+1),(b[0]-1,b[1]+1),
                   (back[1][0]-2,back[1][1]-1),(back[0][0]+1,back[0][1]-2)],fill=LIP)

        def xy(u, v):
            left = (a[0]+(e[0]-a[0])*v, a[1]+(e[1]-a[1])*v)
            right = (b[0]+(c[0]-b[0])*v, b[1]+(c[1]-b[1])*v)
            return tuple(round(l+(r-l)*u) for l,r in zip(left,right))

        if hip:
            d.polygon([b,hip,c], fill="#705065",outline=INK)
            d.polygon([(b[0]+1,b[1]+2),(hip[0]-1,hip[1]+1),(c[0]-2,c[1]-3),
                       (c[0]-3,c[1]-8),(b[0]+6,b[1]+7)],fill=LIP)
            d.line([(b[0]+4,b[1]+4),(hip[0]-3,hip[1]+1),(c[0]-3,c[1]-7)],fill=COLD,width=2)
        d.polygon([a,b,c,e],fill="#865868",outline=INK)
        for row in range(1,7):
            v=row/7
            d.line([xy(0,v),xy(1,v)], fill="#603e54")
            for column in range(1,7):
                u=(column+.25*(row%2))/7
                d.line([xy(u,v),xy(u,v+.073)],fill="#6b475a")
        d.polygon([e,c,(c[0]-1,c[1]+4),(e[0]+2,e[1]+5)],fill=INK)
        d.line((e[0]+4,e[1]+2,c[0]-3,c[1]+2),fill="#ac7880")
        # Uneven snow line follows one plane. Offset bevel remains attached.
        drift = [.81,.90,.86,.92,.86,.76,.80,.85,.82,.75,.81,.76,.68]
        irregular = [xy(i/12,max(.38,min(.94,v+.08*sin(i*.88+phase)))) for i,v in enumerate(drift)]
        top = [xy(.017,.015),xy(.27,.025),xy(.52,.018),xy(.82,.029),xy(.978,.04)]
        d.polygon(top+list(reversed(irregular)),fill=LIP)
        edge = [(x,y-3) for x,y in irregular]
        d.polygon(top+list(reversed(edge)),fill=COLD)
        white = [xy(i/12,max(.24,v-.18)) for i,v in enumerate(drift)]
        d.polygon(top+list(reversed(white)),fill=SNOW)
        d.line([xy(.09,.18),xy(.27,.12),xy(.43,.16)],fill="#fff2ed")
        d.line([xy(.63,.34),xy(.77,.37),xy(.89,.46)],fill="#eaddE5")

    def chimney(self,x,y):
        d=self.d
        d.polygon([(x,y+3),(x+8,y),(x+12,y+2),(x+12,y+15),(x+5,y+18),(x,y+15)],fill=INK)
        d.polygon([(x+1,y+5),(x+6,y+5),(x+6,y+15),(x+1,y+14)],fill="#9a6879")
        d.line((x+2,y+9,x+5,y+9),fill="#714b63")
        d.polygon([(x-1,y+2),(x+2,y),(x+8,y-1),(x+13,y+1),(x+11,y+4),
                   (x+6,y+3),(x+2,y+5),(x,y+4)],fill=COLD)
        d.line((x+1,y+1,x+10,y),fill=SNOW)

    def window(self,x,y,width=10,height=10,lit=True):
        d=self.d
        d.rectangle((x-2,y-2,x+width+1,y+height+2),fill=TIMBER)
        d.rectangle((x,y,x+width-1,y+height-1),fill="#bb8059" if lit else "#554a65")
        d.rectangle((x+1,y+1,x+width-2,y+height-2),fill=AMBER if lit else "#858093")
        d.line((x+width//2,y,x+width//2,y+height-1),fill="#865763")
        d.line((x-1,y+height,x+width+1,y+height),fill="#c39583")
        d.line((x,y+height+1,x+width,y+height+1),fill=LIP)

    def door(self,x,y,base,width=13,wreath=False):
        d=self.d
        d.polygon([(x-2,base),(x-2,y),(x+1,y-2),(x+width-1,y-2),(x+width+1,y),(x+width+1,base)],fill=INK)
        d.rectangle((x,y,x+width-1,base-1),fill="#ae7966")
        d.line((x,y,x,base-1),fill="#855767",width=2)
        d.line((x+4,y,x+4,base-1),fill="#8d6061")
        d.point((x+width-3,base-8),fill=AMBER)
        d.polygon([(x-3,base),(x+width+2,base),(x+width+4,base+3),(x-4,base+3)],fill=INK)
        d.line((x-2,base+1,x+width+2,base+1),fill="#b68e87")
        if wreath:
            d.ellipse((x+3,y+1,x+9,y+7),outline="#35555c",width=2)
            d.point((x+6,y+6),fill="#dd7776")

    def save(self,name,folder=OUT):
        self.image.save(folder / (name+".png"))


def cottage():
    b=Building((68,68))
    b.wall((8,32,55,62),side=9)
    b.roof((15,10),(53,10),(2,36),(64,35),phase=.3)
    b.chimney(45,4)
    b.window(16,44,10,10)
    b.door(34,42,62,wreath=True)
    b.d.line((11,41,52,41),fill="#563a50")
    return b


def lodge():
    b=Building((88,78))
    b.wall((9,29,71,72),side=12,plaster=True)
    b.d.rectangle((12,49,68,67),fill=WOOD)
    b.d.line((11,48,70,48),fill=TIMBER,width=3)
    b.d.line([(12,34),(23,48),(36,33),(49,48),(63,33),(69,42)],fill=TIMBER,width=2)
    b.roof((19,7),(64,7),(4,30),(77,35),phase=1.6,hip=(87,24))
    b.chimney(60,4)
    for x in (20,48):
        b.window(x,33,12,10)
    b.window(19,54,10,9)
    b.window(54,52,10,12)
    b.door(36,52,72,width=12)
    return b


def hall():
    b=Building((106,84))
    b.wall((8,33,87,77),side=13,plaster=True)
    b.d.line((10,47,85,47),fill=TIMBER,width=4)
    b.d.rectangle((11,50,85,72),fill=WOOD)
    b.roof((15,18),(88,18),(2,38),(102,37),phase=2.8)
    # A raised central monitor gives the hall light above its entrance.
    b.d.polygon([(30,26),(30,14),(72,14),(74,25),(67,27),(34,28)],fill=TIMBER,outline=INK)
    for x in (37,48,59):
        b.d.rectangle((x,19,x+5,23),fill="#dca079")
        b.d.point((x+1,19),fill=AMBER)
    b.roof((39,5),(65,5),(27,17),(76,17),far=3,phase=3.0)
    b.chimney(78,5)
    b.window(16,54,16,12)
    b.window(64,54,16,12)
    b.door(43,54,77,width=14,wreath=True)
    # A canopy supported by posts. Its snow and eave follow the lean-to.
    d=b.d
    for x in (35,62):
        d.line((x,51,x,78),fill=INK,width=4)
        d.line((x,57,x,75),fill="#ac7e79")
        d.line((x,76,x+2,76),fill=LIP,width=2)
    b.roof((35,41),(62,41),(31,51),(67,52),far=2,phase=5.1)
    d.line([(36,56),(44,58),(51,56),(59,58),(62,57)],fill="#477472",width=2)
    d.point((46,58),fill="#d77d76")
    d.point((57,57),fill=AMBER)
    return b


def rear_cottage():
    b=Building((68,68))
    b.wall((8,36,55,62),side=9)
    b.roof((11,12),(55,12),(3,39),(62,39),phase=4.2)
    b.chimney(18,6)
    b.window(20,46,15,9,lit=False)
    b.d.line((15,57,51,57),fill="#aa7d79")
    b.d.line((44,47,44,55),fill=TIMBER,width=2)
    return b


def rear_workshop():
    b=Building((96,70))
    b.wall((19,28,76,63),side=13)
    b.roof((29,6),(68,6),(14,32),(84,32),phase=.9,hip=(94,23))
    b.chimney(61,1)
    b.window(53,42,18,8)
    # A low storage shed occupies the west bay with its own roof and wall.
    b.wall((5,45,36,64),side=8,stone="#806779")
    b.roof((13,32),(37,31),(1,47),(43,46),far=3,phase=5.8)
    b.d.line((9,53,33,53),fill="#ad7e7e")
    return b


if __name__ == "__main__":
    for name,painter in (
            ("cabin",cottage), ("lodge",lodge), ("hall",hall),
            ("cabin-rear",rear_cottage), ("workshop",rear_workshop)):
        painter().save(name)
