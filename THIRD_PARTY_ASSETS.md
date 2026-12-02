# Third-party assets

| Asset | Creator | Source and license | Included use |
| --- | --- | --- | --- |
| IBM Plex Sans | IBM Corp. | [Upstream source](https://github.com/IBM/plex) · [SIL Open Font License 1.1](GodotFiles/shattered-star/art/dialogue/IBM-Plex-Sans-OFL.txt) | Unmodified variable TrueType font for dialogue and display-resolution HUD. |
| Pixelify Sans | The Pixelify Sans Project Authors | [Google Fonts upstream files](https://github.com/google/fonts/tree/main/ofl/pixelifysans) · [SIL Open Font License 1.1](GodotFiles/shattered-star/art/dialogue/PixelifySans-OFL.txt) | Earlier dialogue font retained with its license. |
| Open Sans SemiBold | The Open Sans Project Authors | SIL Open Font License 1.1, verified in Godot 4.7.2's embedded engine copyright data | Bundled engine fallback and earlier dialogue body font. The project includes no separate Open Sans font file. |
| Talk 1.wav, from 8-Bit Sound Effect Pack (Vol. 001) | Deva, credited as @Shades as requested by the creator | [Original OpenGameArt asset page](https://opengameart.org/content/8-bit-sound-effect-pack-vol-001) · [CC0 1.0 Universal](GodotFiles/shattered-star/art/dialogue/CC0-1.0.txt) | Earlier v0.0.5 sample. Downloaded December 2, 2026 and prepared as the retained 76 ms mono `chirp.wav`. |

The active `wooden-syllable.wav` is an original, locally synthesized 82 ms mono sample. It is the same WAV as the approved audition asset and has no third-party source. To rebuild the earlier CC0 sample, pass its original archive to `python agent-tools/cartoon/prepare-dialogue-chirp.py <archive.zip>`.

The wooden sign illustration and lift sound were authored for this project. The sound uses mathematical synthesis with no sample source. [Audio notes](AUDIO_ASSETS.md).
