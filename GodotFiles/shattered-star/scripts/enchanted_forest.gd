extends "res://scripts/winter_crossing.gd"

const Glimmers := preload("res://scripts/forest_glimmers.gd")
const FLOOR := preload("res://art/cartoon/enchanted-forest/clearing.png")
const EDGE := preload("res://enchanted_forest_edge.tscn")
const MOUTH := preload("res://art/cartoon/enchanted-forest/cave-mouth.png")
const FIR_ART := [
	preload("res://art/cartoon/enchanted-forest/fir-0.png"),
	preload("res://art/cartoon/enchanted-forest/fir-1.png"),
	preload("res://art/cartoon/enchanted-forest/fir-2.png"),
]
const STONE_ART := [
	preload("res://art/cartoon/enchanted-forest/rune-stone-0.png"),
	preload("res://art/cartoon/enchanted-forest/rune-stone-1.png"),
	preload("res://art/cartoon/enchanted-forest/rune-stone-2.png"),
]
const SHRINE := preload("res://art/cartoon/enchanted-forest/shrine.png")
const Engraving := preload("res://scripts/rune_engraving.gd")
const SCRAPE := preload("res://art/audio/rune-grind.wav")
const CHIME := preload("res://art/audio/rune-touch.wav")
const RUMBLE := preload("res://art/audio/shrine-rumble.wav")
const ORDER: Array[int] = [Engraving.Rune.MOON, Engraving.Rune.STAR, Engraving.Rune.FIR]
const INITIAL_RUNES: Array[int] = [Engraving.Rune.FIR, Engraving.Rune.MOON, Engraving.Rune.STAR]
const RUNE_LOCATIONS := [Vector2(330, 204), Vector2(379, 213), Vector2(428, 205)]
const SHRINE_FOOT := Vector2(378, 189)
const TOUCH_RANGE := 24.0

var stones: Array[Sprite2D] = []
var engravings: Array[Engraving] = []
var frieze: Engraving
var pedestal: Sprite2D
var pedestal_wall: StaticBody2D
var rune_hint := SignPrompt.new()
var chime := AudioStreamPlayer2D.new()
var scrape := AudioStreamPlayer2D.new()
var rumble := AudioStreamPlayer2D.new()
var opening := false
var reveal_elapsed := 0.0

func _init() -> void:
	area_title = "Užburtas eglių miškas"
	entrances = {&"cave": Vector2(39, 248), &"start": Vector2(39, 248)}
	exit_rect = Rect2(0, 225, 21, 48)
	destination = "res://icicle_cave.tscn"
	destination_entrance = &"forest"

func uses_woodland_air() -> bool:
	return true

