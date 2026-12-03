"""Two individually drawn 12×22 parchment curls."""
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "GodotFiles/shattered-star/art/cartoon"
PALETTE = {
    "o": "#674538", "d": "#4c2b2c", "s": "#a06c4e", "m": "#c29161",
    "p": "#dfb984", "h": "#f0d7a7", "l": "#fff0c1",
}
LEFT = (
    "...oooooo...", "..olllmhoo..", ".ohmddddmoo.", ".ohddddsmpo.",
    ".oohpsmplpo.", "..olhhhlhpo.", "..omlhhpmso.", "..oplhhsmoo.",
    "..oplhhpmo..", "..oplhhpmo..", "..oplhhpmo..", "..oplhhpmo..",
    "..olhhhpmo..", "..olhhhpmo..", ".omlhhhpmo..", ".oplhhhpmoo.",
    ".olhhhpmmso.", ".olhhhpmsso.", ".omlhpmsso..", "..omphmsoo..",
    "...ooomoo...", ".....oo.....",
)
RIGHT = (
    "....ooooo...", "..oohmllho..", ".oopmdddmho.", ".opmpsdddho.",
    ".olhmpsohoo.", ".oplhhhhlo..", ".osmpmhlho..", "..omphhlho..",
    "..omphhlho..", "..omphhlho..", "..omphlhpo..", "..omphlhpo..",
    "..omphlhpo..", "..osphlhpo..", "..omphlhpo..", ".oomphhlpo..",
    ".osmphhhpo..", ".osmphhhpo..", "..osmphlmo..", "..oomphmoo..",
    "....ooooo...", "............",
)
for name, rows in [("left", LEFT), ("right", RIGHT)]:
    image = Image.new("RGBA", (12, 22))
    for y, row in enumerate(rows):
        if len(row) != 12:
            raise ValueError(f"{name} row {y} has {len(row)} pixels")
        for x, pixel in enumerate(row):
            if pixel in PALETTE:
                image.putpixel((x, y), tuple(bytes.fromhex(PALETTE[pixel][1:])) + (255,))
    image.save(OUT / f"scroll-curl-{name}.png")
