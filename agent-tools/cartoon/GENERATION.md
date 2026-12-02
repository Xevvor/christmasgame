# Built-in image generation inputs

## v0.0.6 final polish

`prepare-woodland-floor.py` joins the two existing trails and the spruce clearing with a single local packed-snow mask. It also draws the small northern wind lip. The sign artwork and sound are reused. The reader draws a dark engraving and a one-raster-pixel warm lower edge over the wood.

## v0.0.6 atmospheric pass

[prepare-woodland-floor.py](prepare-woodland-floor.py) draws the forest's 640×384 ground from the authored route and spruce layout, then produces three stepped alpha silhouettes for windblown snow. [prepare-signboards.py](prepare-signboards.py) draws the east, west and plain sign illustrations and synthesizes the opening sound. Both are original AI-assisted, code-authored assets.

## v0.0.6 forest refinement

[prepare-forest.py](prepare-forest.py) creates original AI-assisted, hand-authored pixel polygons for the ancient spruce, fallen log, root stone and three snowdrift textures. Drift alpha masks drive the existing half-speed rule. No external forest imagery or audio was added.

## v0.0.6 trail and interface

The forest trail reuses the existing atlas, spruce frames, lanterns and props. AI-assisted original artwork for the snowdrifts, frame edges, chevron and interaction bubble is drawn in Godot from hand-placed color strips. The current 64×64 portrait source cels were reused.

## v0.0.5 portrait refinement

[prepare-portraits.py](prepare-portraits.py) uses AI-assisted hand-authored pixel polygons and clusters, referencing the approved Elin and Mika sprite palettes and features. No external portrait images were used. Each 448×192 atlas has 64×64 cells. The first cell is the character base. Columns 1–3 hold open, blink and side-focus eye-and-brow layers for each mood. Column 4 holds a resting mouth per mood. Columns 5–6 contain the five shared speaking shapes. The frame artwork is drawn by the game. The approved locally synthesized [wooden syllable](../audio-previews/wooden-syllable.wav) is copied byte-for-byte into the runtime assets. The five-second preview stays in the tooling directory.

## v0.0.5 dialogue and diagonal art

The new diagonal sheets use AI-assisted pixel work in [prepare-diagonals.py](prepare-diagonals.py). The script uses the approved cardinal cels as the base for three-quarter head clusters, coat planes, and alternating boot highlights. The cardinal images and source generations remain separate. The plaque is drawn in Godot at the game pixel scale. The downloaded voice sample is filtered and enveloped by [prepare-dialogue-chirp.py](prepare-dialogue-chirp.py). Its source and the font license are recorded in [third-party asset credits](../../THIRD_PARTY_ASSETS.md).

## v0.0.4 and original inputs

v0.0.4 retains the approved cartoon character and environment assets. No images were generated for this maintenance release. All five originals are in `source/`. `style-study.png` was generated first and inspected at 1×. It was then attached as the style reference for the four remaining generations. All requests enabled transparent backgrounds.

## style-study.png

> Original production concept swatches for Shattered Star, a tiny 384x216 Christmas mystery game. A perfectly spaced 2 by 2 asset sheet, each isolated in its quadrant and surrounded by transparent padding: upper left small cartoon explorer front-facing, huge rounded midnight-blue ushanka cap, bright coral scarf curling left, wide peach face with dot eyes and short little navy boots; upper right one rounded tiered teal fir with pillowy cream snow caps, lavender-blue rim shadows and a visible dark trunk; bottom left a single square ground swatch divided between cream-blue snow and dusty mauve trampled trail with a chunky scalloped edge; bottom right miniature amber star lantern on a stout dark plum crooked wooden post. Original 16-bit pixel art made from deliberate 1-pixel clusters, no dithering. Distinct inky indigo outlines, robin egg cream snow, plum path, dusty turquoise evergreens, candle yellow and warm coral. Chunky playful storybook proportions. All forms facing a top-down three-quarter RPG camera consistently. Logical resolution around 20×24 pixels for character and 29×35 tree. Solid colors, genuinely transparent background, no lighting bloom, no text, no showcase scene.

## Shared instructions for the four production generations

> Create one new original asset using the attached reference only as style guidance (chunky cartoon pixel clusters and limited palette), no copy of composition.

For each character, this was followed by:

> Draw the SAME character in three equally spaced columns in a single row. Front on left, exact side facing right at center, back at right. Full body and both feet, same height in every pose, transparent padding between them. Design proportions at a logical 20×25-pixel grid, large head, short torso and little feet. Arms reach down to waist, boots immediately below hem.

The asset-specific instructions were:

- `traveler.png` — A tiny young explorer, very wide round midnight-blue ushanka with big earflaps, peach cheeks, short plum duffel coat and an oversized coral red scarf curling left. Boot color midnight blue.
- `elin.png` — An older friendly lantern keeper. Tall pointed blackberry-colored hood with a cream pom-pom, round glasses, pale cheeks, wide triangular long berry-red parka with a scalloped cream hem, mustard mittens, burgundy boots. Large playful storybook silhouette.
- `mika.png` — A short energetic winter courier. Broad ochre bomber jacket, skewed cyan knitted beanie with small pompom, one conspicuous plum satchel, peach face, plum boots. Compact wide silhouette, cheerful and original.
- `woods.png` — A prop atlas of exactly SIX isolated objects arranged in a precise three-column two-row grid, generous transparent separation, each only in its own cell. Top row left to right: tall slim snow-covered blue spruce with four rounded broad tiers, round periwinkle snow-covered berry shrub, low lavender faceted iced boulder. Bottom row left to right: small snow-topped red-purple stump with visible rings, short crooked dark-plum wooden trail sign with no text, little pale blue snow drift with a bold lavender rim. No extra objects.

Each prompt ended with:

> Original Christmas mystery RPG; coherent inky indigo outlines, cream snow, plum and cool turquoise with warm accents. Keep solid opaque colors, absolutely no smooth edges, no high resolution texture, no gradients, no scenery or text.
