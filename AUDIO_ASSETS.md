# Garso ištekliai

- `wooden-syllable.wav` – originalus 82 ms pokalbio garsas.
- [Medinės lentelės pakėlimas](GodotFiles/shattered-star/art/audio/wooden-sign-lift.wav) – 430 ms. Iš ankstesnio garso išsaugotas filtruotas triukšmas ir kylantis slydimo tonas, pašalinti abu slopinami stuksenimai.
- [Medinės lentelės nuleidimas](GodotFiles/shattered-star/art/audio/wooden-sign-lower.wav) – 300 ms žemėjančio tono efektas. Užveriant lentelę tas pats grotuvas pakeičia pakėlimo garsą nuleidimo garsu.
- Abu sintezuoti WAV failai yra monofoniniai, 44,1 kHz, 16 bitų PCM. Pirmi ir paskutiniai mėginiai tylūs, didžiausios absoliučios amplitudės atitinkamai 3 116 ir 2 328 iš 32 767. Ankstesnis CC0 mėginys įvardytas [licencijų sąraše](THIRD_PARTY_ASSETS.md).

Abu garsus galima sugeneruoti komanda `uv run --no-project --with pillow python agent-tools/cartoon/prepare-signboards.py`.

## Pergamentas (v0.0.8)

- `parchment-roll.wav` (160 ms) ir `parchment-unroll.wav` (185 ms) – originalūs 44,1 kHz, 16 bitų monofoniniai PCM efektai. Šnarėjimą sudaro keli filtruoto triukšmo sluoksniai ir palaipsniui sustiprėjanti klosčių trintis. Abu efektai atkuriami vienu grotuvu, −15 dB lygiu. Atveriant žaidimą pergamentas tylus.
- Efektuose nėra paimtų garso įrašų ir nereikia išorinio autoriaus kredito. Atkūrimas: `uv run --no-project python agent-tools/cartoon/prepare-parchment-audio.py`.

## Kelrodės žvaigždės šukė (v0.0.9)

`star-shard.wav` – originalus 490 ms monofoninis 44,1 kHz PCM skambesys. Trys paeiliui kylantys tonai su trumpomis stiklo obertonų uodegomis atkuriami tik sėkmingai įrašius naują šukę. Išorinių mėginių nenaudota. Atkurti galima komanda `uv run --no-project --with pillow python agent-tools/cartoon/prepare-star-shard.py`.

## Varveklių ola

`icicle-warning.wav` sudaro penki dažnėjantys trapūs ledo garsai. `icicle-shatter.wav` sluoksniuoja slopstančius tonus ir trumpą triukšmo impulsą. Abu originalius 22 050 Hz mono įrašus sintetina `agent-tools/cartoon/prepare-icicle-cave.py`. Išoriniai garso įrašai nenaudoti.

## Olos aplinka ir miško runos (v0.0.15)

- `cave-air.wav` – aštuonių sekundžių periodinis duslaus oro ir slopstančių lašų sluoksnis. Skamba oloje per vietinį, kilpą sukantį grotuvą.
- `rune-touch.wav` – originalus 480 ms tonuotas efektas. Teisingi prisilietimai kyla tonu, klaida suskamba žemai, o užbaigimą pažymi esamas šukės skambesys.
- Abu WAV yra 22 050 Hz mono PCM, sintetinti su `agent-tools/cartoon/prepare-forest-audio.py`.

## Runų pasukimas ir šventovės nusileidimas (v0.0.16)

`rune-grind.wav` (0,33 s) sintetina akmens gremžimą pasukimo metu. Jau esamas `rune-touch.wav` skamba tik runai sutapus. `shrine-rumble.wav` (1,48 s) lydi pjedestalo drebėjimą ir nusileidimą. Abu nauji garsai yra originalūs 22 050 Hz mono PCM. Juos generuoja `agent-tools/cartoon/prepare-forest-audio.py`.

## v0.0.17 · Šventovės garso režisūra

Septyni originalūs 44,1 kHz mono PCM WAV įrašai sukuriami be išorinių mėginių su `agent-tools/cartoon/prepare-shrine-audio.py`. Jie yra paties projekto ištekliai ir neturi trečiųjų šalių licencijų priklausomybių.

| Įrašas | Paskirtis |
| --- | --- |
| `rune-stone-turn.wav` | 0,52 s gremžimas su grūdėta akmens trintimi |
| `rune-stone-match.wav` | Varpo tonas naujai sutapus runai |
| `shrine-activate.wav` | Kylanti trijų tonų aktyvavimo seka |
| `shrine-awaken.wav` | Prabudimo dundesys su atskirais atskylančio akmens smūgiais |
| `shrine-descend.wav` | 3,55 s gremžimas su keliais nuolaužų smūgiais |
| `shrine-impact.wav` | Žemas galutinis smūgis ir trumpas atgarsis |
| `shrine-reveal.wav` | Šukės pasirodymo keturių tonų skambesys |

Pagrindinėje scenoje ankstesni erdviniai grotuvai naudojo 2D imtuvo neturintį „SubViewport“. Patikrinta „Master“ išėjimo įrašu prieš ir po vien imtuvo įjungimo. Dabartinę seką atkuria neerdviniai grotuvai per „Shrine“ magistralę. Įrašytas tikras žaidimo miksas.

## v0.0.18 · Rogių varpeliai ir aplinkos miksas

- `sleigh-gift.wav` ir `sleigh-travel.wav` yra originalūs 22 050 Hz mono PCM varpelių skambesiai iš `agent-tools/cartoon/prepare-sleigh-audio.py`.
- `rune-stone-turn.wav` naudoja trumpas sausos trinties atkarpas. `shrine-descend.wav` palieka žemą svorio dundesį ir retus nuolaužų smūgius. Juos sugeneruoja `prepare-shrine-audio.py`.
- `cave-air.wav` – 48 s vientisa kilpa iš filtruoto oro ir nereguliarių lašų su silpnais atspindžiais. Nuo šios versijos ją atkuria `agent-tools/cartoon/prepare-cave-ambience.py`.
- Visi pakeisti ir pridėti efektai sintezuoti be išorinių mėginių. Lygiai ir pasikartojimas palyginti iš gyvų „Master“ įrašų.

## v0.0.19 · Akmens tekstūros ir olos oro fonas

- Runos 0,52 s pasukimo garsą sudaro nevienodo stiprumo sausi trinties ruožai. Grotuvo stiprinimas pakeistas iš −5 į −8 dB.
- 3,55 s šventovės nusileidimą lydi žemo dažnio slėgio kaita ir prislopinti nuolaužų smūgiai. Grotuvo stiprinimas pakeistas iš −3 į −6 dB.
- 72 s olos oro kilpą sudaro du platūs filtruoto triukšmo sluoksniai ir reti nevienodais tarpais įterpti drėgni atgarsiai. Pašalintas atskiras 46 Hz osciliatorius.
- Visus tris originalius DI padėtų parengti sintezės įrašų leidimus atkuria esami paruošimo scenarijai. Išoriniai mėginiai nenaudoti. Tiesioginio klausymo per ausines ar garsiakalbius patikra neatlikta. Žaidimo „Master“ įrašuose pasukimo pikas sumažėjo nuo −15,2 iki −19,8 dBFS, nusileidimo nuo −12,2 iki −16,7 dBFS.
