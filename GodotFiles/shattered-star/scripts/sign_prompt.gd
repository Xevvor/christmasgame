extends Node2D

const Keycap := preload("res://scripts/interaction_keycap.gd")
const Typography := preload("res://scripts/ui_type.gd")
const BORDER := Color("#67453c")
var amount := 0.0
var half_width := 5
var draw_e := true

func _ready() -> void:
	z_index = 7
	hide()
	var key := Keycap.binding()
	draw_e = key == "E"
	if not draw_e:
		var legend := Label.new()
		Typography.apply(legend, 7)
		legend.text = key
		legend.add_theme_color_override("font_color", BORDER)
		legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		half_width = maxi(5, ceili(legend.get_minimum_size().x * 0.5) + 2)
		legend.position = Vector2(-half_width, -5)
		legend.size.x = half_width * 2
		add_child(legend)

func track(signpost: Sprite2D, delta: float) -> void:
	if signpost != null:
		global_position = signpost.to_global(Vector2(0, -89)).round() - Vector2(0, 5)
	amount = move_toward(amount, 1.0 if signpost != null else 0.0, delta * 9.0)
	modulate.a = amount
	visible = amount > 0.0

func clear() -> void:
	amount = 0.0
	hide()

func _draw() -> void:
	draw_rect(Rect2(-half_width, -4, half_width * 2, 8), BORDER)
	draw_rect(Rect2(-half_width + 1, -3, half_width * 2 - 2, 6), Color("#f1d8a8"))
	draw_rect(Rect2(-half_width + 1, -3, half_width * 2 - 2, 1), Color("#ffedc8"))
	draw_rect(Rect2(-half_width + 1, 2, half_width * 2 - 2, 1), Color("#c39566"))
	draw_rect(Rect2(-2, 4, 4, 1), BORDER)
	draw_rect(Rect2(-1, 5, 2, 1), BORDER)
	if draw_e:
		draw_rect(Rect2(-1, -2, 1, 5), BORDER)
		draw_rect(Rect2(0, -2, 2, 1), BORDER)
		draw_rect(Rect2(0, 0, 1, 1), BORDER)
		draw_rect(Rect2(0, 2, 2, 1), BORDER)
