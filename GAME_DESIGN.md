# Žaidimo sandara

Kelrodė žvaigždė sudaužyta į dvylika šukių. Elė ir Mikas pristato kelionę, kuri prasideda Žiemos kryžkelėje. Žaidėjas gali pasikalbėti su veikėjais, perskaityti nuorodas ir pereiti į Labanoro girios pakraštį.

- `crossing_display.tscn` rodo 384×216 pasaulį ir valdo perėjimą tarp vietovių. Pereinant išsaugomas tas pats žaidėjo veikėjas.
- `winter_crossing.gd` valdo kryžkelę ir artimiausio sąveikos objekto pasirinkimą. Pokalbių šakos įrašytos `winter_text.gd`.
- `dialogue_plaque.gd` rodo prie kalbančio veikėjo pririštą lentelę, portretą ir atsakymus. Auksinė žvaigždė žymi pagrindinę istorijos temą.
- `sign_reader.gd` rodo nuorodos stambų planą, kol veikėjas nevaikšto. Uždarius lentelę judėjimas atkuriamas.
- `forest_outskirts.gd` aprašo šiaurinį ir pietinį takus, susitinkančius prie Senosios eglės. Pusnies matomas kontūras lemia sulėtėjimo zoną. Persidengusios zonos poveikio nesumuoja.

Kiekviena vietovė turi savitą paletę, erdvių išdėstymą ir paskirtį. Atvira kryžkelė pristato veikėjus, o melsvoje girioje tenka rinktis tarp dviejų takų. Kelias už girios ir tolesnės istorijos dalys dar kuriami.
