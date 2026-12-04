# Grafikos ir garso parengimas

## v0.0.21 sleigh travel snow

`prepare-sleigh-ui.py` creates a frost-blue palette for the existing AI-assisted, hand-placed sparkle frames. The travel effect uses those snow frames and occasional gold glints in two staggered gusts. No external assets were added.

## v0.0.20 Gilius and sleigh effects

`prepare-sleigh-art.py` draws Gilius's new directional sprites and original expression layers within the existing dialogue atlas. `prepare-sleigh-ui.py` draws the slimmer dock and three five-frame sparkle sequences, plus their warm light behind the sleigh. Local references guided the shapes, uneven spacing and decay of the sparkle frames. The original, AI-assisted pixel artwork was drawn for this project.

## v0.0.19 sleigh interface

`prepare-sleigh-ui.py` draws the original native-resolution sleigh frame states, separate keycap, warm wood and parchment panel, and choice button strips. `prepare-sleigh-art.py` makes the unstarred sleigh body. The reference images guided compact HUD framing, prompt spacing, focused choices and corner treatment. Their pixels are absent from game assets. AI assistance was used for the drawing code, palette exploration and game review.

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

## Miestelio architektūra ir paletės

Paleiskite `python agent-tools/cartoon/prepare-town-buildings.py`, kad atkurtumėte abiejų trobelės krypčių, dviaukščio namo, salės ir dirbtuvių PNG. `prepare-town.py` atkuria žemę, tvoras, žibintų šviesą ir dvylikos pozų eglę. Dangaus žurnalo slyvų paletę atkuria `prepare-celestial-art.py`. Pasirenkama `--winter-study <vietinis-katalogas>` išveda tik mėlynos paletės palyginimo rėmelį ir juostelę į pasirinktą katalogą. Žaidime naudojama viena patvirtinta paletė.

Su „Godot“ galima patikrinti dialogo matmenis ir skyrybą iš saugyklos šaknies:

```powershell
godot --headless --path GodotFiles/shattered-star --script "$PWD/agent-tools/cartoon/check-dialogue.gd"
```

DI padėjo rengti originalius pikselinius piešinius, programinį kodą ir patikras. Architektūros pavyzdžiai naudoti tik analizei.

## Veikėjų ir portretų atkūrimas

Nuo v0.0.12 vykdykite `python agent-tools/cartoon/prepare-character-sprites.py` aštuonių krypčių veikėjų piešiniams ir `python agent-tools/cartoon/prepare-character-portraits.py` trims portretams atkurti. Abu skriptai naudoja „Pillow“. Ankstesni veikėjų paruošimo skriptai dokumentuoja senųjų versijų darbo eigą.

24 × 32 celių tvarka išlieka tokia pati. Pirmos trys celės skirtos ramybės animacijai, kitos šešios – žingsniui. Portretai naudoja tas pačias 64 × 64 celes ir esamą akių bei burnos sluoksnių išdėstymą. DI padėjo piešti originalią grafiką, programuoti ir tikrinti. Pateikti išoriniai pavyzdžiai naudoti tik analizei.

## Varveklių olos ištekliai

`python agent-tools/cartoon/prepare-icicle-cave.py` atkuria originalius olos ir varveklio PNG, tako kraštus atitinkančią susidūrimo sceną bei du sintezuotus WAV failus. Tako kontūras aprašytas vienoje vietoje ir naudojamas ledui nupiešti bei sienų kraštams nustatyti. DI naudotas piešiniams, garsų sintezei, programavimui ir patikroms.

v0.0.14 veikėjų atlasuose celės matmenys yra 24 × 38 px. Papildoma vieta po esama atrama leidžia nupiešti ištiestą batą išlaikant ankstesnę viršutinę celės padėtį ir ramybės piešinius. Kiekvienos krypties eilutėje yra trys ramybės ir šešios ėjimo celės. „Varveklių olos“ dekoras tebėra įpieštas į `passage.png`. Jį atkuria `prepare-icicle-cave.py`, o dekoracijų atramos remiasi esamu uolų kontūru.

v0.0.15 `prepare-character-sprites.py` išlaiko 24 × 38 px celes ir kuria aštuonias Keliautojo bei šešias kiekvieno miestelėno ėjimo pozas kiekvienai krypčiai. `prepare-enchanted-forest.py` piešia aikštelės sniegą, tris egles, akmenis, šventovę ir olos angą. Aikštelės susidūrimo kontūras gaunamas iš tos pačios ribos kaip sniego kraštas. Gyvas runų švytėjimas piešiamas „Godot“.

v0.0.16 `prepare-enchanted-forest.py` sugeneruoja šešių pozų eglių atlasus su fiksuotomis šaknimis. `prepare-icicle-cave.py` laiko mažus varveklius ant nupieštų atbrailų ir paišo apšviestą miško slenkstį. `prepare-forest-audio.py` sintetina akmens gremžimą ir šventovės dundesį.

v0.0.17 `prepare-enchanted-forest.py` tapo lokalias sniego šviesas, grybų kolonijas, rūko celes ir aštuonių pozų akmens posūkį. `prepare-icicle-cave.py` piešia praeinamą uolų plyšį ir tame pačiame šaltinyje atnaujina slenksčio susidūrimo kontūrą. `prepare-shrine-audio.py` atkuria visus septynis šventovės garso efektus.

v0.0.18 `prepare-sleigh-art.py` kuria rogių piktogramą, aštuonių krypčių elfo atlasus ir animuoto portreto sluoksnius. `prepare-sleigh-audio.py` sintetina varpelius, o `prepare-cave-ambience.py` kuria ilgą olos foną.
