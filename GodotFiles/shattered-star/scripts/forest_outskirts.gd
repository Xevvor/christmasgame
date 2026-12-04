extends "res://scripts/winter_crossing.gd"

const MAIN := [Vector2(0,207), Vector2(76,207), Vector2(128,192), Vector2(203,238),
	Vector2(270,251), Vector2(329,232), Vector2(384,205), Vector2(426,192),
	Vector2(464,211), Vector2(507,188), Vector2(545,137), Vector2(631,125)]
const BYPASS := [Vector2(118,193), Vector2(151,158), Vector2(195,135), Vector2(239,145),
	Vector2(278,173), Vector2(317,193), Vector2(363,213)]
enum Species { SPRUCE, PINE, BIRCH, OAK }

const SCOTS_PINES := [
	preload("res://art/cartoon/forest/scots-pine-1.png"),
	preload("res://art/cartoon/forest/scots-pine-2.png"),
]
const BIRCHES := [
	preload("res://art/cartoon/forest/birch-1.png"),
	preload("res://art/cartoon/forest/birch-2.png"),
]
const OAK := preload("res://art/cartoon/forest/oak.png")

const DeepSnow := preload("res://scripts/deep_snow.gd")
const OLD_SPRUCE := preload("res://art/cartoon/forest/old-spruce.png")
const LOG := preload("res://art/cartoon/forest/fallen-log.png")
const STONE := preload("res://art/cartoon/forest/root-stone.png")
const FLOOR := preload("res://art/cartoon/forest/woodland-floor.png")
const BANK := preload("res://art/cartoon/forest/terrain-drift-bank.png")
const RIDGE := preload("res://art/cartoon/forest/terrain-drift-sweep.png")
const HOLLOW := preload("res://art/cartoon/forest/terrain-drift-inlet.png")
const NORTH_LIP := preload("res://art/cartoon/forest/terrain-drift-north.png")

func _init() -> void:
	area_title = "Labanoro girios pakraštys"
	entrances = {&"west": Vector2(34, 207), &"start": Vector2(34, 207)}
	exit_rect = Rect2(0, 189, 19, 38)
	destination = "res://winter_crossing.tscn"
	destination_entrance = &"east"

func uses_woodland_air() -> bool:
	return true

