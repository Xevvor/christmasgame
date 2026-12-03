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
