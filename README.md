# Shattered Star

**v0.0.4** is a playable Christmas mystery prototype set in Winter Crossing. The cartoon pixel-art direction is approved.

Open `GodotFiles/shattered-star/project.godot` in Godot 4.7 and press **F5**. To use fullscreen, run in a standalone game window. In the Godot editor, toggle off embedded game play if needed.

| Control | Action |
| --- | --- |
| WASD or arrows | Walk |
| E or Space | Talk or advance dialogue |
| Esc | Close dialogue |
| F1 | Show the controls again |
| F11 | Switch between windowed and fullscreen |

## Restore a version

The Git repository starts at the workspace root. To keep the current checkout available while running a previous version, create another worktree.

```powershell
git worktree add --detach ../Shattered-Star-v003 v0.0.3
git worktree add --detach ../Shattered-Star-v002 v0.0.2
git worktree add --detach ../Shattered-Star-v001 v0.0.1
git worktree add --detach ../Shattered-Star-original-art v0.0.2-gameplay
```

Open the same relative `project.godot` in either worktree. v0.0.2 and v0.0.3 are earlier cartoon builds. v0.0.1 is the original prototype. v0.0.2-gameplay keeps the gameplay fixes with the original art. Further development can branch from `v0.0.2-gameplay`; bring over individual later commits only if their dependencies suit that branch.

The verified v0.0.1 filesystem backup and Git bundle are stored outside this repository. A clone can restore the same source from the v0.0.1 tag.

The Godot AI add-on is included under its MIT license. Its editor connection is optional for playing the game. Artwork and development were AI-assisted. Original image generations and prompts are documented in the asset pipeline.

See [game design](GAME_DESIGN.md), [art direction](ART_DIRECTION.md), [verification](DEVELOPMENT_PROGRESS.md), and the [changelog](CHANGELOG.md).
