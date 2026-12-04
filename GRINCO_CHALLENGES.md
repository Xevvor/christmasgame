# Grinčo trukdžiai

## 1. Klampios pusnys

Paskelbta 2026 m. gruodžio 2 d. 08:00 val. pagal pateiktą organizatorių pranešimą.

> „Grinčas supustė sniegą ant kelių. Užduotis: sukurti zonas, kuriose veikėjas juda dvigubai lėčiau.“

Labanoro girios pakraštyje yra penkios pusnys. Judėjimo zona sutampa su matomu pusnies kontūru. Joje žingsniai ir ėjimo animacija sulėtėja perpus. Persidengusios pusnys poveikio nesumuoja. Trumpesnis pietinis takas eina per gilesnį sniegą, ilgesniame šiauriniame take yra viena nedidelė pusnis.

| Patikra | Rezultatas |
| --- | --- |
| Įprastas paviršius, tiesiai ir įstrižai | 76 tšk./s |
| Pusnis, tiesiai ir įstrižai | 38 tšk./s |
| Persidengusios pusnys | 38 tšk./s |
| Šiaurinis / pietinis maršrutas | 4,20 s / 4,68 s |

Pakartotinėje v0.0.13 patikroje išmatuota 76 tšk./s ant įprasto paviršiaus ir 38 tšk./s pusnyje. Išlipus iš pusnies ir grįžus į kryžkelę atkuriamas įprastas greitis. Įgyvendinimas įtrauktas į v0.0.6. Pagrindinis [trukdžio įrašas](https://github.com/Xevvor/christmasgame/commit/1c1499b), [šiaurinės pusnies papildymas](https://github.com/Xevvor/christmasgame/commit/e1570b9).

## 2. Varvekliai

Paskelbta 2026 m. gruodžio 3 d. Įgyvendinta v0.0.13.

> „2 Grinčo trukdis: Varvekliai. Grinčas apkalė uolas aštriais varvekliais. Užduotis: veikėjui priartėjus, varveklis sudreba ir po sekundės nukrenta.“

Iš Žibintų miestelio eik vakariniu taku į **Varveklių olą**. Prie tako kabo šeši varvekliai. Priartėjus per 41–50 pasaulio pikselių nuo smūgio centro (pagal varveklį), varveklis ima matomai drebėti. Praėjus vienai fizikos laiko sekundei, prasideda kritimas.

Žaidimo papildymai: įspėjamasis ledo traškesys ir apskritimas drebėjimo metu žymi smūgio vietą. Nukritęs varveklis sudūžta. Jeigu veikėjas lieka 14 pikselių spinduliu nuo smūgio centro, jo judesiai sustabdomi 0,45 s. Atsitraukęs žaidėjas gali saugiai praeiti pro sudužusį varveklį. Varvekliai atkuriami įėjus į olą iš naujo.

Su „Godot 4.7.2“ nuo drebėjimo pradžios iki kritimo visiems šešiems varvekliams išmatuota **60 fizikos žingsnių esant 60 Hz (1,000 s)**. Patikrinta smūgio zona, išvengimas, judesio atgavimas, kelias iki kaskados, grįžimas ir pakartotinis įėjimas.

[Trukdžio įrašas](https://github.com/Xevvor/christmasgame/commit/1a9ad5e) · [Varveklio kodas](GodotFiles/shattered-star/scripts/falling_icicle.gd) · [Olos scena](GodotFiles/shattered-star/icicle_cave.tscn) · [Olos išdėstymas](GodotFiles/shattered-star/scripts/icicle_cave.gd)

### v0.0.16 · Varveklių įtampa

Perspėjimas tebetrunka vieną sekundę. Varvekliai suveikia už 70–75 px. Kritimo trukmė 0,15 s, smūgio spindulys 19 px, sustingimas 0,55 s. Augantis vidinis žiedas išryškina artėjantį smūgį. Išbandytas smūgis einant tiesiai ir išvengimas tiek anksti, tiek vėlai pasitraukus.

Atskiras viešas antrojo trukdžio įrašas: `1a9ad5e`. Pirmojo trukdžio įrašas: `1c1499b`.

## 3 · Anglių lietus

Savininkas patvirtino, kad trukdis paskelbtas. Šioje tarpinėje versijoje jis dar neįgyvendintas. Kitame etape Grinčas mėtys anglis nuo nepasiekiamos Ledo tarpeklio atbrailos. Anglys suduš, sukels juodus dūmus ir laikinai patamsins vaizdą.
