# Shattered Star

**v0.0.4 · Žaidžiamas prototipas · Godot 4.7.2**

*Shattered Star* – jaukus kalėdinės paslapties nuotykis. Pirmoji žaidžiama vietovė, **Winter Crossing**, yra apsnigtas miško takas, kurį žymi žibintai. Keliautojas gali tyrinėti aplinką ir pasikalbėti su žibintų prižiūrėtoju Elin bei taku patruliuojančiu Mika.

Šioje versijoje galima išbandyti judėjimą, aplinką ir pokalbius. Žaidimo sąsaja ir dialogai šiuo metu yra anglų kalba.

![Apsnigtas Winter Crossing takas ir Elin prie žibinto](screenshots/winter-crossing.png)

## Kaip paleisti

1. Nuklonuokite šią saugyklą arba atsisiųskite jos turinį naudodami **Code → Download ZIP**.
2. Su **Godot 4.7.2** importuokite [GodotFiles/shattered-star/project.godot](GodotFiles/shattered-star/project.godot). Palaukite, kol variklis importuos išteklius.
3. Paspauskite **F5**. Norint išbandyti viso ekrano režimą, žaidimą reikia paleisti atskirame lange, išjungus redaktoriaus įterptąjį žaidimo rodinį.

| Valdymas | Veiksmas |
| --- | --- |
| WASD arba rodyklės | Judėti |
| E arba tarpas | Kalbėti arba tęsti dialogą |
| Esc | Uždaryti dialogą |
| F1 | Parodyti valdymo atmintinę |
| F11 | Perjungti viso ekrano režimą |

## Ką jau galima išbandyti

- Keturkryptį judėjimą, stovėjimo ir ėjimo animacijas bei susidūrimus ties veikėjų kojomis.
- Pokalbius su dviem veikėjais. Mika sustoja, kai takas užstotas, ir pratęsia maršrutą, kai kelias atsilaisvina.
- Pasaulio erdvėje krintantį sniegą, skirtingu ritmu siūbuojančias egles ir šiltus žibintų šviesos plotus.
- Rankomis sudėliotą taką su 16×16 pikselių reljefo plytelėmis. Žaidimas piešiamas 384×216 raiška ir didinamas sveikuoju masteliu, kad pikseliai išliktų ryškūs.

## Žaidimo vaizdai

Vaizdai užfiksuoti iš v0.0.4 žaidimo, paleisto visu ekranu. Vidinis kadras padidintas penkis kartus, išlaikant pikselių kontūrus.

![Keliautojas eina žibintų apšviestu taku pro Mika](screenshots/lantern-trail.png)

![Pokalbis su Elin apsnigtoje miško perėjoje](screenshots/elin-dialogue.png)

## Saugyklos struktūra ir dokumentacija

| Vieta | Paskirtis |
| --- | --- |
| [GodotFiles/shattered-star](GodotFiles/shattered-star) | Paleidžiamas Godot projektas, scenos, GDScript kodas ir žaidimo ištekliai |
| [agent-tools](agent-tools) | Atrinkti vaizdų šaltiniai, paruošimo scenarijai ir užklausos |
| [screenshots](screenshots) | Konkurso pristatymo vaizdai |
| [GAME_DESIGN.md](GAME_DESIGN.md) | Žaidimo sumanymas ir scenos architektūra |
| [ART_DIRECTION.md](ART_DIRECTION.md) | Vizualiniai sprendimai ir išteklių paruošimas |
| [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md) | Kūrimo eiga, patikros ir viešinimo tvarka |
| [CHANGELOG.md](CHANGELOG.md) | Versijų pakeitimai |

## Dirbtinio intelekto naudojimas

Kuriant žaidimą naudoti DI įrankiai vaizdų koncepcijoms, kodo rengimui ir bandymams. Kūrėjas nustatė kryptį, atrinko rezultatus, peržiūrėjo pakeitimus ir patvirtino dabartinį stilių po kelių žaidžiamų iteracijų. Pirminės užklausos ir išteklių paruošimo eiga dokumentuoti [GENERATION.md](agent-tools/cartoon/GENERATION.md). Godot AI redaktoriaus papildinys pateikiamas pagal [MIT licenciją](GodotFiles/shattered-star/addons/godot_ai/LICENSE). Jo ryšio su DI klientu žaidimui paleisti nereikia.
