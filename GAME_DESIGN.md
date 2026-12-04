# Žaidimo sandara

Kelrodė žvaigždė sudaužyta į dvylika šukių. Elė ir Mikas pristato kelionę, kuri prasideda Žiemos kryžkelėje. Žaidėjas gali pasikalbėti su veikėjais, perskaityti nuorodas ir pereiti į Labanoro girios pakraštį.

- `crossing_display.tscn` rodo 384×216 pasaulį ir valdo perėjimą tarp vietovių. Pereinant išsaugomas tas pats žaidėjo veikėjas.
- `winter_crossing.gd` valdo kryžkelę ir artimiausio sąveikos objekto pasirinkimą. Pokalbių šakos įrašytos `winter_text.gd`.
- `dialogue_plaque.gd` rodo prie kalbančio veikėjo pririštą lentelę, portretą ir atsakymus. Auksinė žvaigždė žymi pagrindinę istorijos temą.
- `sign_reader.gd` rodo nuorodos stambų planą, kol veikėjas nevaikšto. Uždarius lentelę judėjimas atkuriamas.
- `forest_outskirts.gd` aprašo šiaurinį ir pietinį takus, susitinkančius prie Senosios eglės. Pusnies matomas kontūras lemia sulėtėjimo zoną. Persidengusios zonos poveikio nesumuoja.

Kiekviena vietovė turi savitą paletę, erdvių išdėstymą ir paskirtį. Atvira kryžkelė pristato veikėjus, o melsvoje girioje tenka rinktis tarp dviejų takų. Kelias už girios ir tolesnės istorijos dalys dar kuriami.

## v0.0.9 · Miestelis ir šukių eiga

Žaidimas prasideda Žibintų miestelio aikštėje prie Rūtos. Rytinis kelias veda į Žiemos kryžkelės vakarus, o tolesnis rytinis išėjimas – į Labanoro girios pakraštį. Abiem keliais galima grįžti. Kiekviena vietovė turi savo pavadinimą, įėjimo taškus ir perėjimo zonas.

`crossing_display.gd` vienai sesijai saugo `ShardProgress` ir perduoda tą pačią būseną visoms vietovėms. Dvylikos bitų kaukė turi pastovią tapatybę kiekvienai šukei ir atmeta pakartotinius surinkimus. Failų išsaugojimas dar neįdiegtas. Pirmąją šukę galima priimti Rūtos pokalbyje, antrąją paimti priėjus už Senosios eglės. Tab perjungia žvaigždės langą, Esc jį užveria, o atvertas langas pristabdo veikėjo judesį ir pokalbio įvestį.

Pergamento kraštai susukami per 300 ms ir išvyniojami per 340 ms. Pasaulio blukimas ir perėjimai vyksta lygiagrečiai. Sutraukus lapą įrašomas paskutinės pasiektos vietovės pavadinimas.

## Žibintų miestelis ir pirmoji šukė

Miestelis ir Rūta yra originalūs „Shattered Star“ papildymai. Prie miestelio eglės Rūta randa sniege šiltą šukę. Ji pasakoja apie žinią iš Kalėdų Senelio dirbtuvių ir Grinčo raštelį. Tik perskaitęs pasiūlymą ir pasirinkęs „Priimti šukę“, žaidėjas gauna šukę. Uždarius pokalbį anksčiau, įžanga kartojama. Atsiėmus šukę, Rūta trumpai nurodo kelią į girią.

Oficialioje istorijoje Kelrodė žvaigždė užgęsta gruodžio 23-iosios naktį virš Senelio dirbtuvių, o elniai netenka kelrodžio. Grinčo žemėlapis ir raštelis nustato dvylikos šukių tikslą iki Kūčių vidurnakčio. Laikmatis žaidime nenaudojamas. Penkiasdešimties metų senumo mįslė ir Grinčo motyvai lieka atviri. Aikštės eglės viršūnėje yra paprastas papuošalas.

Žvaigždės žurnalo atlase kiekviena celė atitinka pastovų šukės numerį (0–11). Trys eilės rodo trūkstamas šukes, tolesnės trys – auksines. Žaidime šiuo metu gaunamos 0 (Rūtos dovana) ir 1 (už Senosios eglės). Kiti numeriai rezervuoti būsimam turiniui.

## Dialogo puslapiai

