extends Node2D

var target: Node2D
var amount := 0.0
var phase := 0.0

func track(candidate: Node2D, delta: float) -> void:
	if candidate != null:
		target = candidate
	if not is_instance_valid(target):
		amount = 0.0
		hide()
		return
	amount = move_toward(amount, 1.0 if candidate != null else 0.0, delta * 8.0)
	visible = amount > 0.0
	modulate.a = amount
	phase = fmod(phase + delta, 1.65)
	global_position = target.global_position.round() + Vector2(0, -39.0 + roundf(sin(phase * TAU / 1.65) + 2.0 * (1.0 - amount)))

func _ready() -> void:
	z_index = 7
	hide()

func _draw() -> void:
	var ink := Color("#4b3037")
	draw_rect(Rect2(-7, -5, 15, 8), Color("#30203870"))
	draw_rect(Rect2(-8, -6, 16, 8), ink)
	draw_rect(Rect2(-6, -7, 12, 10), ink)
	draw_rect(Rect2(-7, -6, 14, 7), Color("#f9e9c7"))
	draw_rect(Rect2(-2, 1, 4, 3), ink)
	draw_rect(Rect2(-1, 1, 2, 2), Color("#e6cca1"))
	for x in [-4, -1, 2]:
		draw_rect(Rect2(x, -3, 2, 2), ink)
