extends "res://scripts/winter_crossing.gd"

const PASSAGE := preload("res://art/cartoon/icicle-cave/passage.png")
const WALLS := preload("res://icicle_cave_walls.tscn")
const AMBIENCE := preload("res://art/audio/cave-air.wav")
const Atmosphere := preload("res://scripts/cave_atmosphere.gd")
const Icicle := preload("res://scripts/falling_icicle.gd")

var icicles: Array[Icicle] = []

func _init() -> void:
	area_title = "Varveklių ola"
	entrances = {&"east": Vector2(604, 258), &"forest": Vector2(530, 109)}
	exit_rect = Rect2(620, 233, 20, 54)
	destination = "res://town.tscn"
	destination_entrance = &"west"
	secondary_exits.append({"rect": Rect2(552, 105, 18, 24),
		"scene": "res://enchanted_forest.tscn", "entrance": &"cave"})

func has_snowfall() -> bool:
	return false

func populate() -> void:
	build_boundaries()
	add_child(WALLS.instantiate())
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = PASSAGE
	floor_sprite.centered = false
	floor_sprite.z_index = -2
	add_child(floor_sprite)
	var atmosphere := Atmosphere.new()
	atmosphere.z_index = -2
	add_child(atmosphere)
	var air := AudioStreamPlayer.new()
	air.name = "CaveAir"
	var loop := AMBIENCE.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
	air.stream = loop
	air.volume_db = -11
	add_child(air)
	air.play()

	# Roomy teaching lane, then two bends and the return shelf.
	add_icicle(Vector2(536, 253), 27.0, 75.0)
	add_icicle(Vector2(411, 277), 25.0, 73.0)
	add_icicle(Vector2(296, 260), 34.0, 72.0)
	add_icicle(Vector2(133, 216), 36.0, 70.0)
	add_icicle(Vector2(231, 125), 23.0, 72.0)
	add_icicle(Vector2(373, 106), 31.0, 73.0)
	build_player()
	player.update_facing(Vector2.LEFT)
	player.animate(Vector2.ZERO)
	for icicle in icicles:
		icicle.target = player

func add_icicle(point: Vector2, height: float, warning_radius: float) -> void:
	var icicle := Icicle.new()
	icicle.name = "Icicle%d" % (icicles.size() + 1)
	icicle.position = point
	icicle.hang_height = height
	icicle.trigger_radius = warning_radius
	icicles.append(icicle)
	world.add_child(icicle)


func can_use_sleigh() -> bool:
	if not super():
		return false
	for icicle in icicles:
		if icicle.phase == Icicle.Phase.SHAKING or icicle.phase == Icicle.Phase.FALLING:
			return false
	return true