Sakiniai grupuojami pagal „Godot TextParagraph“ apskaičiuotas eilutes. Į vieną puslapį telpa iki trijų eilučių. Puslapiai paveldi pradinės pastraipos portreto išraišką. Kai visas kitas sakinys netelpa, jis perkeliamas į kitą puslapį. Aiškūs pastraipų lūžiai išlaikomi. Santrumpos ir minčių tęsiniai po daugtaškio atpažįstami prieš matuojant eilutes. Per ilgas sakinys sukelia perspėjimą ir padalijamas į skaitomas eilutes, kad visas tekstas liktų pasiekiamas. Kuriant dialogą, tokį sakinį reikia perrašyti į kelis natūralius sakinius.

Rūtos dovaną tebeįjungia tik paskutinis pasirinkimas. Elės paaiškinimas apie raštelį išlaiko atvirą klausimą, ką Kalėdų Senelis padarė prieš penkiasdešimt metų.

## Varveklių ola

Vakarinis Žibintų miestelio takas ir rytinė olos anga sudaro abipusį perėjimą. Olą sudaro vingiuotas takas iki užšalusios kaskados. Pirmos iškyšos plati aikštelė leidžia pamatyti įspėjimą ir atsitraukti. Kituose vingiuose veikia ta pati taisyklė. Smūgis trumpam sustabdo judesį. Nukritę varvekliai lieka sudužę iki kito įėjimo į olą.

## v0.0.14 · Ėjimo ritmas

Šešios kiekvienos krypties pozos keičiamos pagal tikrą veikėjo poslinkį po susidūrimų, kas šešis nueitus pikselius. Posūkis einant išlaiko žingsnio fazę. Sustojus rodoma ramybės animacija.

## v0.0.15 · Užburto eglių miško aikštelė

Tolimajame olos take, į rytus nuo užšalusios kaskados, melsvos angos slenkstis perkelia į mišką. Miško takas grįžta prie kaskados. Anga panaudoja esamo tako galą. Olos sienų susidūrimų kontūras ir šešios varveklių iškyšos išlaiko v0.0.14 išdėstymą.

Pirmoji miško aikštelė, šventovė ir galvosūkis yra originalūs „Shattered Star“ papildymai oficialioje Užburto eglių miško vietovėje. Ant šventovės iškalta mėnulio, eglės ir žvaigždės eilė. Rodyklės veda iš kairės į dešinę. Tie patys ženklai išraižyti trijuose aplink šventovę stovinčiuose akmenyse. Prie akmens spaudžiamas įprastas sąveikos klavišas. Teisingą prisilietimą žymi auksinis ženklas ir kylantis skambesys. Klaida užgesina seką ir suskamba žemesniu tonu. Trečias teisingas prisilietimas įrašo šukę į esamą žurnalą ir palieka šventovę įžiebtą iki sesijos pabaigos. Išėjus dar neišsprendus galvosūkio, dalinė seka atstatoma.

## v0.0.16 · Besisukantys runų akmenys

Sąveikos klavišas pasuka pasirinktą akmenį per mėnulio, eglės ir žvaigždės simbolius. Šventovės stulpeliai paryškina atitinkančius akmenis. Kairėje turi būti mėnulis, viduryje žvaigždė, dešinėje eglė. Akmenis galima sukti bet kokia tvarka. Sutapus visiems simboliams pjedestalas nusileidžia ir šukę reikia paimti priėjus. Išspręsta šventovė ir nepaimta šukė išlieka sugrįžus toje pačioje sesijoje. Kol galvosūkis neišspręstas, akmenys grįžta į pradines padėtis išėjus iš miško.

Keliautojo aštuonios ėjimo pozos keičiamos kas 3,75 nueito pikselio. Šešios miestelėnų pozos keičiamos kas 3,5 pikselio. Poslinkis skaičiuojamas po susidūrimo.

## v0.0.17 · Šventovės atvėrimo eiga

Akmenų simboliai atsinaujina posūkio viduryje, o sutapimą rodo nusistovėjusi akmens pusė. Atvėrimas trunka 7,35 s. Įsižiebimas vyksta 0,00–0,80 s, prabudimas 0,80–2,00 s, nusileidimas 2,00–5,55 s, galutinis smūgis 5,55–6,25 s, šukės pasirodymas 6,25–7,35 s. Judėjimą paryškina valdomas kameros virpėjimas ir nekintanti grindų lizdo briauna. Išspręstą būseną saugo ta pati sesija, o šukė suteikiama tik ją paėmus.

