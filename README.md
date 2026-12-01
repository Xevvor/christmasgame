# Shattered Star

**v0.0.3 experimental** is a playable Christmas mystery art and movement prototype set in Winter Crossing.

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
git worktree add --detach ../Shattered-Star-v002 v0.0.2
git worktree add --detach ../Shattered-Star-v001 v0.0.1
git worktree add --detach ../Shattered-Star-original-art v0.0.2-gameplay
```

Open the same relative `project.godot` in either worktree. The first is the previous cartoon build, the second is the exact original prototype, and the third keeps the collision, facing, movement, and dialogue behavior fixes with the original presentation. Further development can branch from `v0.0.2-gameplay`; bring over individual later commits only if their dependencies suit that branch.

The original baseline remains available through the v0.0.1 version history.

See [game design](GAME_DESIGN.md), [art direction](ART_DIRECTION.md), [verification](DEVELOPMENT_PROGRESS.md), and the [changelog](CHANGELOG.md).
