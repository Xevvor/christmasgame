# v0.0.4 verification

The approved cartoon pixel-art direction now guides development. This release reuses all existing character, terrain, and prop sprites.

- Sampled a single world-space flake while walking right, up, left, and down. Over the capture it fell approximately 18 world pixels relative to the stationary sign while the camera moved approximately 25 pixels to the right and 24 pixels up before returning. The field stores no full-map particle simulation.
- Compared every visible sprite pixel of all 28 small decorations with the terrain atlas. The baseline had nine overlaps. After relocation, zero decorative sprite footprints and zero of the ten rock and stump collision footprints overlapped dirt. The road lamps and sign retained their coordinates.
- In Godot MCP, the player walked and idled in all four directions. Mika blocked head-on without measurable drift and recovered when the player moved away. Elin still blocked the player. Both NPC dialogues worked, and Mika paused and resumed patrol around dialogue. Tree wind continued changing frames.
- In a standalone run, F11 switched 1152×648 windowed to 1920×1080 fullscreen and back. The internal viewport remained 384×216.
- The Intel UHD 630 Compatibility test measured 510 process frames in 3.534 seconds with ten 144 FPS readings, matching the prior short sample at the observed display rate. This does not measure uncapped render cost.

[Winter Crossing](agent-tools/cartoon/verification-v004/winter-crossing.png) · [East trail in fullscreen](agent-tools/cartoon/verification-v004/east-trail-fullscreen.png) · [Tracked flake beside the sign](agent-tools/cartoon/verification-v004/world-snow-tracking.png)

The historical commits retain the original local project author identity and backup-path text. The current README uses portable paths. The repository excludes local engine caches, connection settings, and backup bundles. The vendored Godot AI add-on retains its MIT license and upstream documentation.

# v0.0.3 experimental verification

- Captured the Traveler at normal playback speed in all four directions and Mika walking west on the live patrol. All six walk frames appeared in each captured cycle. The Traveler's camera target tracked the foot position, and each movement direction returned to its corresponding idle on release.
- Sampled the idle loops for all three actors in all four directions. Each produced three distinct frames. The offline sheet checker passed all 108 actor frames for dimensions, foot alignment, transparency, and connected silhouettes.
- Godot MCP repeated four moving-contact trials and the stationary collision trial. Mika blocked with zero measured drift in all four trials, then resumed after the player moved away. Elin still blocked the player. Both dialogue interactions passed, including advancing Elin's dialogue and stopping, facing, and resuming Mika's patrol.
- All five lamp positions alternate shoulders along the trail. Light stays local to the bases, using two stepped translucent bands. The full-screen capture shows the last three posts and their pools.
- The standalone window switched from 1152×648 to 1920×1080 with a 384×216 viewport and returned to 1152×648. The MCP run stayed live over two minutes with no errors in game or editor logs.

[Previous trail](agent-tools/cartoon/verification/trail.png) · [Updated trail](agent-tools/cartoon/verification-v003/trail.png) · [East trail in fullscreen](agent-tools/cartoon/verification-v003/east-fullscreen.png) · [Traveler in motion](agent-tools/cartoon/verification-v003/player-live-strides.png) · [Mika in motion](agent-tools/cartoon/verification-v003/mika-live-stride.png) · [Character contact sheet](agent-tools/cartoon/verification-v003/character-frames.png)

The compact silhouettes and one-pixel motion remain intentionally subtle. The art direction remains experimental. Evaluate the cadence and scarf readability in a fresh play session at your usual display size.

# v0.0.2 experimental verification

The workspace had no Git repository at the start of this pass. The original 366 project and tooling files were copied to a new sibling backup directory, compared by SHA-256, imported from scratch, and launched headlessly. The backup also contains a verified Git bundle of the baseline. The original version is `863d154` and tagged `v0.0.1`. The branch `experimental/v0.0.2` builds on `2398436`, tagged `v0.0.2-gameplay`, which provides the behavior fixes with the original presentation.

## Runtime checks

- Godot AI MCP opened Winter Crossing and launched it as the main scene. The runtime confirmed 960 terrain cells and a 384×216 viewport.
- Cardinal and normalized diagonal movement worked. The camera target followed the player, and idle kept the last facing after release in every direction.
- The baseline let both CharacterBody2D controllers continuously apply slide/recovery into each other. In a head-on hold, both bodies crept slightly after contact. The patrol kept requesting full movement toward the waypoint. With the new predictive sweep and blocked delay, head-on, opposite horizontal, vertical, and diagonal trials each reached BLOCKED with zero measured Mika drift after contact. Mika resumed after the player moved aside in all four trials. In a separate hold with the player still in place, Mika redirected to a clear alternate waypoint. Elin blocked the player at approximately ten pixels center to center.
- The Elin and Mika interactions opened correctly. Elin's dialogue advanced, Escape closed it, and Mika faced a player standing below, stopped completely during dialogue, and moved again after dismissal.
- The runtime played all four idle and all four walk loops for each actor. A sped-up sample observed every frame index for all 24 loops. The offline check verified dimensions, 96 connected opaque character silhouettes, ground alignment, and 12 distinct connected tree frames with fixed trunk rows. The [character frames](agent-tools/cartoon/verification/character-frames.png) and [tree frames](agent-tools/cartoon/verification/tree-frames.png) record that review. The [live motion strip](agent-tools/cartoon/verification/live-motion.png) shows twelve successive framebuffer crops from a running game.
- Two trees changed frames and showed different frame indices in 7 of 10 samples. The [behind](agent-tools/cartoon/verification/behind-tree.png) and [in front](agent-tools/cartoon/verification/in-front-of-tree.png) captures show depth ordering at ground contact.
- The controls card faded and F1 brought it back. The dialogue and controls were reviewed at native resolution. [Trail](agent-tools/cartoon/verification/trail.png) · [Controls](agent-tools/cartoon/verification/controls.png) · [Elin](agent-tools/cartoon/verification/elin-dialogue.png) · [Mika](agent-tools/cartoon/verification/mika-dialogue.png)
- In the standalone Windows debug game, two F11 presses changed 1152×648 windowed → 1920×1080 fullscreen → 1152×648 windowed. The fullscreen viewport stayed 384×216.
- The Compatibility renderer reported an Intel UHD Graphics 630. A short windowed sample measured 510 process frames in 3.534 seconds, and all ten FPS monitor readings were 144. This measures the current scene and machine over a short interval. The final MCP run stayed live for over two minutes and ended with no project errors in the game or editor logs.

## Manual review

Approval of the cartoon direction is pending. Play the route at your usual scale and assess how the walk cycles, tree gusts, and contrast feel over a longer session. The actor and prop placements are assembled at runtime. The terrain is editable in the scene. The prototype includes no audio.
