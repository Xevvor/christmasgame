extends Node2D

var extent := 6
var lantern := false

func _ready() -> void:
	z_index = -1

func _draw() -> void:
	if lantern:
		# Two small flat-color bands, drawn with the Compatibility renderer.
		draw_rect(Rect2(-13, -2, 26, 6), Color("#ffd36528"))
		draw_rect(Rect2(-10, -5, 20, 12), Color("#ffd36521"))
		draw_rect(Rect2(-6, -2, 12, 6), Color("#ffe4a436"))
	draw_rect(Rect2(-extent + 1, -2, extent * 2 - 2, 5), Color("#30305233"))
	draw_rect(Rect2(-extent, -1, extent * 2, 3), Color("#30305230"))

