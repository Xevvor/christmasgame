"""Paint the four winter silhouettes and their native-resolution motion cels."""
from dataclasses import dataclass
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps

ART = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon"
INK = "#29233d"
FUR = "#ebceaf"

@dataclass(frozen=True)
class Costume:
    coat: tuple
    trim: str
    skin: tuple
    cap: tuple
    hair: str
    shoulder: int
    hem: int
    torso_top: int
    hem_y: int

CAST = {
    "traveler": Costume(("#504061","#645173","#82708c"),"#df7a78",
        ("#c88076","#f6bb95"),("#283253","#3e527b","#67799d"),"#313a5c", 6,5,16,24),
    "ruta": Costume(("#344c66","#4a6d83","#759497"),"#d88e82",
        ("#ba7066","#edac91"),("#523751","#7f5477","#ba86a2"),"#bd7156", 5,7,17,26),
    "elin": Costume(("#65354d","#93465c","#c07178"),"#ebbf90",
        ("#cc887e","#f6c3a5"),("#5c304c","#864560","#c4727b"),"#d8a19a", 5,7,16,26),
    "mika": Costume(("#774b49","#b87855","#d49f6f"),"#e18970",
        ("#ad645c","#e5a487"),("#294c56","#427a7e","#76aaa4"),"#573b51", 7,6,16,24),
}

# Player: roll onto a rounded boot, compress, then lift the trailing heel.
PLAYER_STEPS = [(5, 0), (2, 0), (-2, 0), (-5, 1),
                (-4, 3), (-2, 4), (1, 3), (4, 1)]
PLAYER_BOB = [0, 1, 0, -1, 0, 1, 0, -1]
# Villagers: a low toe clearance and near-level shoulders keep the pace casual.
NPC_STEPS = [(4, 0), (0, 0), (-4, 0), (-3, 1), (0, 2), (3, 1)]
NPC_BOB = [0, 0, 1, 0, 0, 1]
TRAVEL = {"right": (1, 0), "down": (0, 1), "up": (0, -1),
          "down_right": (.707, .707), "up_right": (.707, -.707)}
FRAME_HEIGHT = 38

def head(d, name, outfit, face, shift, y):
    x=12+shift
    shade, light=outfit.skin
    low, mid, high=outfit.cap
    def poly(points, fill, border=None):
        d.polygon([(x+a,y+b) for a,b in points], fill=fill, outline=border)
    if name=="elin":
        poly([(-8,8),(-7,1),(-5,-4),(0,-8),(4,-6),(7,-2),(8,5),
              (7,10),(3,12),(-5,11)],mid,INK)
        poly([(-6,4),(-4,-3),(0,-7),(3,-5),(4,-2),(-2,0),(-4,6)],high)
        d.ellipse((x-2,y-8,x+2,y-5),fill=FUR,outline=INK)
    elif name=="ruta":
        poly([(-8,7),(-8,1),(-5,-3),(2,-5),(6,-3),(8,1),(8,6),(5,9),(-5,9)],mid,INK)
        poly([(-6,2),(-4,-2),(2,-4),(6,-2),(6,0),(0,0),(-4,2)],high)
        for side in (-1,1):
            if face=="right" and side==1:
                continue
            d.line([(x+side*5,y+5),(x+side*6,y+9),(x+side*5,y+13)],fill=INK,width=4)
            d.line([(x+side*5,y+6),(x+side*6,y+9),(x+side*5,y+12)],fill=outfit.hair,width=2)
            d.point((x+side*5,y+11),fill="#edbc89")
    elif name=="mika":
        poly([(-8,5),(-8,0),(-5,-4),(0,-5),(3,-8),(5,-7),(5,-4),
              (8,-1),(8,5),(5,8),(-5,8)],mid,INK)
        poly([(-6,2),(-4,-1),(0,-2),(3,-5),(6,-2),(6,0),(1,0),(-3,2)],high)
        d.line((x-5,y+3,x+5,y+2),fill=low,width=2)
    else:
        poly([(-8,8),(-8,0),(-5,-4),(0,-5),(5,-4),(8,-1),(8,7),(6,10),
              (3,10),(3,5),(-4,6),(-4,10),(-7,10)],mid,INK)
        poly([(-6,0),(-4,-3),(1,-4),(6,-2),(5,0),(0,-1),(-4,1)],high)
        d.point((x-5,y+4),fill=high)
        d.point((x+6,y+3),fill=high)

    if face in ("up","up_right"):
        poly([(-6,4),(-4,2),(4,2),(6,5),(5,9),(1,11),(-4,10)],outfit.hair,INK)
        poly([(-5,5),(-2,4),(1,5),(5,4),(3,7),(-2,8),(-4,9)],low if name!="ruta" else "#e49973")
        if face=="up_right" and name!="elin":
            d.point((x+6,y+7),fill=shade)
        return
    if face=="right":
        poly([(-4,3),(3,2),(6,4),(6,6),(8,7),(6,8),(5,11),(0,12),(-4,9)],shade,INK)
        poly([(-1,4),(4,4),(5,6),(6,7),(4,8),(4,10),(0,10),(-2,8)],light)
        eyes=[(3,6)]
    else:
        poly([(-6,5),(-4,2),(2,2),(6,4),(6,7),(5,10),(2,12),(-2,12),(-5,10)],shade,INK)
        poly([(-4,5),(-2,3),(3,3),(5,5),(5,8),(3,10),(-2,10),(-4,8)],light)
        eyes=[(-2,6),(2 if face=="down" else 3,6)]
    if name in ("traveler","ruta"):
        poly([(-5,4),(-4,2),(2,1),(5,3),(3,4),(1,3),(-1,5),(-3,4)],outfit.hair)
    for ex,ey in eyes:
        if name=="elin":
            d.ellipse((x+ex-2,y+ey-2,x+ex+2,y+ey+2),outline="#674559")
            d.point((x+ex-1,y+ey-1),fill=FUR)
        d.line((x+ex,y+ey,x+ex,y+ey+1),fill=INK)
    if name=="elin" and len(eyes)==2:
        d.point((x,y+6),fill="#674559")
    if face!="right":
        d.point((x-4,y+8),fill=shade)
    d.point((x+(4 if face=="right" else 1),y+9),fill="#a65a61")

