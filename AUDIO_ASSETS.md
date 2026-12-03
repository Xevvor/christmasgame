# Garso ištekliai

- `wooden-syllable.wav` – originalus 82 ms pokalbio garsas.
- [Medinės lentelės pakėlimas](GodotFiles/shattered-star/art/audio/wooden-sign-lift.wav) – 430 ms. Iš ankstesnio garso išsaugotas filtruotas triukšmas ir kylantis slydimo tonas, pašalinti abu slopinami stuksenimai.
- [Medinės lentelės nuleidimas](GodotFiles/shattered-star/art/audio/wooden-sign-lower.wav) – 300 ms žemėjančio tono efektas. Užveriant lentelę tas pats grotuvas pakeičia pakėlimo garsą nuleidimo garsu.
- Abu sintezuoti WAV failai yra monofoniniai, 44,1 kHz, 16 bitų PCM. Pirmi ir paskutiniai mėginiai tylūs, didžiausios absoliučios amplitudės atitinkamai 3 116 ir 2 328 iš 32 767. Ankstesnis CC0 mėginys įvardytas [licencijų sąraše](THIRD_PARTY_ASSETS.md).

Abu garsus galima sugeneruoti komanda `uv run --no-project --with pillow python agent-tools/cartoon/prepare-signboards.py`.
