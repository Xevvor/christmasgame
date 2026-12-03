extends "res://scripts/winter_crossing.gd"

const FLOOR := preload("res://art/cartoon/town/village-floor.png")
const WORKSHOP := preload("res://art/cartoon/town/workshop.png")
const CABIN := preload("res://art/cartoon/town/cabin.png")
const LODGE := preload("res://art/cartoon/town/lodge.png")
const FESTIVE_SPRUCE := preload("res://art/cartoon/town/festive-spruce.png")
const FIREWOOD := preload("res://art/cartoon/forest/fallen-log.png")
const FENCE := preload("res://art/cartoon/town/fence.png")

func _init() -> void:
	area_title = "Žibintų miestelis"
	entrances = {&"start": Vector2(231, 184), &"east": Vector2(604, 207)}
	exit_rect = Rect2(620, 189, 20, 39)
	destination = "res://winter_crossing.tscn"
	destination_entrance = &"west"

func populate() -> void:
	build_boundaries()
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = FLOOR
	floor_sprite.centered = false
	floor_sprite.z_index = -2
	add_child(floor_sprite)

	cabin(WORKSHOP, Vector2(244, 171))
	cabin(CABIN, Vector2(115, 174))
	cabin(LODGE, Vector2(359, 174))
	cabin(CABIN, Vector2(254, 311))
	cabin(LODGE, Vector2(383, 305))
	place_prop(FESTIVE_SPRUCE, Vector2(274, 210), 11)
	var wood := place_prop(FIREWOOD, Vector2(286, 286), 0)
	wood.scale = Vector2(0.55, 0.55)
	for point in [Vector2(70, 164), Vector2(153, 162), Vector2(408, 159), Vector2(324, 302)]:
		place_prop(FENCE, point, 0)
		barrier(point, Vector2(43, 5))
	for point in [Vector2(189, 181), Vector2(304, 178), Vector2(150, 231), Vector2(321, 240),
			Vector2(436, 189), Vector2(498, 226), Vector2(557, 190), Vector2(608, 226)]:
		place_prop(LANTERN, point, 4)
	for point in [Vector2(67, 117), Vector2(80, 153), Vector2(147, 108), Vector2(175, 130),
			Vector2(312, 124), Vector2(399, 110), Vector2(428, 144), Vector2(456, 158),
			Vector2(496, 137), Vector2(527, 161), Vector2(575, 135), Vector2(617, 142),
			Vector2(66, 308), Vector2(92, 298), Vector2(127, 334), Vector2(163, 300),
			Vector2(196, 331), Vector2(317, 337), Vector2(410, 335), Vector2(464, 286),
			Vector2(495, 301), Vector2(540, 277), Vector2(564, 319), Vector2(619, 292)]:
		var tree := WindTree.new()
		tree.position = point
		tree.phase = point.x * 0.073
		tree.plant(PINES[int(point.x) % 2])
		add_ground_detail(tree, 8)
		world.add_child(tree)
	for point in [Vector2(110, 178), Vector2(169, 148), Vector2(309, 279),
			Vector2(406, 242), Vector2(550, 213), Vector2(590, 181)]:
		place_prop(SHRUB, point, 0)

	var mentor := add_villager("Rūta", ELIN_ART, ELIN_DIAGONALS, Vector2(225, 203), 0.86,
		["Grinčas sudaužė Kelrodę žvaigždę į dvylika šukių. Be jos Kalėdų Senelio elniai pasiklys.",
		"Surask visas šukes iki Kūčių vidurnakčio. Apšviestas kelias į rytus veda į Žiemos kryžkelę."])
	mentor.branches = {
		"start": {
			"lines": mentor.lines,
			"choices": [
				{"text": "Paimti šukę", "target": "gift", "importance": &"story",
					"event": give_shard.bind(mentor)},
			],
		},
		"gift": {
			"lines": ["Radau ją prie dirbtuvių. Paspausk Tab ir apžiūrėk žvaigždę.",
				"Girios pakraštyje žvilgtelėk už Senosios eglės. Ten mačiau panašią šviesą."],
		},
	}
	if shards.has_shard(ShardProgress.FIRST_GIFT):
		mentor.branches["start"] = mentor.branches["gift"]
	mentor.sprite.self_modulate = Color("#dce8aa")
	build_player()

func give_shard(mentor: Villager) -> void:
	if award_shard(ShardProgress.FIRST_GIFT):
		mentor.branches["start"] = mentor.branches["gift"]

func cabin(art: Texture2D, point: Vector2) -> void:
	place_prop(art, point, 0)
	barrier(point + Vector2(0, -13), Vector2(art.get_width() - 13, 30))
