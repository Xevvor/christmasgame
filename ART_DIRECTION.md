# Meno kryptis

Žiemos kryžkelė šviesi ir atvira, su šiltais žibintais. Labanoro girios pakraštyje vyrauja melsvas sniegas, tankesnės eglės ir prieblanda. Abu takai susitinka prie Senosios eglės. Skirtingos vietovės turi savitą paletę, erdvių išdėstymą ir žaidimo užduotį.

Pasaulis piešiamas 384×216 raiška su artimiausio taško filtravimu. Veikėjai turi aštuonių krypčių animacijas iš 24×32 kadrų. Pokalbių portretai sukomponuoti iš 64×64 sluoksnių. Sąsajoje naudojamas „IBM Plex Sans“ šriftas. Nuorodų lentelėse tamsų įrėžimą paryškina plona šilta apatinė briauna.

[Grafikos parengimas](agent-tools/cartoon/GENERATION.md)

Perskaitomų nuorodų antraštė raižoma tamsesniu ir sodresniu „IBM Plex Sans“ šriftu su silpnu šviesiu apatiniu kraštu. Paaiškinimas smulkesnis, o ilgesnė antraštė pritaikoma laisvam lentos plotui. Viršutinė vietovės lentelė turi 15 taškų aukščio medinį rėmelį, du nedidelius sniego kraštus ir atskirai blunkantį užrašą.

Senoji eglė išlaiko 78 × 89 taškų drobę ir kamieno atramos tašką. Atskiros asimetriškos šakos, tamsus indigo kontūras, šviesūs sniego paviršiai ir melsvas apatinis sluoksnis atkartoja gretimų eglių piešybą. Žemai matomos šaknys ir šakų forma išskiria senąjį medį.

## v0.0.8 · Medinės nuorodos, pergamentas ir giria

- Teksto neturinčios `plain.png`, `east.png` ir `west.png` lentos lieka medinių nuorodų pagrindas bei pasaulio ženklai. Komanda `uv run --no-project --with pillow python agent-tools/cartoon/prepare-carved-signs.py` iš jų ir skripte saugomų užrašų sukuria šešis 424 × 186 PNG. Antraštės sudėtos iš ranka apibrėžtų pikselinių raidžių. Paaiškinimui naudojamas „IBM Plex Sans“. Šviesus įrėžos kraštas ir tamsintas dugnas išlaiko medžio rieves. Nuorodos rodomos 212 × 93 žaidimo taškų plote artimiausio kaimyno filtru.
- Pergamento ritiniai piešiami atskirai nuo popieriaus ir užrašo. Išskleisto lapo plotis parenkamas pagal vardą. Traukiantis kraštams, jie dengia užrašą abipus centro.
- Girioje panaudotos 28 ankstesnės eglės (du piešiniai), 23 pušys (du piešiniai), 10 beržų (du piešiniai) ir trys ąžuolai (vienas piešinys). Pušų lajos turi po šešias lengvo siūbavimo pozas su nejudančia kamieno apačia. Lapuočiai stovi ramiai. Atkurti piešinius galima komanda `uv run --no-project --with pillow python agent-tools/cartoon/prepare-woodland-species.py`.

## v0.0.9 · Žibintų miestelis

Miestelio sniegas šiltesnis nei kryžkelėje ir girioje. Penkis medinius pastatus su gintariniais langais jungia rausvas aikštės grindinys ir žibintais pažymėtas rytinis kelias. Aikštę žymi papuošta eglė. Miestelio grindys ir dekoracijos piešiamos gimtuoju pasaulio masteliu.

Miestelio išteklius atkuria `uv run --no-project --with pillow python agent-tools/cartoon/prepare-town.py`. Pergamento galai sudėti iš dviejų atskirų ranka sužymėtų 12 × 22 pikselių piešinių. Juos atkuria `prepare-scroll-curls.py`, o šukės piešinį ir skambesį – `prepare-star-shard.py` tame pačiame aplanke.

