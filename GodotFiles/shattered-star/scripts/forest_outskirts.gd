extends "res://scripts/winter_crossing.gd"

const MAIN := [Vector2(0,207), Vector2(76,207), Vector2(128,192), Vector2(203,238),
	Vector2(270,251), Vector2(329,232), Vector2(384,205), Vector2(426,192),
	Vector2(464,211), Vector2(507,188), Vector2(545,137), Vector2(631,125)]
const BYPASS := [Vector2(118,193), Vector2(151,158), Vector2(195,135), Vector2(239,145),
	Vector2(278,173), Vector2(317,193), Vector2(363,213)]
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
	var woods := [
		Vector2(18,98),Vector2(38,113),Vector2(62,99),Vector2(73,122),Vector2(101,90),Vector2(109,120),
		Vector2(134,94),Vector2(154,109),Vector2(168,72),Vector2(199,87),Vector2(218,76),Vector2(234,99),
		Vector2(260,97),Vector2(285,115),Vector2(299,101),Vector2(318,132),Vector2(332,119),Vector2(352,143),
		Vector2(379,113),Vector2(414,105),Vector2(434,131),Vector2(455,142),Vector2(477,122),Vector2(500,97),
		Vector2(522,85),Vector2(546,73),Vector2(571,87),Vector2(599,74),Vector2(624,95),
		Vector2(18,273),Vector2(45,253),Vector2(61,282),Vector2(78,313),Vector2(104,264),Vector2(117,287),
		Vector2(130,256),Vector2(149,299),Vector2(172,287),Vector2(183,314),Vector2(204,292),Vector2(223,315),
		Vector2(250,300),Vector2(270,326),Vector2(289,306),Vector2(309,328),Vector2(332,290),Vector2(355,304),
		Vector2(379,273),Vector2(398,301),Vector2(412,262),Vector2(438,267),Vector2(455,293),Vector2(479,253),
		Vector2(502,269),Vector2(524,230),Vector2(552,242),Vector2(570,211),Vector2(601,227),Vector2(620,201),
		Vector2(196,187),Vector2(222,198),Vector2(247,192),Vector2(275,219),Vector2(314,164)]
	for i in range(woods.size()):
		var tree := WindTree.new()
		tree.name = "Spruce%d" % i
		tree.position = woods[i]
		tree.phase = i * 0.77
		tree.scale = Vector2.ONE * (0.78 if i % 5 == 0 else 1.0)
		tree.plant(PINES[0 if i % 4 == 0 else 1])
		add_ground_detail(tree, 8)
		world.add_child(tree)
	place_prop(LANTERN, Vector2(47, 223), 4)
	add_sign(&"return", Vector2(70, 190), "Žiemos kryžkelė", -1, "Atgal palei miško pakraštį")
	add_sign(&"bypass", Vector2(145, 183), "Šiaurinis takas", 1, "Į šiaurės rytus – mažiau pusnių")
	add_sign(&"old_spruce", Vector2(374, 184), "Senoji eglė", 0, "Čia vėl susitinka abu takai")
	add_sign(&"timber", Vector2(548, 153), "Užburtas eglių miškas", 1, "Taką užtvėrė išvirtę medžiai")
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
