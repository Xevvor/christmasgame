extends Node2D
## A small brass cue inset into the plaque's lower rail.

const Typography := preload("res://scripts/ui_type.gd")
const InteractionKey := preload("res://scripts/interaction_keycap.gd")
const GLYPH_SIZE := 8

var legend := Label.new()
var span := 19.0

func _ready() -> void:
	legend.text = InteractionKey.binding()
	# Measure the existing keycap with its original font metrics.
	Typography.apply(legend, GLYPH_SIZE)
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legend.add_theme_color_override("font_color", Color("#ffe4aa"))
	var font := Typography.raster()
	var label_width := ceilf(legend.get_minimum_size().x)
	span = maxf(span, label_width + 13.0)
	legend.position = Vector2(4, roundf(3.0 - font.get_ascent(GLYPH_SIZE)))

	# The plaque is drawn on the canvas-items overlay, so this label can
	# rasterize at display scale and sample the glyph with linear filtering.
	legend.add_theme_font_override("font", Typography.FONT)
	legend.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(legend)

func _draw() -> void:
	draw_rect(Rect2(1, -3, span - 2, 8), Color("#5a342e"))
	draw_rect(Rect2(0, -2, span, 6), Color("#5a342e"))
	draw_rect(Rect2(2, -4, span - 4, 1), Color("#bf8a60"))
	draw_rect(Rect2(2, 4, span - 4, 1), Color("#9c674b"))
	var tip := span - 5
	var brass := Color("#e8b975")
	draw_rect(Rect2(tip - 2, -1, 5, 1), brass)
	draw_rect(Rect2(tip - 1, 0, 3, 1), brass)
	draw_rect(Rect2(tip, 1, 1, 1), brass)
