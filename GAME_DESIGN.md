# Žaidimo sumanymas

*Shattered Star* – kalėdinės paslapties nuotykis iš viršaus. Šis prototipas skirtas išbandyti, kaip jaučiasi kelionė per apsnigtą mišką ir kaip veikėjai reaguoja į žaidėją. **Winter Crossing** yra viena kompaktiška vietovė su vingiuotu taku, žibintais ir dviem pašnekovais.

## Veikėjai ir sąveika

- **Traveler** – valdomas keliautojas. Juda iš karto, o įstrižai jo greitis išlieka toks pat. Sustojęs veikėjas išlaiko paskutinę judėjimo kryptį.
- **Elin** prižiūri perėją ir kalbasi stovėdamas vienoje vietoje.
- **Mika** eina trumpu maršrutu. Patikrina, ar kitas žingsnis laisvas, palaukia kliūties arba renkasi laisvą maršruto tašką. Pokalbio metu atsisuka į žaidėją, sustoja ir po pokalbio tęsia kelią.

## Scenos architektūra

| Dalis | Paskirtis |
| --- | --- |
| `winter_crossing.tscn` | Redaguojamas `TileMapLayer`, pagal Y koordinatę rikiuojamas pasaulis ir sąsajos sluoksnis |
| `winter_crossing.gd` | Veikėjų ir rekvizitų išdėstymas, kamera, sąveika ir dialogų rodymas |
| `winter_actor.gd`, `player.gd`, `villager.gd` | Animacijos, judėjimas, kojų susidūrimo formos ir patruliavimo būsenos |
| `wind_tree.gd` | Kadrinė lajos animacija su nejudančiu kamienu |
| `crossing_ground_detail.gd`, `crossing_snow.gd` | Kontaktiniai šešėliai, žibintų šviesa ir pasaulio erdvėje krintantis sniegas |

Kamera seka keliautoją žemėlapio ribose. Medžiai, veikėjai ir tinkami rekvizitai rikiuojami pagal jų sąlyčio su žeme taškus. Sniego lauko koordinatės nepriklauso nuo kameros. Kiekvienam kadrui apskaičiuojamos tik arti matomos srities esančios snaigės.

v0.0.4 apima vieną vietovę ir du trumpus pokalbius. Sąsaja ir dialogai anglų kalba. Žaidimo garsas dar nepridėtas.
