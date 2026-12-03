extends Node2D

const ART := preload("res://art/cartoon/star-shard.png")
const CHIME := preload("res://art/audio/star-shard.wav")
const HALO := preload("res://art/cartoon/shard-halo.png")
const PALE_GOLD := Color("#ffe9a7")
const AMBER := Color("#ffc36e")
const MAX_MOTES := 10

class Mote:
	var origin: Vector2
	var velocity: Vector2
	var age := 0.0
	var lifetime: float
	var tint: Color
	var sparkle: bool

var random := RandomNumberGenerator.new()
var motes: Array[Mote] = []
var next_mote := 0.0

var target: CharacterBody2D
var claim: Callable
var age := 0.0
var bursting := false

func burst() -> void:
	bursting = true
	for index in range(MAX_MOTES):
		spawn_mote(0.0, true)
	z_index = 8
	var sound := AudioStreamPlayer.new()
	sound.stream = CHIME
	sound.volume_db = -10.0
	add_child(sound)
	sound.play()

func _process(delta: float) -> void:
	age += delta
	for index in range(motes.size() - 1, -1, -1):
		motes[index].age += delta
		if motes[index].age >= motes[index].lifetime:
			motes.remove_at(index)
	if not bursting:
		next_mote -= delta
		if next_mote <= 0.0:
			spawn_mote(roundf(sin(age * 3.2) * 2.0), false)
			next_mote = random.randf_range(0.16, 0.49)
	if bursting:
		if age > 0.6:
			queue_free()
	elif is_instance_valid(target) and not target.input_locked and target.global_position.distance_squared_to(global_position) < 121.0:
		if claim.call():
			queue_free()
	queue_redraw()

func spawn_mote(lift: float, quick: bool) -> void:
	if motes.size() >= MAX_MOTES:
		return
	var mote := Mote.new()
	var spread := 3.0 if quick else 10.0
	mote.origin = Vector2(random.randf_range(-spread, spread), lift - random.randf_range(9.0, 19.0))
	mote.velocity = Vector2(random.randf_range(-33.0, 33.0) if quick else random.randf_range(-6.0, 6.0),
		random.randf_range(-38.0, -13.0) if quick else random.randf_range(-14.0, -4.0))
	mote.lifetime = random.randf_range(0.25, 0.57) if quick else random.randf_range(0.5, 1.25)
	mote.sparkle = random.randf() < 0.22
	mote.tint = PALE_GOLD if mote.sparkle else AMBER
	motes.append(mote)

func _draw() -> void:
	if bursting:
		var progress := clampf(age / 0.6, 0.0, 1.0)
		draw_texture(ART, Vector2(-8, -24 - roundf(progress * 21)), Color(1, 1, 1, 1.0 - progress))
	else:
		var lift := roundf(sin(age * 3.2) * 2.0)
		draw_texture(HALO, Vector2(-20, -28 + lift))
		draw_texture(ART, Vector2(-8, -23 + lift))
	for mote in motes:
		var point := (mote.origin + mote.velocity * mote.age).round()
		var tint := mote.tint
		tint.a = sin(PI * mote.age / mote.lifetime) * (0.9 if mote.sparkle else 0.62)
		draw_rect(Rect2(point, Vector2.ONE), tint)
		if mote.sparkle:
			tint.a *= 0.53
			draw_rect(Rect2(point - Vector2(1, 0), Vector2(3, 1)), tint)
			draw_rect(Rect2(point - Vector2(0, 1), Vector2(1, 3)), tint)
