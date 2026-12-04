extends "res://scripts/winter_crossing.gd"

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
const CHIME := preload("res://art/audio/rune-touch.wav")
const ORDER: Array[int] = [Engraving.Rune.MOON, Engraving.Rune.FIR, Engraving.Rune.STAR]
const RUNE_LOCATIONS := [Vector2(379, 213), Vector2(428, 205), Vector2(330, 204)]
const TOUCH_RANGE := 24.0

var stones: Array[Sprite2D] = []
var engravings: Array[Engraving] = []
var frieze: Engraving
var rune_hint := SignPrompt.new()
var chime := AudioStreamPlayer2D.new()
var step := 0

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
	var shrine := place_prop(SHRINE, Vector2(378, 189), 0.0)
	barrier(Vector2(378, 185), Vector2(76, 17))
	frieze = Engraving.new()
	frieze.runes.assign(ORDER)
	frieze.position = Vector2(0, -27)
	frieze.engraving_positions = [Vector2(-19, 0), Vector2(0, 0), Vector2(19, 0)]
	shrine.add_child(frieze)

	for rune in RUNE_LOCATIONS.size():
		var stone := place_prop(STONE_ART[rune], RUNE_LOCATIONS[rune], 7)
		var symbol := Engraving.new()
		symbol.runes = [rune]
		symbol.engraving_positions = [Vector2(0, -16)]
		stone.add_child(symbol)
		stones.append(stone)
		engravings.append(symbol)

	chime.stream = CHIME
	chime.volume_db = -10
	chime.max_distance = 145
	add_child(chime)
	add_child(rune_hint)
	if shards.has_shard(ShardProgress.FOREST_SHRINE):
		step = ORDER.size()
		refresh_progress()
	build_player()

func plant_trees(points: Array[Vector2], distant: bool) -> void:
	for i in points.size():
		var tree := place_prop(FIR_ART[(i * 5 + floori(i / 3.0)) % FIR_ART.size()], points[i], 0.0 if distant else 8.0)
		if distant:
			tree.z_index = -1
			tree.modulate = Color("#628798")

func nearest_rune() -> int:
	if step == ORDER.size() or player.input_locked:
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
	var rune := -1 if transitioning or journal_open else nearest_rune()
	rune_hint.track(stones[rune] if rune >= 0 else null, delta)

func _input(event: InputEvent) -> void:
	if not transitioning and not journal_open and event.is_action_pressed("interact") and not event.is_echo():
		var rune := nearest_rune()
		if rune >= 0:
			touch_rune(rune)
			get_viewport().set_input_as_handled()
			return
	super(event)

func touch_rune(rune: int) -> void:
	var correct: bool = rune == ORDER[step]
	step = step + 1 if correct else 0
	refresh_progress()
	frieze.flash(not correct)
	engravings[rune].flash(not correct)
	chime.position = RUNE_LOCATIONS[rune]
	chime.pitch_scale = (1.0 + (step - 1) * 0.22) if correct else 0.61
	chime.play()
	if step == ORDER.size():
		rune_hint.clear()
		award_shard(ShardProgress.FOREST_SHRINE)

func refresh_progress() -> void:
	frieze.show_progress(step)
	for i in engravings.size():
		engravings[i].show_progress(1 if ORDER.find(i) < step else 0)