## v0.0.18 · Stebuklingos rogės

Elfas Gilius ir Kalėdų Senelio dovana yra originalūs „Shattered Star“ papildymai. Roges gyvai atrakina pirmoji surinkta šukė su indeksu 1 arba 2. Pokalbis vartoja esamą dialogo lentelę. Pasibaigus pokalbiui, piktograma nuskrieja į kairį HUD kraštą. R ir piktograma prašo patvirtinimo. „Keliauti“ paleidžia žiežirbas ir varpelius, paskui naudoja esamą vietovės perėjimą į miestelio aikštę. „Atšaukti“ ir Esc išlaiko dabartinę vietovę. Į miestelį atvykstama su tuo pačiu žaidėjo objektu.

Vietinis įrašas laiko šukių bitų kaukę. Vieta, nepaimta šukė ir dalinės užduočių būsenos lieka sesijoje. Rogių būsena išvedama iš 1 ir 2 bitų, tad nereikia atskiro perkėlimo lauko arba būtinybės pakartoti sceną po paleidimo iš naujo.

## v0.0.19 · Rogių pateikimas ir bandymo perkrovimas

Gilius ateina iš už vakarinio kadro krašto esamu taku. Už Senosios eglės jis apeina ją pietine proskyna. Eglyne jis ateina nuo olos link šventovės. Pirma jo eilutė tiesiai įvardija Kalėdų Senelio dovaną. Po dialogo rogių piktograma išryškėja per 0,46 s, centre lieka 0,76 s, per 1,02 s lanku nuskrieja kairėn ir per 0,36 s nusistovi rėmelyje. Po to pasitraukia kinematografinės juostos. Kelionės patvirtinimas išlaiko atskirus „Keliauti“ ir „Atšaukti“ veiksmus. Atvėrus langą, parenkamas „Atšaukti“.

Derinimo versijoje Alt + R parodo įspėjimą. Antras atskiras paspaudimas per dvi sekundes įrašo tuščią šukių kaukę ir iš naujo paleidžia pagrindinę sceną. Išvalomos visos šukės ir iš jų išvedama rogių prieiga. Nauja sesija atkuria pradines runas, užvertą šventovę, pradinius dialogus, vietovę ir Keliautojo padėtį. Nustatymai nepriklauso pažangos įrašui. Palaikytas klavišas antro paspaudimo nesukuria.

## v0.0.20 · Giliaus ir rogių meninė apdaila

Gilių sieja lenkta kepurė, vario spalvos plaukai, žalias paltas ir pasiuntinio krepšys. Pokalbio portretas išlaiko atskiras atmerktų akių, mirksnio, žvilgsnio ir lūpų pozas. Dovaną atidengia netolygios auksinės žiežirbos, o jos skrydžio lanką trumpai seka dulkės. Ankstesnė atvėrimo ir nusistovėjimo trukmė bei atrakinimo eiga išlaikytos.

## v0.0.21 · Kelionės žiemos efektas

Kelionės patvirtinimas išlaiko ankstesnį išdėstymą ir IBM Plex Sans šriftą. Tekstas naudoja dvigubą vietovių iškabų rastravimo tankį. Rogių mygtuką paaiškina jo piktograma ir R žyma. Pasirinkus keliauti, prieš užtemimą du trumpi gūsiai pakelia snaiges nuo Keliautojo kojų. Miestelyje snaigės praretėja ryškėjant vaizdui. Varpeliai ir perėjimo trukmė išlaikyti.

## Kitas etapas · Ledo tarpeklis

Prieiga už runų šventovės atsivers paėmus eglyno šukę. Magiškas miškas palaipsniui pereis į apsnigtas kalnų uolas. Grinčas pasirodys ant nepasiekiamos atbrailos, trumpai pasišaipys lietuviškai ir ims mėtyti anglis. Anglys duš, skleis juodus dūmus ir trumpam patamsins ekraną. Tarpeklyje planuojami griūvantys ledo tiltai ir saugios aikštelės. Susidūrimas baigsis perėjus zoną, o gale bus kita šukė. Paliekama vieta būsimam takui į Užšalusį ežerą. Šie planai dar neįgyvendinti.
