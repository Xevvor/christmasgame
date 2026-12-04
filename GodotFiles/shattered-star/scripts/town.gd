extends "res://scripts/winter_crossing.gd"

const FLOOR := preload("res://art/cartoon/town/village-floor.png")
const WORKSHOP := preload("res://art/cartoon/town/workshop.png")
const CABIN := preload("res://art/cartoon/town/cabin.png")
const REAR_CABIN := preload("res://art/cartoon/town/cabin-rear.png")
const LODGE := preload("res://art/cartoon/town/lodge.png")
const FESTIVE_SPRUCE := preload("res://art/cartoon/town/festive-spruce.png")
const HALL := preload("res://art/cartoon/town/hall.png")
const FENCE_RETURN := preload("res://art/cartoon/town/fence-return.png")
const LANTERN_POOL := preload("res://art/cartoon/town/lantern-pool.png")
const FIREWOOD := preload("res://art/cartoon/forest/fallen-log.png")
const FENCE := preload("res://art/cartoon/town/fence.png")

const TREE_POSES := 12
const TREE_PERIOD := 3.2

var festive_tree: Sprite2D
var tree_time := 0.0

func _init() -> void:
	area_title = "Žibintų miestelis"
	entrances = {&"start": Vector2(231, 184), &"east": Vector2(604, 207), &"west": Vector2(36, 251),
		&"sleigh": Vector2(244, 228)}
	exit_rect = Rect2(620, 189, 20, 39)
	destination = "res://winter_crossing.tscn"
	destination_entrance = &"west"
	secondary_exits.append({"rect": Rect2(0, 235, 18, 38), "scene": "res://icicle_cave.tscn", "entrance": &"east"})

func populate() -> void:
	build_boundaries()
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = FLOOR
	floor_sprite.centered = false
	floor_sprite.z_index = -2
	add_child(floor_sprite)

	cabin(HALL, Vector2(244, 171), Vector2(91, 34))
	cabin(CABIN, Vector2(115, 174), Vector2(55, 25))
	cabin(LODGE, Vector2(359, 174), Vector2(76, 31))
	cabin(REAR_CABIN, Vector2(254, 311), Vector2(55, 25))
	cabin(WORKSHOP, Vector2(383, 305), Vector2(87, 29))
	festive_tree = place_prop(FESTIVE_SPRUCE, Vector2(274, 210), 11)
	festive_tree.hframes = TREE_POSES
	festive_tree.frame = 0
	festive_tree.offset.x = -33
	var wood := place_prop(FIREWOOD, Vector2(441, 301), 0)
	wood.scale = Vector2(0.55, 0.55)

	# Back and side of the cottage garden and the workshop's wood yard.
	fence(FENCE, Vector2(70, 163))
	fence(FENCE_RETURN, Vector2(33, 158))
	fence(FENCE, Vector2(453, 312))
	fence(FENCE_RETURN, Vector2(488, 313))
	town_lantern(Vector2(28, 232), false)
	add_sign(&"cave_route", Vector2(55, 231), -1)
	town_lantern(Vector2(185, 183), false)
	town_lantern(Vector2(312, 183), true)
	town_lantern(Vector2(151, 236), false)
	town_lantern(Vector2(324, 244), true)
	town_lantern(Vector2(418, 183), false)
	town_lantern(Vector2(519, 235), true)
	town_lantern(Vector2(578, 187), false)
	town_lantern(Vector2(610, 227), true)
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
	for point in [Vector2(79, 181), Vector2(169, 148), Vector2(309, 279),
			Vector2(416, 254), Vector2(547, 248), Vector2(592, 170)]:
		place_prop(SHRUB, point, 0)

	var mentor := add_villager("Rūta", preload("res://art/cartoon/town/ruta.png"),
		preload("res://art/cartoon/town/ruta-diagonals.png"), Vector2(225, 203), 0.94, [])
	mentor.portrait = preload("res://art/dialogue/ruta-portrait.png")
	mentor.branches = {
		"start": {
			"lines": [
				"Praėjusią naktį prie eglės kažkas blykstelėjo. Ryte ten radau auksinę šukę. Palaikyk delną virš jos. Jauti, kokia šilta?",
				"Iš Senelio dirbtuvių atnešė žinią: virš jų užgeso Kelrodė žvaigždė. Elfai sniege rado ilgus žalių nagų pėdsakus. Aplink juos sniegas pajuodo.",
				"Prie durų Grinčas paliko žemėlapį ir raštelį. Jis suskaldė žvaigždę į dvylika šukių ir jas išslapstė.",
				"Žvaigždė šimtmečius rodė elniams kelią. Jei iki Kūčių vidurnakčio jos nesurinksime, jie neras kelio į namus.",
				"Manau, ši šukė yra viena iš dvylikos. Paimk ją. Kelias į rytus nuves tave per Žiemos kryžkelę į girią.",
			],
			"moods": [&"concerned", &"concerned", &"neutral", &"concerned", &"happy"],
			"choices": [
				{"text": "Priimti šukę", "end": true, "importance": &"story",
					"event": give_shard.bind(mentor)},
			],
		},
		"follow_up": {
			"lines": ["Laimingo kelio. Girios pakraštyje žvilgtelėk už Senosios eglės. Ir ten mačiau panašią šviesą."],
			"moods": [&"happy"],
		},
	}
	if shards.has_shard(ShardProgress.FIRST_GIFT):
		mentor.branches["start"] = mentor.branches["follow_up"]
	mentor.lines.assign(mentor.branches["start"].lines)
	build_player()

func give_shard(mentor: Villager) -> void:
	if award_shard(ShardProgress.FIRST_GIFT):
		mentor.branches["start"] = mentor.branches["follow_up"]
		mentor.lines.assign(mentor.branches["start"].lines)

func _process(delta: float) -> void:
	super(delta)
	tree_time = fmod(tree_time + delta, TREE_PERIOD)
	festive_tree.frame = int(tree_time / TREE_PERIOD * TREE_POSES)

func cabin(art: Texture2D, point: Vector2, footprint: Vector2) -> void:
	place_prop(art, point, 0)
	barrier(point + Vector2(0, -footprint.y * 0.5 - 3), footprint)

func fence(art: Texture2D, point: Vector2) -> void:
	place_prop(art, point, 0)
	if art == FENCE_RETURN:
		barrier(point + Vector2(-10, -5), Vector2(23, 5))
		barrier(point + Vector2(9, -2), Vector2(20, 6))
	else:
		barrier(point + Vector2(0, -5), Vector2(42, 5))

func town_lantern(point: Vector2, faces_left: bool) -> void:
	var fixture := place_prop(LANTERN, point, 4, false)
	# Keep the collision and contact shadow at the post, mirror only the art.
	if faces_left:
		fixture.flip_h = true
		fixture.offset.x = 7 - LANTERN.get_width()
	var warmth := Sprite2D.new()
	warmth.texture = LANTERN_POOL
	warmth.position = Vector2(-7 if faces_left else 7, 2)
	warmth.z_index = -1
	fixture.add_child(warmth)
