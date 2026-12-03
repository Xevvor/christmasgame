extends RefCounted

const CONTROLS := [
	"WASD / rodyklės – judėti",
	"E / tarpas – kalbėti, skaityti, tęsti   Esc – užverti",
	"Rodyklės / W ir S – rinktis   F11 – visas ekranas",
	"Tab – Kelrodės žvaigždės šukės",
]
const MIKA_LINES := [
	"Patikrinau žibintus. Kol dar sninga, laikykis apšviesto tako.",
	"Prie senosios eglės pusnis siekia kelius. Pakraščiu praeisi greičiau.",
]
const ELIN_TOPICS := [
	{"text": "Kas nutiko Kelrodei žvaigždei?", "target": "star", "importance": &"story"},
	{"text": "Kur veda šis kelias?", "target": "trail"},
	{"text": "Ką žinai apie šukes?", "target": "shards"},
	{"text": "Ačiū. Man jau laikas keliauti.", "end": true},
]
const FOLLOW_UP := [
	{"text": "Norėčiau dar kai ko paklausti.", "target": "menu"},
	{"text": "Ačiū, Ele. Iki pasimatymo.", "end": true},
]
const ELIN := {
	"start": {
		"lines": ["Grinčas vėl iškrėtė šunybę.", "Per naktį jis užpustė miško taką. Pusnyse kojos klimpsta."],
		"moods": [&"concerned", &"concerned"], "choices": ELIN_TOPICS,
	},
	"menu": {"lines": ["Klausau."], "moods": [&"happy"], "choices": ELIN_TOPICS},
	"star": {
		"lines": ["Grinčas sudaužė Kelrodę žvaigždę. Be jos elniai neras kelio į žmonių namus.",
			"Turime surinkti visas dvylika šukių iki Kūčių vidurnakčio. Kitaip Kalėdų nebus."],
		"moods": [&"concerned", &"concerned"], "choices": FOLLOW_UP,
	},
	"trail": {
		"lines": ["Eik į rytus, pro žibintus. Už kryžkelės prasideda Labanoro girios pakraštys.",
			"Jei nori sutaupyti laiko, apeik pusnis tako pakraščiu."],
		"moods": [&"neutral", &"happy"], "choices": FOLLOW_UP,
	},
	"shards": {
		"lines": ["Žemėlapis rodo užšalusius ežerus, užburtą eglių mišką ir ledo tiltus. Vienas kelias veda net į Grinčo olą Lediniame kalne.",
			"Raštelio apačioje Grinčas paliko klausimą Kalėdų Seneliui. Ką Senelis padarė prieš penkiasdešimt metų? Senelis tik nusuko akis."],
		"moods": [&"neutral", &"concerned"], "choices": FOLLOW_UP,
	},
}
