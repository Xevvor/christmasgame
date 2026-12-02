# Audio assets

- `wooden-syllable.wav` remains the approved spoken dialogue chirp.
- [Wooden sign lift](GodotFiles/shattered-star/art/audio/wooden-sign-lift.wav) is original procedural mono PCM at 44.1 kHz, lasting 430 ms. A filtered noise bed and low resonant slide rise into two damped taps and a short release. Peak sample magnitude is 4,917 out of 32,767. The reader plays it once at −12 dB on opening and stops it on close or transition.
- The optional 510 ms preview is generated with `--preview` and peaks at 4,124. The shorter variant was chosen for the matching opening duration. Playback state and clipping were checked technically. Subjective listening awaits owner review.

Rebuild with `uv run --no-project --with pillow python agent-tools/cartoon/prepare-signboards.py`.