## Žibintų miestelio ir žvaigždės piešiniai

Keturi fasadų planai – trobelė, namas su priestatu, dirbtuvės ir susirinkimų namai. Stogo šlaitai, išsikišę karnizai, matomi šoniniai fasadai, įgilinti langai ir pamatų šešėliai suteikia pastatams tūrio. Kiekvieno stogo sniego sluoksnis piešiamas pagal jo šlaitus. Takai siaurėja prie slenksčių, tvorų tiesės ir posūkiai žymi sklypus. Miestelio žibintai pakaitomis nukreipti į gatvę ar aikštę, o šviesa piešiama po liepsna. Eglės kamienas ir apatinės šakos išlaiko atramą, trys kadrai judina viršutinę lają ir perkelia žaisliukų atšvaitus.

Rūta vilki melsvą paltą, slyvų atspalvio kepurę ir koralų spalvos šaliką. Veide naudojami šilti rausvi odos tonai, o vario spalvos kasos sieja pasaulio piešinį ir portretą. Portretas naudoja esamas mirksėjimo, išraiškos ir kalbėjimo celes.

Dangaus žurnalo apvadą sudaro nevienodas audinio kraštas, žvaigždynų gijos ir žalvario ornamentai. Dvylikos šukių lūžiai išpiešti atskirai ir turi tamsią bei auksinę būsenas. Pranešimo juostelė kartoja žurnalo spalvas. Pasaulio šukės piešinį papildo švelni aureolė ir aukštyn kylančios nevienodos kibirkštys.

Piešinius atkuria `prepare-town.py`, `prepare-ruta.py` ir `prepare-celestial-art.py`. Jie naudoja „Pillow“ ir peržiūros mastelio nekeičia. Žr. [atkūrimo pastabas](agent-tools/cartoon/GENERATION.md).

## Pastatų orientacija ir stogai

Išorinius pavyzdžius nagrinėjame dėl konstrukcijos, perspektyvos ir aplinkos komponavimo. Žibintų miestelio pastatų planai, fasadai, stogai ir detalės kuriami savarankiškai pagal žaidimo paletę, vaizdo kampą ir pikselių mastelį. Šiaurėje matyti į aikštę atsukti fasadai. Pietuose matyti namų galinės sienos, o takai siekia šiaurinę jų pusę.

Stogo skardų arba lentelių eilės ir sniego kraštas projektuojami į tą pačią plokštumą. Kaminai ir karnizai padeda perskaityti šlaito kryptį. Trobelė turi nedidelį vainiką, dviaukštis namas – matomą sijų konstrukciją, salė – stogo antstatą ir įėjimo stogelį su girlianda, dirbtuvės – žemą priestatą ir malkų kiemą. Šešėliai ant sniego derinami prie pamatų, o kliūtys tvirtinamos prie pastatų pagrindo.

Šventinės eglės trijų sekundžių ciklas turi dvylika pozų su skirtinga šakų judėjimo faze. Sniegas ir žaisliukai juda kartu su šakomis. Kamieno pagrindas išlieka stabilus. Slyvų spalvos žurnalas ir radinio juostelė naudoja sendinto žalvario kraštus ir šviesų pergamento atspalvį.

## Žiemos veikėjai ir dialogo tęsinys

Keliautojo melsvai juodi plaukai išlenda iš žieminės kepurės, koralų spalvos šalikas plevėsuoja, o nugaroje matyti kuprinė. Rūta vilki ilgesnį melsvą paltą, nešioja slyvų spalvos kepurę ir dvi vario spalvos kasas. Elę išskiria aukštas bordo gobtuvas, akiniai ir šviesus kailio apvadas. Mikas nešioja žalsvai mėlyną kepurę, trumpą ochros spalvos striukę ir pasiuntinio krepšį.