def walking_cel(name, direction, column):
    outfit=CAST[name]
    mirror=direction in ("left","up_left","down_left")
    if mirror:
        direction=direction.replace("left","right")
    horizontal=1 if "right" in direction else 0
    side=direction=="right"
    back=direction.startswith("up")
    walk=column>=3
    frame=column-3 if walk else 0
    active = name == "traveler"
    steps = PLAYER_STEPS if active else NPC_STEPS
    bob = PLAYER_BOB if active else NPC_BOB
    half_cycle = len(steps)//2
    rise = bob[frame] if walk else (1 if column==2 else 0)
    im=Image.new("RGBA",(24,FRAME_HEIGHT))
    d=ImageDraw.Draw(im)
    low, mid, high=outfit.coat
    top=outfit.torso_top+rise
    hem=outfit.hem_y+rise
    midx=12+(1 if side else 0)
    if walk:
        forward_x, forward_y = TRAVEL[direction]
        feet = []
        for leg, sign in enumerate((-1, 1)):
            reach, lift = steps[(frame+leg*half_cycle)%len(steps)]
            hip_x = (12 if side else midx) + sign*(1 if side else 2)
            sole_x = hip_x + round(reach*forward_x)
            # Camera depth staggers the two boots even during a passing pose.
            ground_y = (30 if side else 29) + sign*horizontal
            sole_y = ground_y + round(reach*forward_y) - lift
            feet.append((sole_y+lift, leg, hip_x, sole_x, sole_y))

        for _, leg, hip_x, x, y in sorted(feet):
            bent = active and y < 28
            knee_x = round((hip_x+x)/2) + (round(forward_x) if bent else 0)
            knee_y = min(hem + 2, y - 2)
            d.line([(hip_x,hem-2),(knee_x,knee_y),(x,y-1)],fill=INK,width=4)
            toe = 2 if horizontal else 1
            d.polygon([(x-2,y-2),(x+1,y-2),(x+toe,y-1),(x+toe,y),
                       (x-2,y),(x-3,y-1)],fill=INK)
            d.line((x-1,y-2,x+1,y-2),fill=("#74677a" if leg else "#51465e"))
            d.point((x+(1 if horizontal else 0),y-1),fill="#ae8d87")
    else:
        for leg in (0,1):
            x=midx+(-2 if leg==0 else 2)
            y=30 if side else 29
            d.line((x,hem-1,x,y-1),fill=INK,width=4)
            d.polygon([(x-2,y-2),(x+1,y-2),(x+(2 if side else 1),y),
                       (x-2,y),(x-3,y-1)],fill=INK)
            d.line((x-1,y-2,x+1,y-2),fill=("#74677a" if leg else "#51465e"))
            d.point((x+(1 if side else 0),y-1),fill="#ae8d87")
    shoulder=outfit.shoulder-(1 if side else 0)
    breadth=outfit.hem-(2 if side else 0)
    d.polygon([(midx-shoulder,top+1),(midx-3,top-2),(midx+3,top-2),
        (midx+shoulder,top+1),(midx+breadth,hem-1),(midx+breadth-1,hem+1),
        (midx-breadth+1,hem+1),(midx-breadth,hem-1)],fill=mid,outline=INK)
    d.line([(midx-shoulder+1,top+2),(midx-3,top),(midx+1,top+1)],fill=high,width=2)
    d.line((midx-breadth+2,hem-1,midx+breadth-2,hem-1),fill=low,width=2)
    if back:
        d.line((midx,top+2,midx,hem-2),fill=low)
        if name=="traveler":
            d.rounded_rectangle((midx-4,top+3,midx+4,hem-1),radius=2,fill="#554457",outline=INK)
            d.line((midx-2,top+4,midx+2,top+4),fill="#a27c6d")
    else:
        seam=midx+(2 if horizontal else 0)
        d.line((seam,top+2,seam,hem-2),fill=low)
        for y in range(top+4,hem-1,3):
            d.point((seam-1,y),fill=FUR)
    if name=="elin":
        d.line((midx-breadth+1,hem-1,midx+breadth-1,hem-1),fill=FUR)
    elif name=="ruta":
        d.line((midx-breadth+2,hem-2,midx+breadth-2,hem-2),fill="#8caaa9")
    elif name=="mika":
        d.line([(midx+4,top-1),(midx+2,top+4),(midx-3,top+7)],fill="#614357",width=2)
        d.rounded_rectangle((midx-6,top+5,midx-2,top+9),radius=1,fill="#936674",outline=INK)
    for arm in (0,1):
        if side and arm==0:
            continue
        swing=steps[(frame+(1-arm)*half_cycle)%len(steps)][0] if walk else 0
        sign=-1 if arm==0 else 1
        x=midx+sign*(shoulder-1)
        forward_x, forward_y = TRAVEL[direction]
        end_x = x + (0 if side else sign)
        end_y = top+6
        if walk and active:
            end_x += round(swing*forward_x*.46)
            end_y += round(swing*forward_y*.32) - (1 if swing > 1 else 0)
        elif walk:
            end_x = min(20, end_x + round(swing*forward_x*.20))
            end_y += round(swing*forward_y*.18)
        end = (end_x, end_y)
        d.line([(x,top+2),(end[0],end[1]-1),end],fill=INK,width=4)
        d.line([(x,top+2),(end[0],end[1]-1)],fill=low if arm==1 else high,width=2)
        d.point(end,fill=outfit.trim if name=="elin" else mid)
    head(d,name,outfit,direction,2 if side else horizontal,9+max(0,rise))
    # The loose end trails the body rise by one cel.
    lag=bob[(frame-1)%len(bob)] if walk else (1 if column else 0)
    x=12+(2 if horizontal else 0)
    y=19+rise
    d.line([(x-5,y-1),(x-2,y),(x+2,y),(x+5,y-1)],fill=INK,width=3)
    d.line([(x-5,y-1),(x-2,y),(x+2,y),(x+5,y-1)],fill=outfit.trim,width=2)
    if name!="elin":
        tail_x=x-5 if side or back else x+4
        d.line([(tail_x,y),(tail_x-1 if side else tail_x+1,y+3),
                (tail_x-2 if side else tail_x+1,y+4+lag)],fill=INK,width=3)
        d.line([(tail_x,y),(tail_x-1 if side else tail_x+1,y+3),
                (tail_x-2 if side else tail_x+1,y+4+lag)],fill=outfit.trim,width=1)
    return ImageOps.mirror(im) if mirror else im

def paint(name):
    for diagonal, directions in enumerate((
        ("down","right","up","left"),("down_right","up_right","up_left","down_left")
    )):
        columns = 3 + len(PLAYER_STEPS if name == "traveler" else NPC_STEPS)
        im=Image.new("RGBA",(24*columns,4*FRAME_HEIGHT))
        for row,direction in enumerate(directions):
            for column in range(columns):
                im.paste(walking_cel(name,direction,column),(24*column,FRAME_HEIGHT*row))
        stem=name+("-diagonal" if diagonal else "")
        if name=="ruta":
            stem="town/ruta"+("-diagonals" if diagonal else "")
        im.save(ART/(stem+".png"))

if __name__=="__main__":
    for character in CAST:
        paint(character)
