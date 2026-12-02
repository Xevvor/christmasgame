extends "res://scripts/winter_crossing.gd"

const TRAIL := [Vector2(0, 207), Vector2(92, 207), Vector2(175, 177),
	Vector2(252, 205), Vector2(330, 247), Vector2(411, 227),
	Vector2(480, 179), Vector2(560, 146), Vector2(640, 131)]
const DeepSnow := preload("res://scripts/deep_snow.gd")

func _init() -> void:
	area_title = "Labanoro girios pakraštys"
	entrances = {&"west": Vector2(34, 207), &"start": Vector2(34, 207)}
	exit_rect = Rect2(0, 189, 19, 38)
	destination = "res://winter_crossing.tscn"
	destination_entrance = &"east"
	waymarks = {
		Vector2(75, 181): "Į vakarus – Žiemos kryžkelė",
		Vector2(422, 187): "Senoji eglė · laikykis tako pakraščio",
		Vector2(553, 170): "Į užburtą eglių mišką – takas užverstas",
	}

func populate() -> void:
	build_boundaries()
	for y in range(24):
		for x in range(40):
			var cell := Vector2i(x, y)
			var mask := 0
			for corner in range(4):
				var sample := Vector2(cell + Vector2i(corner % 2, corner >> 1)) * 16
				if absf(sample.y - trail_height(sample.x)) < 22.0:
					mask |= 1 << corner
			ground.set_cell(cell, 0, Vector2i(mask, posmod(hash(cell), 4)))
	var woods := [
		Vector2(31,144),Vector2(63,148),Vector2(90,133),Vector2(49,104),Vector2(104,102),
		Vector2(133,118),Vector2(170,116),Vector2(209,112),Vector2(242,130),Vector2(273,119),
		Vector2(300,160),Vector2(330,146),Vector2(351,173),Vector2(382,142),Vector2(408,158),
		Vector2(439,134),Vector2(478,126),Vector2(513,93),Vector2(552,86),Vector2(605,82),
		Vector2(41,271),Vector2(64,294),Vector2(104,281),Vector2(136,244),Vector2(165,250),
		Vector2(191,271),Vector2(226,297),Vector2(260,326),Vector2(295,313),Vector2(326,330),
		Vector2(360,315),Vector2(391,289),Vector2(437,280),Vector2(456,254),Vector2(504,253),
		Vector2(538,221),Vector2(565,235),Vector2(593,201),Vector2(609,227)]
	for i in range(woods.size()):
		var tree := WindTree.new()
		tree.name = "Spruce%d" % i
		tree.position = woods[i]
		tree.phase = i * 0.77
		if tree.position == Vector2(408, 158):
			tree.scale = Vector2.ONE * 1.23
		tree.plant(PINES[1])
		add_ground_detail(tree, 8)
		world.add_child(tree)
	for point in [Vector2(69,233),Vector2(152,157),Vector2(250,238),Vector2(392,199),Vector2(481,209),Vector2(550,115)]:
		place_prop(LANTERN, point, 4)
	for point in [Vector2(117,238),Vector2(209,157),Vector2(279,185),Vector2(326,285),Vector2(404,261),Vector2(508,112),Vector2(590,172)]:
		place_prop(SHRUB, point, 0)
	for point in [Vector2(415,194),Vector2(422,187),Vector2(428,194),Vector2(433,198)]:
		place_prop(ROCK, point, 4)
	place_prop(SIGN, Vector2(75, 181), 4)
	place_prop(SIGN, Vector2(553, 170), 4)
	for point in [Vector2(584,121),Vector2(585,130),Vector2(586,140),Vector2(587,150),Vector2(588,160)]:
		place_prop(STUMP, point, 4)
	barrier(Vector2(586, 140), Vector2(12, 42))
	add_drift(Vector2(143, 191), Vector2i(32, 18))
	add_drift(Vector2(272, 217), Vector2i(34, 20))
	add_drift(Vector2(298, 230), Vector2i(27, 16))
	add_drift(Vector2(469, 189), Vector2i(39, 19))
	build_player()

func add_drift(point: Vector2, dimensions: Vector2i) -> void:
	var patch := DeepSnow.new()
	patch.position = point
	patch.radius = dimensions
	add_child(patch)
	snowdrifts.append(patch)

func trail_height(x: float) -> float:
	for index in range(1, TRAIL.size()):
		var start: Vector2 = TRAIL[index - 1]
		var finish: Vector2 = TRAIL[index]
		if x <= finish.x:
			return lerpf(start.y, finish.y, inverse_lerp(start.x, finish.x, x))
	return TRAIL[-1].y
