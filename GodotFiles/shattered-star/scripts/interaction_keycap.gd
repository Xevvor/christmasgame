extends Node2D

const Typography := preload("res://scripts/ui_type.gd")
var legend := Label.new()
var extent := 14.0

func _ready() -> void:
	legend.text = binding()
	Typography.apply(legend, 8)
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legend.add_theme_color_override("font_color", Color("#4b302e"))
	extent = maxf(14.0, ceilf(legend.get_minimum_size().x) + 6.0)
	var font := Typography.raster()
	# Center the cap-height ink on the light face, above the darker lower bevel.
	var optical_top := roundf((2.25 - font.get_ascent(8)) * 2.0) * 0.5
	legend.position = Vector2(-extent * 0.5, optical_top)
	legend.size.x = extent
	add_child(legend)

static func binding() -> String:
	for event in InputMap.action_get_events("interact"):
		if event is InputEventKey:
			var key: Key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
			return "Tarpas" if key == KEY_SPACE else OS.get_keycode_string(key)
	return "…"

func _draw() -> void:
	var left := -extent * 0.5
	draw_rect(Rect2(left, -5, extent, 11), Color("#503633"))
	draw_rect(Rect2(left + 2, -7, extent - 4, 14), Color("#503633"))
	draw_rect(Rect2(left + 1, -5, extent - 2, 9), Color("#f5dfb1"))
	draw_rect(Rect2(left + 2, -6, extent - 4, 1), Color("#fff0cf"))
	draw_rect(Rect2(left + 2, 4, extent - 4, 2), Color("#ba895d"))
