# Winter Crossing

Shattered Star is an original low-resolution winter adventure and Christmas mystery. This slice explores the feel of walking through a lantern-lit trail and meeting two people. The Traveler is playable, Elin tends the crossing, and Mika patrols the nearby trail.

## Scene architecture

- `crossing_display.tscn` displays the 384×216 world viewport with nearest-neighbor integer scaling and renders the dialogue composition at display resolution. `winter_crossing.tscn` still owns the editable terrain TileMapLayer, Y-sorted world container, and controls layer.
- `winter_crossing.gd` assembles the actors, trees, collidable props, boundaries, and interface. Villagers can start dialogue within 30 pixels. Conversation ends beyond 46 pixels, on dismissal, or after the last page. A short debounce prevents reopening during the closing animation.
- `dialogue_plaque.gd` measures up to three lines per page and draws the parchment and frame. The speaker's world position is projected through the world viewport's camera each frame, then the combined text and portrait are shifted together to fit. Interaction still reveals the remaining text or advances one page. One player on the Dialogue audio bus makes the approved wooden syllable interruptible.
- `dialogue_portrait.gd` draws a base cel, an eye-and-brow cel, and a mouth cel. Reveal events choose short mouth poses from character groups, including Lithuanian letters. Punctuation, skipping and closing rest the mouth. Optional villager expressions apply to the source line and all of its pages. Missing expressions use neutral.
- `winter_actor.gd` builds eight idle and eight walk animations and maintains facing with angular hysteresis. `player.gd` applies normalized movement at 76 px/s, selects facing from actual travel, and keeps movement available during dialogue.
- `villager.gd` manages idle, walking, blocked, and talking states. While talking, villagers update their facing toward the player with no translation. Mika resumes his 25 px/s patrol after dialogue and yields when an obstruction is detected. Elin has no route.
- The player follows Godot's normal slide collision. Patrollers sweep each planned step before attempting motion, then retry after a pause or try an unobstructed route waypoint. Actor collision circles sit at the feet.
- `wind_tree.gd` selects anchored canopy frames. Rendering and collisions share world ground-contact points. The player has a bounded follow camera.
- `crossing_ground_detail.gd` draws flat contact shadows and lantern warmth. `crossing_snow.gd` draws a sparse world-space snow field. It computes only flakes near the viewport. The lamps and sign are intentional roadside fixtures, and small decorative props sit on snow.