func populate() -> void:
	add_child(EDGE.instantiate())
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = FLOOR
	floor_sprite.centered = false
	floor_sprite.z_index = -2
	add_child(floor_sprite)
	var glimmers := Glimmers.new()
	glimmers.z_index = 1
	add_child(glimmers)

	plant_trees([
		Vector2(31,130), Vector2(70,150), Vector2(111,115), Vector2(135,148),
		Vector2(171,93), Vector2(202,109), Vector2(243,76), Vector2(280,95),
		Vector2(304,69), Vector2(342,92), Vector2(388,78), Vector2(418,92),
		Vector2(455,75), Vector2(491,96), Vector2(521,82), Vector2(550,127),
		Vector2(584,101), Vector2(612,151), Vector2(620,218), Vector2(600,265),
		Vector2(544,268), Vector2(529,321), Vector2(496,338), Vector2(459,341),
		Vector2(395,339), Vector2(335,319), Vector2(273,348), Vector2(226,352),
		Vector2(180,370), Vector2(121,360), Vector2(73,336), Vector2(32,313),
	], true)
	plant_trees([
		Vector2(31,205), Vector2(57,186), Vector2(95,180), Vector2(128,165),
		Vector2(169,162), Vector2(192,134), Vector2(227,125), Vector2(266,129),
		Vector2(301,141), Vector2(331,110), Vector2(391,111), Vector2(433,122),
		Vector2(473,118), Vector2(505,141), Vector2(536,170), Vector2(530,210),
		Vector2(508,247), Vector2(491,288), Vector2(459,310), Vector2(418,327),
		Vector2(373,326), Vector2(318,310), Vector2(281,305), Vector2(245,317),
		Vector2(216,326), Vector2(177,339), Vector2(133,331), Vector2(89,315),
		Vector2(64,320), Vector2(23,312),
	], false)
	place_prop(MOUTH, Vector2(8, 249), 0.0)
	var floor_socket := Node2D.new()
	floor_socket.position = SHRINE_FOOT
	floor_socket.z_index = -1
	floor_socket.draw.connect(func():
		floor_socket.draw_colored_polygon(PackedVector2Array([
			Vector2(-44, 1), Vector2(-30, -12), Vector2(29, -12),
			Vector2(44, 1), Vector2(30, 8), Vector2(-30, 8)]), Color("#293f57"))
		floor_socket.draw_polyline(PackedVector2Array([
			Vector2(-38, 2), Vector2(-29, 6), Vector2(27, 6), Vector2(38, 2)]), Color("#84aab5"), 2.0))
	add_child(floor_socket)
	pedestal = place_prop(SHRINE, SHRINE_FOOT, 0.0)
	pedestal_wall = barrier(SHRINE_FOOT + Vector2(0, -4), Vector2(76, 17))
	frieze = Engraving.new()
	frieze.runes.assign(ORDER)
	frieze.position = Vector2(0, -27)
	frieze.engraving_positions = [Vector2(-19, 0), Vector2(0, 0), Vector2(19, 0)]
	pedestal.add_child(frieze)

	for index in RUNE_LOCATIONS.size():
		var stone := place_prop(STONE_ART[index], RUNE_LOCATIONS[index], 0)
		barrier(RUNE_LOCATIONS[index], Vector2(13, 11))
		add_ground_detail(stone, 5)
		var symbol := Engraving.new()
		symbol.runes = [INITIAL_RUNES[index]]
		symbol.engraving_positions = [Vector2(0, -16)]
		stone.add_child(symbol)
		stones.append(stone)
		engravings.append(symbol)

	configure_sound(chime, CHIME, -9.0)
	configure_sound(scrape, SCRAPE, -10.0)
	configure_sound(rumble, RUMBLE, -7.0)
	add_child(rune_hint)
	build_player()
	if shards.forest_shrine_open or shards.has_shard(ShardProgress.FOREST_SHRINE):
		for index in engravings.size():
			engravings[index].runes[0] = ORDER[index]
		refresh_progress()
		reveal_shard()

func configure_sound(voice: AudioStreamPlayer2D, stream: AudioStream, volume: float) -> void:
	voice.stream = stream
	voice.volume_db = volume
	voice.max_distance = 185
	add_child(voice)

func plant_trees(points: Array[Vector2], distant: bool) -> void:
	for i in points.size():
		var tree := WindTree.new()
		tree.position = points[i]
		tree.phase = i * 0.73 + (0.9 if distant else 0.0)
		tree.wind_rate = 0.69 + float((i * 13 + 5) % 17) / 37.0
		tree.plant(FIR_ART[(i * 5 + floori(i / 3.0)) % FIR_ART.size()], 6, not distant)
		world.add_child(tree)
		if distant:
			tree.z_index = -1
			tree.modulate = Color("#625f88")

func nearest_rune() -> int:
	if opening or shards.forest_shrine_open or shards.has_shard(ShardProgress.FOREST_SHRINE) or player.input_locked:
		return -1
	var closest := -1
	var range_squared := TOUCH_RANGE * TOUCH_RANGE
	for i in stones.size():
		var candidate := player.position.distance_squared_to(RUNE_LOCATIONS[i])
		if candidate < range_squared:
			closest = i
			range_squared = candidate
	return closest

