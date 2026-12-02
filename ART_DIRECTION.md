# Approved cartoon art direction

The cartoon pixel-art direction was approved for v0.0.4. Continue using the existing character designs, terrain palette, and pixel scale. Winter Crossing uses the silhouettes of a Christmas picture book at a small game scale. Indigo outlines, rounded snow caps, lavender-blue shadows, plum dirt, and warm amber accents define the palette. The Traveler wears a wide blue ushanka and coral scarf. Elin has a tall pointed hood, round spectacles, and wide berry parka. Mika has a tilted teal hat, ochre jacket, and side satchel.

| Asset | Specification |
| --- | --- |
| Character sheets | 216×128 PNG. Four rows ordered down, right, up, left. Each has three idle and six walk frames, on a 24×32 frame grid. |
| Diagonal sheets | Separate 216×128 PNGs. Rows are southeast, northeast, northwest, southwest. Pixel clusters redraw the face, side of the hat or hood, and coat shading over the original stride shapes. |
| Terrain | 256×64 PNG. Four variants of 16 snow/dirt corner masks on a 16×16 tile grid. |
| Pine and spruce | Each is a 216×44 alpha PNG with six 36×44 frames. The lower six rows stay fixed through all frames. |
| Props | Transparent lantern, shrub, rock, stump, sign, and snowdrift. Sized from 13×10 to 20×25. |
| Display | 384×216 internal viewport with nearest filtering and integer scaling. |

The poses were cropped, alpha-thresholded, and palette-quantized. The v0.0.3 walk cycles use six poses with alternating support feet, lifted swing feet, and a one-pixel body movement. Side poses have a centered coat and shorter trailing scarf. Three idle poses hold the feet in place while the torso and scarf settle. Each final frame has a connected silhouette. The wind frames progress through small canopy leans with an anchored trunk. Independent phase and speed keep the trees from moving in unison.

Dialogue plaques use asymmetric cut wood, a small overlapping Pixelify Sans name tab, brass accents, and folded cream parchment with plum ink. A short wooden connector joins the octagonal portrait frame on the right. Elin retains her pointed berry hood, spectacles and teal scarf. Mika retains his tilted teal cap, coral scarf, ochre coat and satchel strap. Each portrait uses 64×64 base and expression cels displayed at 48×48 logical pixels.

The dialogue frame uses stepped pixel strips, top-left highlights and worn lower rails. A small stepped parchment keycap floats on a 1.55-second cycle after a page finishes and displays the primary interaction binding. The choice list has a separately animated parchment highlight and a carved gold star on the primary objective topic. IBM Plex Sans uses a fixed two glyph-raster pixels per logical world pixel, with greyscale antialiasing and nearest sampling. Dialogue uses a 21 px layout size at half scale. Portraits keep their rendering. The full page determines the frame dimensions before text appears.

Labanoro girios pakraštys has an independently painted blue-gray floor, compacted snow trails, shaded spruce beds and restrained sideways flurries. Its cool foliage and enclosed ancient spruce clearing contrast with the bright crossing. A single landmark lantern marks the roots. Deep bands of snow spread from the trail shoulder and use layered blue ridges whose alpha also controls the slowdown. Distinct atmospheres require their own palettes, composition, and gameplay identity. A path change or extra props alone is insufficient.

Directional signs use one native-pixel illustration at two scales. The full-size arrow or plain plank preserves the world sign silhouette and reveals snow clumps, wood grain, nails and icicles. Dark carved lettering has a restrained warm lower lip, offset by one glyph-raster pixel. Dialogue names are centered in a separate region beside the star. The interaction key sits inside a reserved parchment margin with room to float.

## Rebuild

From the repository root, run `agent-tools/cartoon/prepare-cartoon.ps1`. The built-in image generation outputs are stored under `agent-tools/cartoon/source`, with prompts in [GENERATION.md](agent-tools/cartoon/GENERATION.md). Open the project so Godot imports the PNGs. To regenerate the TileSet and trail layout, close the scene or keep it saved before running the standalone bake script.

```powershell
godot --headless --path GodotFiles/shattered-star --import
godot --headless --path GodotFiles/shattered-star --script "$PWD/agent-tools/cartoon/bake-crossing.gd"
godot --headless --path GodotFiles/shattered-star --script "$PWD/agent-tools/cartoon/check-sprites.gd"
```

The bake writes the scene's terrain layer. Only run it when you intend to replace hand-edited terrain with the scripted trail. The sprite check also produces contact sheets. The original source art and preparation pipeline remain under `agent-tools`.

The diagonal sheets are built separately from the approved cardinal sheets. Run `uv run --no-project --with pillow python agent-tools/cartoon/prepare-diagonals.py` from the repository root.

Rebuild the portrait atlases with `uv run --no-project --with pillow python agent-tools/cartoon/prepare-portraits.py`.