Kiekvienoje iš aštuonių krypčių šešios ėjimo pozos perteikia pėdos kontaktą, svorio perkėlimą ir prasilenkimą. Rankos juda priešingai kojoms. Audinio judesys truputį vėluoja, o trys ramybės kadrai švelniai keičia laikyseną. Išoriniai personažų pavyzdžiai padėjo analizuoti judesių skaitomumą. Žaidime naudojami savarankiškai piešti siluetai ir pozos.

Dialogo portretai atkartoja veikėjų veidus ir aprangą. Esamas portreto mechanizmas keičia žvilgsnį, mirksėjimą ir burnos pozą pagal tekstą. E ženklas su žalvarine rodykle įleistas į apatinę dialogo lentelės juostą. Jis išryškėja perskaičius visą puslapį, o pasirinkimų metu lieka paslėptas.

## Varveklių ola

Melsvas ledas ir skalūno atspalvio uolų sluoksniai kuria šaltesnę aplinką nei lauke. Sniegas prie angos pereina į sutrūkinėjusį ledą. Uolų kyšuliai laiko aktyvius varveklius, o maži nejudantys varvekliai ir mineralai žymi tako pakraštį. Tolimiausiame vingyje takas baigiasi prie užšalusios kaskados. Vietiniai pavyzdžiai padėjo išnagrinėti uolų sluoksnius ir skaitomus ledo takus. Piešiniai sukurti šiam žaidimui.

v0.0.15 ola išlaiko skalūno ir melsvo ledo paletę. Atokios uolos patamsintos, o šviesą ant tako skaido drėgni ruožai. Tylūs lašai ir trumpi kristalų žybsniai matomi už takui svarbių ženklų.

## Užburtas eglių miškas

Melsvas sniegas ir tamsiai žalsvos eglės supa pasagos formos aikštelę. Trys originalūs eglių siluetai sudėti sluoksniais, paliekant atvirą kelią nuo olos angos iki šalčio aptrauktos šventovės. Pasiekus šventovę, vėsias žalsvas žiežirbas pamažu pakeičia auksinė runų šviesa.

## v0.0.16 · Siūbuojančios lajos ir drėgna ola

Miško aikštelės mėlynai žalią apšvietimą papildo pavienės žiežirbos. Lajos svyra per šešias pikselių pozas, o kamienas ir susidūrimų taškas lieka vietoje. Smulkų olos ledą laiko uolų briaunų šerkšnas. Miško kryptį išryškina melsvas šviesos ruožas, pėdsakai ir nedidelės žiežirbos.

## v0.0.17 · Pasakiškas eglynas

Turkio taką išryškina mėtų spalvos kepurėlės, alyviniai grybai ir jų šviesa ant sniego. Indigo pakraštyje blanksta eglės ir plaukia rūko juostos. Šventovės ratą žymi seno akmens inkrustacijos ir aiškus atskiras apšvietimas. Olos slenkstyje ledo plokštuma virsta sniegu tarp dviejų uolos pečių. Kuriant šviesos kontrastą ir sluoksnius žiūrėti [Ori and the Blind Forest](https://www.orithegame.com/blind-forest/) ir [Trine 4](https://www.frozenbyte.com/games/trine-4/) pavyzdžiai. Žaidime naudojami originalūs pikselių piešiniai.

## v0.0.18 · Elfas Gilius ir rogės

Giliaus vyšninėje kepurėje kabo varpelis, po ja matyti smailios ausys. Žalias žieminis švarkas, trumpi batai ir auksinė sagtis atkuriami jo pikselių pozoje bei animuotame portrete. Seno medinio [muziejinio rogių pavyzdžio](https://www.horniman.ac.uk/object/1968.380/) lenktos pavažos padėjo parinkti atpažįstamą originalios raudonos rogių piktogramos siluetą. HUD kortelė ir patvirtinimo pergamentas naudoja esamas šiltas medžio ir žalvario spalvas.