func _process(delta: float) -> void:
	super(delta)
	if opening:
		advance_reveal(delta)
	var rune := -1 if transitioning or journal_open else nearest_rune()
	rune_hint.track(stones[rune] if rune >= 0 else null, delta)

func _input(event: InputEvent) -> void:
	if not transitioning and not journal_open and event.is_action_pressed("interact") and not event.is_echo():
		var rune := nearest_rune()
		if rune >= 0:
			rotate_rune(rune)
			get_viewport().set_input_as_handled()
			return
	super(event)

func rotate_rune(index: int) -> void:
	var engraving := engravings[index]
	if engraving.turn_time > 0.0:
		return
	engraving.runes[0] = (engraving.runes[0] + 1) % ORDER.size()
	engraving.turn()
	var stone := stones[index]
	var turn := stone.create_tween().set_trans(Tween.TRANS_SINE)
	turn.tween_property(stone, "scale:x", 0.73, 0.12)
	turn.tween_property(stone, "scale:x", 1.0, 0.21)
	scrape.position = RUNE_LOCATIONS[index]
	scrape.play()
	if engraving.runes[0] == ORDER[index]:
		chime.position = RUNE_LOCATIONS[index]
		chime.pitch_scale = 1.0 + index * 0.10
		chime.play()
	if refresh_progress():
		opening = true
		shards.forest_shrine_open = true
		rune_hint.clear()
		rumble.position = SHRINE_FOOT
		rumble.play()
		shrine_particles(Color("#a9bec4"), 16, 1.4)

func refresh_progress() -> bool:
	var all_match := true
	for index in engravings.size():
		var matches := engravings[index].runes[0] == ORDER[index]
		engravings[index].show_progress(1 if matches else 0)
		frieze.set_slot(index, matches)
		all_match = all_match and matches
	return all_match

func advance_reveal(delta: float) -> void:
	reveal_elapsed += delta
	var sink := clampf((reveal_elapsed - 0.46) / 0.93, 0.0, 1.0)
	var tremor := roundf(sin(reveal_elapsed * 61.0) * (1.7 - sink))
	var depth := floorf(sink * SHRINE.get_height())
	pedestal.position = SHRINE_FOOT + Vector2(tremor, depth)
	# Crop at ground level as the masonry moves down through the socket.
	pedestal.region_enabled = true
	pedestal.region_rect = Rect2(0, 0, SHRINE.get_width(), maxf(1, SHRINE.get_height() - depth))
	frieze.visible = depth <= 21.0
	frieze.caption_visible = depth <= 13.0
	var camera := player.get_node("FollowCamera") as Camera2D
	camera.offset = Vector2(tremor, roundf(sin(reveal_elapsed * 43.0))) * (1.0 - sink)
	if reveal_elapsed >= 1.39:
		camera.offset = Vector2.ZERO
		opening = false
		reveal_shard()
		shrine_particles(Color("#ffe2a0"), 14, 0.83)

func reveal_shard() -> void:
	pedestal.hide()
	pedestal_wall.queue_free()
	place_shard(ShardProgress.FOREST_SHRINE, SHRINE_FOOT)

func shrine_particles(tint: Color, amount: int, lifetime: float) -> void:
	var particles := CPUParticles2D.new()
	particles.position = SHRINE_FOOT - Vector2(0, 4)
	particles.z_index = 2
	particles.emitting = false
	particles.one_shot = true
	particles.amount = amount
	particles.lifetime = lifetime
	particles.explosiveness = 0.68
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(25, 4)
	particles.direction = Vector2.UP
	particles.spread = 85.0
	particles.gravity = Vector2(0, 9)
	particles.initial_velocity_min = 9.0
	particles.initial_velocity_max = 24.0
	particles.color = tint
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	particles.color_ramp = fade
	particles.finished.connect(particles.queue_free)
	world.add_child(particles)
	particles.emitting = true

func prepare_departure() -> void:
	if opening:
		var camera := player.get_node("FollowCamera") as Camera2D
		camera.offset = Vector2.ZERO
	super()
