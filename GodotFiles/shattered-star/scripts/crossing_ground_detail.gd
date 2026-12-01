extends Node2D

var extent := 6
var lantern := false

func _ready() -> void:
	z_index = -1

func _draw() -> void:
	if lantern:
		# Two stepped bands center the light under the hanging bulb.
		draw_pool(Vector2(7, 2), 16, 7, Color("#ffd36532"))
		draw_pool(Vector2(7, 2), 10, 4, Color("#ffe4a449"))
	draw_rect(Rect2(-extent + 1, -2, extent * 2 - 2, 5), Color("#30305233"))
	draw_rect(Rect2(-extent, -1, extent * 2, 3), Color("#30305230"))


func draw_pool(center: Vector2, width: int, height: int, color: Color) -> void:
	var shoulder := width - 4
	var edge := height - 2
	var points := PackedVector2Array([
		Vector2(-shoulder, -height), Vector2(shoulder, -height), Vector2(shoulder, -edge),
		Vector2(width, -edge), Vector2(width, edge), Vector2(shoulder, edge),
		Vector2(shoulder, height), Vector2(-shoulder, height), Vector2(-shoulder, edge),
		Vector2(-width, edge), Vector2(-width, -edge), Vector2(-shoulder, -edge),
	])
	draw_set_transform(center)
	draw_colored_polygon(points, color)
	draw_set_transform(Vector2.ZERO)
