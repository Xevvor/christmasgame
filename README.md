# Shattered Star · Sudužusi žvaigždė

**v0.0.21** – kalėdinio nuotykių žaidimo pradžia, kuriama konkursui „TECHIN Kalėdų vibe coding 2026“.

Gruodžio 23-iosios naktį virš Kalėdų Senelio dirbtuvių užgeso Kelrodė žvaigždė. Grinčas ją suskaldė į dvylika šukių. Jas reikia surasti iki Kūčių vidurnakčio, kad elniai vėl rastų kelią. Ką Kalėdų Senelis padarė prieš penkiasdešimt metų, tebėra paslaptis.

Žaidimas kuriamas konkurso metu. Dabar galima aplankyti penkias vietoves ir surinkti tris iš dvylikos šukių. Tab atveria žvaigždės rekonstrukciją. Surinktos šukės išsaugomos vietiniame įraše. Istorijos pabaiga dar kuriama.

## Kaip atsisiųsti ir paleisti

1. [Atsisiųsk projekto ZIP](https://github.com/Xevvor/christmasgame/archive/refs/heads/main.zip) ir išskleisk arba klonuok šią saugyklą.
2. Projekto tvarkytuvėje importuok `GodotFiles/shattered-star/project.godot`. Naudok **Godot 4.7.2**. Projektas naudoja „Compatibility“ atvaizdavimą.
3. Paspausk **F5**. Norint žaisti visu ekranu, paleisk žaidimą atskirame lange. Prireikus išjunk įterptąjį žaidimo vaizdą redaktoriuje.

| Klavišai | Veiksmas |
| --- | --- |
| WASD arba rodyklės | Judėti |
| E arba tarpo klavišas | Kalbėti, tęsti, patvirtinti atsakymą arba perskaityti nuorodą arba pasukti runų akmenį |
| ↑ ir ↓ arba W ir S | Pasirinkti atsakymą iš sąrašo |
| Esc | Baigti pokalbį, užverti nuorodą arba žvaigždės langą |
| Tab | Atverti arba užverti Kelrodės žvaigždės pažangą |
| R | Atverti kelionės į Žibintų miestelį patvirtinimą atrakinus roges |
| F1 | Atverti arba užverti valdymo kortelę |
| F11 | Įjungti arba išjungti viso ekrano režimą |

## Kur keliauti

| Vietovė | Ką joje rasi |
| --- | --- |
| Žibintų miestelis | Čia prasideda kelionė. Aikštėje pasikalbėk su Rūta. Ji pasiūlys pirmąją šukę. |
| Žiemos kryžkelė | Eik į rytus iš miestelio. Kryžkelėje sutiksi Elę ir Miką, o lentelės parodys kelią toliau. |
| Labanoro girios pakraštys | Už kryžkelės rinkis šiaurinį arba pietinį taką. Antroji šukė slepiasi girios pakraštyje. |
| Varveklių ola | Iš miestelio eik vakarų (kairiuoju) taku. Ola vingiuoja iki užšalusios kaskados. Šalia kaskados sniego takas veda pro uolų plyšį į mišką. |
| Užburtas eglių miškas | Sek snieguotu taku iki šventovės. Pasuk tris akmenis pagal šventovės raižinius ir priėjęs paimk atidengtą šukę. |

## Grinčo trukdžiai

| Grinčo trukdis | Būsena | Vieta |
| --- | --- | --- |
| 1. Klampios pusnys | Įgyvendintas. Pusnyje veikėjas juda perpus lėčiau. | Labanoro girios pakraštys |
| 2. Varvekliai | Įgyvendintas. Priartėjus varveklis dreba ir po sekundės pradeda kristi. | Varveklių ola |

[Oficialios užduotys, patikros ir įgyvendinimo įrašai](GRINCO_CHALLENGES.md).

## Žaidimo vaizdai

![Žibintų miestelio aikštė](screenshots/v013-zibintu-miestelis.png)

![Rūtos pokalbis su portretu](screenshots/v013-ruta.png)

![Žiemos kryžkelė](screenshots/v013-ziemos-kryzkele.png)

![Labanoro girios pakraštys ir Senoji eglė](screenshots/v013-labanoro-giria.png)

![Kelrodės žvaigždės rekonstrukcija](screenshots/v013-kelrode-zvaigzde.png)

![Varveklių olos anga](screenshots/v013-varvekliu-ola.png)

![Krintantis varveklis ir jo smūgio vieta](screenshots/v013-krintantis-varveklis.png)

Surinkus šukę už Senosios eglės arba šventovėje, Elfas Gilius atneša stebuklingas roges. Paspausk R arba rogių piktogramą, kad atvertum kelionės patvirtinimą į Žibintų miestelį. Jį užveria „Atšaukti“ arba Esc.

Bandant žaidimą Godot redaktoriuje arba derinimo versijoje, du atskiri **Alt + R** paspaudimai per dvi sekundes išvalo vietinę pažangą ir pradeda naują sesiją Žibintų miestelyje.

## Dokumentacija

- [Konkurso taisyklės ir oficiali istorija](COMPETITION_RULES.md)
- [Grinčo trukdžių sąrašas](GRINCO_CHALLENGES.md)
- [Vietovių pavadinimai ir terminai](LOCALIZATION.md)
- [Žaidimo dizainas](GAME_DESIGN.md) · [Pakeitimų žurnalas](CHANGELOG.md) · [Patikros](DEVELOPMENT_PROGRESS.md)
- [Išteklių licencijos](THIRD_PARTY_ASSETS.md) · [Kūrimo ir skelbimo tvarka](PUBLICATION_WORKFLOW.md)
- [Garso ištekliai](AUDIO_ASSETS.md)

Ankstesnės versijos pasiekiamos pagal Git žymas nuo `v0.0.1` iki `v0.0.4`, jei jos yra jūsų kopijoje. Godot AI priedas licencijuotas pagal MIT. Žaisti galima be priedo ryšio. Kuriant žaidimą ir meno išteklius naudoti DI įrankiai.
