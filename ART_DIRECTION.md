# Approved cartoon art direction

The cartoon pixel-art direction was approved for v0.0.4. Continue using the existing character designs, terrain palette, and pixel scale. Winter Crossing uses the silhouettes of a Christmas picture book at a small game scale. Indigo outlines, rounded snow caps, lavender-blue shadows, plum dirt, and warm amber accents define the palette. The Traveler wears a wide blue ushanka and coral scarf. Elin has a tall pointed hood, round spectacles, and wide berry parka. Mika has a tilted teal hat, ochre jacket, and side satchel.

| Asset | Specification |
| --- | --- |
| Character sheets | 216×128 PNG. Four rows ordered down, right, up, left. Each has three idle and six walk frames, on a 24×32 frame grid. |
| Terrain | 256×64 PNG. Four variants of 16 snow/dirt corner masks on a 16×16 tile grid. |
| Pine and spruce | Each is a 216×44 alpha PNG with six 36×44 frames. The lower six rows stay fixed through all frames. |
| Props | Transparent lantern, shrub, rock, stump, sign, and snowdrift. Sized from 13×10 to 20×25. |
| Display | 384×216 internal viewport with nearest filtering and integer scaling. |

The poses were cropped, alpha-thresholded, and palette-quantized. The v0.0.3 walk cycles use six poses with alternating support feet, lifted swing feet, and a one-pixel body movement. Side poses have a centered coat and shorter trailing scarf. Three idle poses hold the feet in place while the torso and scarf settle. Each final frame has a connected silhouette. The wind frames progress through small canopy leans with an anchored trunk. Independent phase and speed keep the trees from moving in unison.

## Rebuild

From the repository root, run `agent-tools/cartoon/prepare-cartoon.ps1`. The built-in image generation outputs are stored under `agent-tools/cartoon/source`, with prompts in [GENERATION.md](agent-tools/cartoon/GENERATION.md). Open the project so Godot imports the PNGs. To regenerate the TileSet and trail layout, close the scene or keep it saved before running the standalone bake script.

```powershell
godot --headless --path GodotFiles/shattered-star --import
godot --headless --path GodotFiles/shattered-star --script "$PWD/agent-tools/cartoon/bake-crossing.gd"
godot --headless --path GodotFiles/shattered-star --script "$PWD/agent-tools/cartoon/check-sprites.gd"
```

The bake writes the scene's terrain layer. Only run it when you intend to replace hand-edited terrain with the scripted trail. The sprite check also produces contact sheets. The original source art and preparation pipeline remain under `agent-tools`.
