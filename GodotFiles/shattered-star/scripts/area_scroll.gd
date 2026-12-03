extends Node2D

const Typography := preload("res://scripts/ui_type.gd")
const ROLL := preload("res://art/audio/parchment-roll.wav")
const UNROLL := preload("res://art/audio/parchment-unroll.wav")
const INK := Color("#694436")
const FACE := Color("#f1dab0")
const LIGHT := Color("#fff1cc")
const FOLD := Color("#c29059")

var rustle := AudioStreamPlayer.new()
var surface := Control.new()
var caption := Label.new()
var paper_width := 88
var span := 0
var openness := 1.0:
	set(value):
		openness = value
		update_paper()

func _ready() -> void:
	rustle.volume_db = -15.0
	add_child(rustle)
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.clip_contents = true
	add_child(surface)
	Typography.apply(caption, 11)
	var lettering := FontVariation.new()
	lettering.base_font = Typography.raster()
	lettering.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 550}
	caption.add_theme_font_override("font", lettering)
	caption.add_theme_color_override("font_color", Color("#4b302b"))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.name = "Caption"
	surface.add_child(caption)

func set_area_title(value: String) -> void:
	caption.text = value
	var face := caption.get_theme_font("font")
	var pixels := 11
	while pixels > 9 and face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x > 148:
		pixels -= 1
	caption.add_theme_font_size_override("font_size", pixels)
	var measured := face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
	paper_width = clampi(ceili((measured + 16) / 2.0) * 2, 88, 164)
	update_paper()

func play_rustle(opening: bool) -> void:
	rustle.stream = UNROLL if opening else ROLL
	rustle.play()

func update_paper() -> void:
	span = roundi(paper_width * 0.5 * openness)
	var revealed := maxi(span - 4, 0)
	surface.position = Vector2(-revealed, 0)
	surface.size = Vector2(maxi(1, revealed * 2), 20)
	surface.visible = revealed > 0
	caption.position = Vector2(revealed - paper_width * 0.5, 1)
	caption.size.x = paper_width
	queue_redraw()

func _draw() -> void:
	if span > 0:
		draw_rect(Rect2(-span, 3, 2 * span, 14), INK)
		draw_rect(Rect2(-span, 4, 2 * span, 12), FACE)
		draw_rect(Rect2(-span, 4, 2 * span, 1), LIGHT)
		draw_rect(Rect2(-span, 15, 2 * span, 1), FOLD)
		# Nicks in the edge stay at fixed points on the exposed paper.
		for x in [-24, -9, 17, 33]:
			if absi(x) < span - 5:
				draw_rect(Rect2(x, 3 if x % 2 else 16, 2, 1), FACE)
	var roll_center := maxi(span, 3)
	draw_roll(-roll_center, 1)
	draw_roll(roll_center, -1)

func draw_roll(center: int, facing: int) -> void:
	draw_rect(Rect2(center - 4, 2, 8, 16), INK)
	draw_rect(Rect2(center - 3, 0, 6, 20), INK)
	draw_rect(Rect2(center - 3, 2, 6, 16), FOLD)
	draw_rect(Rect2(center - 2, 3, 4, 13), FACE)
	draw_rect(Rect2(center - 2, 1, 4, 2), Color("#815439"))
	draw_rect(Rect2(center - 2, 17, 4, 2), Color("#e0bc89"))
	# Change the visible crease in discrete texels as the curl rotates.
	var crease := posmod(floori(span / 3.0), 3) - 1
	draw_rect(Rect2(center + crease * facing, 5, 1, 9), LIGHT)
	draw_rect(Rect2(center + facing, 2, 1, 2), Color("#4b302b"))
