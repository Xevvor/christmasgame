"""Bake the Lithuanian inscriptions at two texels per world pixel."""
from pathlib import Path
import unicodedata

from PIL import Image, ImageChops, ImageDraw, ImageFont

PROJECT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star"
ART = PROJECT / "art/cartoon/signs"
# Single source for the wording. IDs match the interactable signposts.
SIGNS = {
    "crossroads": ("east", "Labanoro girios pakraštys", "Į rytus pro žibintus"),
    "east_exit": ("east", "Labanoro girios pakraštys", "Toliau – girios takai"),
    "return": ("west", "Žiemos kryžkelė", "Atgal palei miško pakraštį"),
    "bypass": ("east", "Šiaurinis takas", "Į šiaurės rytus – mažiau pusnių"),
    "old_spruce": ("plain", "Senoji eglė", "Čia vėl susitinka abu takai"),
    "cave_route": ("west", "Varveklių ola", "Pro olą į Užburtą eglių mišką"),
    "timber": ("plain", "Užburtas eglių miškas", "Atviras takas pro Varveklių olą"),
}
# Seven-row capitals with hand-cut counters, sloping strokes and variable widths.
CAPITALS = {
    "A":"01110/11011/11011/11111/11011/11011/11011",
    "B":"11110/11011/11011/11110/11011/11011/11110",
    "C":"01111/11000/11000/11000/11000/11000/01111",
    "E":"11111/11000/11000/11110/11000/11000/11111",
    "G":"01111/11000/11000/11011/11011/11011/01111",
    "I":"111/010/010/010/010/010/111",
    "J":"00111/00011/00011/00011/00011/11011/01110",
    "K":"11011/11010/11100/11100/11010/11011/11011",
    "L":"1100/1100/1100/1100/1100/1100/1111",
    "M":"10001/11011/11111/10101/10001/10001/10001",
    "N":"11001/11001/11101/10101/10111/10011/10011",
    "O":"01110/11011/11011/11011/11011/11011/01110",
    "P":"11110/11011/11011/11110/11000/11000/11000",
    "R":"11110/11011/11011/11110/11100/11010/11011",
    "S":"01111/11000/11000/01110/00011/00011/11110",
    "T":"11111/00100/00100/00100/00100/00100/00100",
    "U":"11011/11011/11011/11011/11011/11011/01110",
    "V":"11011/11011/11011/11011/11011/01010/00100",
    "Y":"11011/11011/01010/00100/00100/00100/00100",
    "Z":"11111/00011/00010/00100/01000/11000/11111",
    " ":"000/000/000/000/000/000/000",
}


def cut_title(draw, text, center, top):
    letters = [unicodedata.normalize("NFD", ch) for ch in text.upper()]
    widths = [len(CAPITALS[letter[0]].split("/")[0]) for letter in letters]
    x = center - (sum(widths) * 2 + (len(widths) - 1) * 2) // 2
    for letter, width in zip(letters, widths):
        for row, pattern in enumerate(CAPITALS[letter[0]].split("/")):
            for column, cell in enumerate(pattern):
                if cell == "1":
                    px, py = x + 2 * column, top + 3 * row
                    draw.rectangle((px, py, px + 1, py + 2), fill=255)
        middle = x + width
        for accent in letter[1:]:
            if accent == "\u030c":  # caron
                draw.line([(middle - 3, top - 5), (middle - 1, top - 3),
                           (middle, top - 3), (middle + 2, top - 5)], fill=255, width=2)
            elif accent == "\u0307":  # dot
                draw.rectangle((middle - 1, top - 5, middle, top - 4), fill=255)
            elif accent == "\u0328":  # ogonek
                draw.line([(middle + 1, top + 20), (middle - 1, top + 23),
                           (middle + 1, top + 23)], fill=255)
            else:
                raise ValueError(f"Unmapped title accent {accent!r}")
        x += width * 2 + 2


def engrave(board, mask, tone):
    # The inset lip is one texel deep. The floor retains the source grain.
    lip = ImageChops.subtract(ImageChops.offset(mask, 0, 1), mask)
    board.paste(Image.blend(board, Image.new("RGBA", board.size, "#f0bc86"), .53), (0, 0), lip)
    board.paste(Image.blend(board, Image.new("RGBA", board.size, "#201319"), tone), (0, 0), mask)


def bake(key, direction, title, detail):
    master = Image.open(ART / f"{direction}.png").convert("RGBA")
    board = master.resize((424, 186), Image.Resampling.NEAREST)
    center = {"east": 195, "west": 234, "plain": 209}[direction]
    mask = Image.new("L", board.size)
    cut_title(ImageDraw.Draw(mask), title, center, 57)
    if mask.getbbox()[0] < center - 145 or mask.getbbox()[2] > center + 145:
        raise ValueError(f"Title exceeds the carving face: {title}")
    engrave(board, mask, .87)
    font = ImageFont.truetype(PROJECT / "art/dialogue/IBMPlexSans.ttf", 19)
    font.set_variation_by_axes([550])
    detail_mask = Image.new("L", board.size)
    if font.getlength(detail) > 280:
        raise ValueError(f"Description exceeds the carving face: {detail}")
    ImageDraw.Draw(detail_mask).text((center, 98), detail, anchor="ms", font=font, fill=255)
    engrave(board, detail_mask, .84)
    board.save(ART / f"carved-{key}.png")


for sign_id, inscription in SIGNS.items():
    bake(sign_id, *inscription)
