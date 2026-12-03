# Grafikos ir garso parengimas

Veikėjų ir miško grafika parengta šiam projektui. Kuriant išteklius buvo pasitelkti DI įrankiai. Kilmė ir licencijos aprašytos [išteklių sąraše](../../THIRD_PARTY_ASSETS.md).

- `prepare-diagonals.py` parengia įstrižų judesių kadrus pagal pagrindines veikėjų animacijas.
- `prepare-portraits.py` piešia atskirus 64×64 portretų, akių ir burnos sluoksnius.
- `prepare-forest.py` generuoja eglės, rąstų, akmenų ir ankstesnių pusnių iliustracijas.
- `prepare-woodland-floor.py` piešia 640×384 miško paviršių, takų sandūrą bei pusnių kontūrus.
- `prepare-signboards.py` piešia trijų formų medines lenteles ir sintezuoja pakėlimo garsą.
- `prepare-dialogue-chirp.py` parengia ankstesnį CC0 mėginį iš nurodyto šaltinio archyvo.

Parengti ištekliai yra Godot projekte. Norint žaisti šių komandų vykdyti nereikia.

## Miestelis, Rūta ir dangaus žurnalas

Iš saugyklos šaknies vykdykite šias komandas su „Python“ aplinka, kurioje įdiegta `Pillow`:

```powershell
python agent-tools/cartoon/prepare-town.py
python agent-tools/cartoon/prepare-ruta.py
python agent-tools/cartoon/prepare-celestial-art.py
godot --headless --path GodotFiles/shattered-star --import
```

Skriptai atkuria originalias PNG celes iš pikselių paletių ir kontūrų aprašų. Žurnalo šukių celės 88 × 96, keturi stulpeliai. Eilės 0–2 skirtos šešėliams, eilės 3–5 – auksui. Numeruojama iš kairės į dešinę. Celių tvarka siejama su šukių tapatybėmis. DI naudotas programavimui, piešinių rengimui ir patikroms.

