# Grinčo trukdžiai

## 1 · Klampios pusnys

- Announcement — 2026-12-02 at 08:00, per owner-provided official transcription.
- Official requirement — „Grinčas supustė sniegą ant kelių. Užduotis: sukurti zonas, kuriose veikėjas juda dvigubai lėčiau.“
- Plan — place readable, reusable deep-snow zones across the trail toward the enchanted forest, with a clear bypass where space permits.
- Actual implementation — four reusable contour-based snowdrifts in Labanoro girios pakraštys. The same stepped rows draw each drift and test the player's foot position. Equivalent drifts apply one 0.5 multiplier to movement and walking animation. The route has passable shoulders. No snowfall sound was added.
- Live verification — 13 physics ticks moved 16.467 px on normal terrain and 8.233 px on snow for both cardinal and diagonal input. Velocity was 76 versus 38 px/s. Two overlapping drifts still yielded 38 px/s. Repeated changes between clear ground and snow restored the modifier. Returning to the crossing restored factor 1 and released the transition lock.
- Status — implemented, verified and committed locally for v0.0.6. Dedicated commit `1c1499b` (`feat(challenge-01): implement Klampios pusnys`), contour refinement `517de44`. Live measurements were repeated after the refinement.
- Scope — slowdown is sampled at the feet at the start of each physics tick. No persistent save or shard reward.
- Refinement — `cfd750a` added original painted drift contours with alpha-matched footprints and foot snow. Final live tests still measured 76 and 38 px/s, 16.467 and 8.233 px over 13 ticks, and 38 px/s in the overlap. All drift mask pixel centers matched visible alpha. The northern bypass completed at normal speed and the same player returned without a slowdown or input lock.
- Publication — pending owner authorization for the registered public repository. Prepared locally as public integration commit `1c1499b`, with the forest and silhouette refinement in `cfd750a`. These commits have not been pushed.
- Atmospheric refinement — `6146a9c` integrate the alpha masks with the forest floor. Thirteen-tick tests again yielded 76/38 px/s and 16.467/8.233 px on clear/deep terrain in both directions. Two overlapping drifts remained at 38 px/s. The waypoint replays took about 3.98 s via the longer clear bypass and 4.68 s via the shorter drift route. After reaching the crossing, the same player recovered clear terrain and unlocked controls.
- Final polish — `e1570b9` adds a 40×26 px wind lip on the northern trail. Equivalent waypoint replays took 4.20 s north (previously 3.98 s) and 4.68 s south (previously 4.68 s). North spent 32 physics ticks slowed and south 125. Clear and deep speeds were 76 and 38 px/s cardinally and diagonally. Overlap stayed at 38 px/s. All pixel centers of the northern mask matched alpha. Repeated entry, exit and area return restored the correct movement and foot feedback.
