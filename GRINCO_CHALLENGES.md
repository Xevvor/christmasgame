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

Išlipus iš pusnies ir grįžus į kryžkelę atkuriamas įprastas greitis. Įgyvendinimas įtrauktas į v0.0.6. Pagrindinis [trukdžio įrašas](https://github.com/Xevvor/christmasgame/commit/1c1499b), [šiaurinės pusnies papildymas](https://github.com/Xevvor/christmasgame/commit/e1570b9).

## 2 · Varvekliai

> „2 Grinčo trukdis: Varvekliai. Grinčas apkalė uolas aštriais varvekliais. Užduotis: veikėjui priartėjus, varveklis sudreba ir po sekundės nukrenta.“

- Įgyvendinimas. Į Varveklių olą veda vakarinis Žibintų miestelio takas. Šeši varvekliai kabo ant uolų iškyšų. Priartėjus prie varveklio, jis matomai dreba ir pradeda kristi lygiai po sekundės. Drebant ant ledo matyti smūgio vieta.
- Smūgis. Varveklis sudūžta, o jo smūgio zonoje užsibuvęs veikėjas trumpam sustingsta. Varvekliui nukritus pavojus toje vietoje praeina. Grįžus į olą, varvekliai atkuriami.
- Patikra. Visiems šešiems varvekliams nuo drebėjimo pradžios iki kritimo užfiksuota 60 fizikos žingsnių esant 60 Hz. Išbandyti smūgis, judesio atgavimas, kelias iki užšalusios kaskados ir grįžimas į miestelį.
