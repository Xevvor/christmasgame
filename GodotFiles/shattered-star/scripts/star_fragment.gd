extends Node2D

const ART := preload("res://art/cartoon/star-shard.png")
const CHIME := preload("res://art/audio/star-shard.wav")
const RAYS: Array[Vector2] = [Vector2(-1, -0.5), Vector2(-0.55, -1), Vector2(0, -1.25),
	Vector2(0.65, -0.9), Vector2(1, -0.35), Vector2(0.75, 0.32)]

var target: CharacterBody2D
var claim: Callable
var age := 0.0
var bursting := false

func burst() -> void:
	bursting = true
	z_index = 8
	var sound := AudioStreamPlayer.new()
	sound.stream = CHIME
	sound.volume_db = -10.0
	add_child(sound)
	sound.play()

func _process(delta: float) -> void:
	age += delta
	if bursting:
		if age > 0.6:
			queue_free()
	elif is_instance_valid(target) and not target.input_locked and target.global_position.distance_squared_to(global_position) < 121.0:
		if claim.call():
			queue_free()
	queue_redraw()

func _draw() -> void:
	if bursting:
		var progress := clampf(age / 0.6, 0.0, 1.0)
		var gold := Color(1.0, 0.84, 0.43, 1.0 - progress)
		for ray in RAYS:
			var point := (ray * (4.0 + 24.0 * progress)).round() + Vector2(0, -13)
			glint(point, gold)
		draw_texture(ART, Vector2(-8, -24 - roundf(progress * 21)), Color(1, 1, 1, 1.0 - progress))
	else:
		var lift := roundf(sin(age * 3.2) * 2.0)
		draw_circle(Vector2(0, -12 + lift), 11, Color("#ffd07928"))
		draw_circle(Vector2(0, -12 + lift), 7, Color("#fff3ad2d"))
		draw_texture(ART, Vector2(-8, -23 + lift))
		var shine := Color(1, 0.94, 0.68, 0.5 + sin(age * 6.0) * 0.4)
		glint(Vector2(9, -17 + lift), shine)

func glint(point: Vector2, color: Color) -> void:
	draw_rect(Rect2(point - Vector2(1, 0), Vector2(3, 1)), color)
	draw_rect(Rect2(point - Vector2(0, 1), Vector2(1, 3)), color)
