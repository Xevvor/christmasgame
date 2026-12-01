# Winter Crossing

Shattered Star is an original low-resolution winter adventure and Christmas mystery. This slice explores the feel of walking through a lantern-lit trail and meeting two people. The Traveler is playable, Elin tends the crossing, and Mika patrols the nearby trail.

## Scene architecture

- `winter_crossing.tscn` owns the editable terrain TileMapLayer, a Y-sorted world container, and a CanvasLayer.
- `winter_crossing.gd` assembles the three actors, trees, collidable props, boundaries, and interface, and handles proximity dialogue.
- `winter_actor.gd` builds four idle and four walk animations and maintains facing. `player.gd` applies direct, normalized movement at 76 px/s and locks controls during dialogue.
- `villager.gd` manages idle, walking, blocked, and talking states. Mika traverses a short route at 25 px/s and yields when an obstruction is detected. Elin has no route.
- The player follows Godot's normal slide collision. Patrollers sweep each planned step before attempting motion, then retry after a pause or try an unobstructed route waypoint. Actor collision circles sit at the feet.
- `wind_tree.gd` selects anchored canopy frames. Rendering and collisions share world ground-contact points. The player has a bounded follow camera.
- `crossing_ground_detail.gd` draws flat contact shadows and lantern warmth. `crossing_snow.gd` draws a sparse world-space snow field. It computes only flakes near the viewport. The lamps and sign are intentional roadside fixtures, and small decorative props sit on snow.