func populate() -> void:
	build_boundaries()
	ground.hide()
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = FLOOR
	floor_sprite.centered = false
	floor_sprite.z_index = -2
	add_child(floor_sprite)
	world.modulate = Color("#b7cee2")
	for y in range(24):
		for x in range(40):
			var cell := Vector2i(x, y)
			var mask := 0
			for corner in range(4):
				var sample := Vector2(cell + Vector2i(corner % 2, corner >> 1)) * 16
				if is_trail(sample):
					mask |= 1 << corner
			ground.set_cell(cell, 0, Vector2i(mask, posmod(hash(cell), 4)))
	# Reuse the established trunk sockets and collision footprints.
	var woods := [
		Vector3i(18, 98, Species.PINE),
		Vector3i(38, 113, Species.PINE),
		Vector3i(62, 99, Species.OAK),
		Vector3i(73, 122, Species.PINE),
		Vector3i(101, 90, Species.BIRCH),
		Vector3i(109, 120, Species.BIRCH),
		Vector3i(134, 94, Species.SPRUCE),
		Vector3i(154, 109, Species.PINE),
		Vector3i(168, 72, Species.SPRUCE),
		Vector3i(199, 87, Species.PINE),
		Vector3i(218, 76, Species.PINE),
		Vector3i(234, 99, Species.PINE),
		Vector3i(260, 97, Species.BIRCH),
		Vector3i(285, 115, Species.SPRUCE),
		Vector3i(299, 101, Species.PINE),
		Vector3i(318, 132, Species.SPRUCE),
		Vector3i(332, 119, Species.PINE),
		Vector3i(352, 143, Species.BIRCH),
		Vector3i(379, 113, Species.BIRCH),
		Vector3i(414, 105, Species.PINE),
		Vector3i(434, 131, Species.OAK),
		Vector3i(455, 142, Species.PINE),
		Vector3i(477, 122, Species.SPRUCE),
		Vector3i(500, 97, Species.BIRCH),
		Vector3i(522, 85, Species.PINE),
		Vector3i(546, 73, Species.PINE),
		Vector3i(571, 87, Species.SPRUCE),
		Vector3i(599, 74, Species.PINE),
		Vector3i(624, 95, Species.SPRUCE),
		Vector3i(18, 273, Species.PINE),
		Vector3i(45, 253, Species.PINE),
		Vector3i(61, 282, Species.SPRUCE),
		Vector3i(78, 313, Species.SPRUCE),
		Vector3i(104, 264, Species.BIRCH),
		Vector3i(117, 287, Species.BIRCH),
		Vector3i(130, 256, Species.PINE),
		Vector3i(149, 299, Species.SPRUCE),
		Vector3i(172, 287, Species.PINE),
		Vector3i(183, 314, Species.SPRUCE),
		Vector3i(204, 292, Species.SPRUCE),
		Vector3i(223, 315, Species.SPRUCE),
		Vector3i(250, 300, Species.BIRCH),
		Vector3i(270, 326, Species.PINE),
		Vector3i(289, 306, Species.SPRUCE),
		Vector3i(309, 328, Species.SPRUCE),
		Vector3i(332, 290, Species.PINE),
		Vector3i(355, 304, Species.PINE),
		Vector3i(379, 273, Species.OAK),
		Vector3i(398, 301, Species.SPRUCE),
		Vector3i(412, 262, Species.BIRCH),
		Vector3i(438, 267, Species.SPRUCE),
		Vector3i(455, 293, Species.SPRUCE),
		Vector3i(479, 253, Species.SPRUCE),
		Vector3i(502, 269, Species.PINE),
		Vector3i(524, 230, Species.SPRUCE),
		Vector3i(552, 242, Species.PINE),
		Vector3i(570, 211, Species.SPRUCE),
		Vector3i(601, 227, Species.SPRUCE),
		Vector3i(620, 201, Species.SPRUCE),
		Vector3i(196, 187, Species.SPRUCE),
		Vector3i(222, 198, Species.SPRUCE),
		Vector3i(247, 192, Species.SPRUCE),
		Vector3i(275, 219, Species.SPRUCE),
		Vector3i(314, 164, Species.SPRUCE),
	]
	for i in range(woods.size()):
		var tree := WindTree.new()
		var stand: Vector3i = woods[i]
		tree.name = "%s%d" % [Species.keys()[stand.z].capitalize(), i]
		tree.position = Vector2(stand.x, stand.y)
		tree.phase = i * 0.77
		tree.scale = Vector2.ONE * (0.78 if i % 5 == 0 else 1.0)
		match stand.z:
			Species.PINE:
				tree.plant(SCOTS_PINES[i % SCOTS_PINES.size()])
			Species.BIRCH:
				tree.plant(BIRCHES[i % BIRCHES.size()], 1)
			Species.OAK:
				tree.plant(OAK, 1)
			_:
				tree.plant(PINES[0 if i % 4 == 0 else 1])
		add_ground_detail(tree, 8)
		world.add_child(tree)
	place_prop(LANTERN, Vector2(47, 223), 4)
	add_sign(&"return", Vector2(70, 190), -1)
	add_sign(&"bypass", Vector2(145, 183), 1)
	add_sign(&"old_spruce", Vector2(374, 184), 0)
	add_sign(&"timber", Vector2(548, 153), 0)
	place_prop(OLD_SPRUCE, Vector2(398, 169), 13)
	place_prop(LANTERN, Vector2(414, 191), 4)
	for point in [Vector2(108,235),Vector2(288,285),Vector2(584,126),Vector2(604,148)]:
		place_prop(LOG, point, 0)
		barrier(point + Vector2(0,-6), Vector2(39, 9))
	for point in [Vector2(159,222),Vector2(176,164),Vector2(263,200),Vector2(354,246),Vector2(375,170),Vector2(423,179),Vector2(438,168),Vector2(522,155),Vector2(567,148)]:
		place_prop(STONE, point, 5)
	for point in [Vector2(27,240),Vector2(99,171),Vector2(170,268),Vector2(206,161),Vector2(321,270),Vector2(488,167),Vector2(551,102)]:
		place_prop(SHRUB, point, 0)
	barrier(Vector2(598, 133), Vector2(44, 32))
	add_drift(Vector2(161, 220), HOLLOW)
	add_drift(Vector2(219, 268), BANK)
	add_drift(Vector2(276, 275), RIDGE)
	add_drift(Vector2(481, 222), HOLLOW)
	add_drift(Vector2(214, 149), NORTH_LIP)
	build_player()
	place_shard(ShardProgress.OLD_SPRUCE, Vector2(429, 147))

func add_drift(point: Vector2, art: Texture2D) -> void:
	var patch := DeepSnow.new()
	patch.position = point
	patch.artwork = art
	add_child(patch)
	snowdrifts.append(patch)

func is_trail(point: Vector2) -> bool:
	var clearing := (point - Vector2(399, 203)) / Vector2(55, 37)
	return clearing.length_squared() < 1.0 or near_path(point, MAIN, 16.0) or near_path(point, BYPASS, 11.0)

func near_path(point: Vector2, path: Array, width: float) -> bool:
	for i in range(1, path.size()):
		var edge := Geometry2D.get_closest_point_to_segment(point, path[i - 1], path[i])
		if point.distance_squared_to(edge) < width * width:
			return true
	return false
