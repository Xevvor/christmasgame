extends Node2D

const Typography := preload("res://scripts/ui_type.gd")
const WIDTH := 158

var caption := Label.new()

func _ready() -> void:
	Typography.apply(caption, 10)
	caption.name = "Caption"
	caption.position = Vector2(10, 1)
	caption.size.x = WIDTH - 20
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_color_override("font_color", Color("#ffedca"))
	add_child(caption)

func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 6), Vector2(5, 6), Vector2(5, 3), Vector2(9, 3), Vector2(9, 1),
		Vector2(149, 1), Vector2(149, 3), Vector2(153, 3), Vector2(153, 6),
		Vector2(158, 6), Vector2(158, 11), Vector2(153, 11), Vector2(153, 14),
		Vector2(147, 14), Vector2(147, 16), Vector2(11, 16), Vector2(11, 14),
		Vector2(5, 14), Vector2(5, 11), Vector2(0, 11),
	]), Color("#352637"))
	draw_rect(Rect2(10, 2, 138, 13), Color("#643c2f"))
	draw_rect(Rect2(6, 6, 146, 6), Color("#643c2f"))
	draw_rect(Rect2(13, 2, 132, 1), Color("#a6734c"))
	draw_rect(Rect2(13, 14, 132, 1), Color("#9b6644"))
	for x in [5, 146]:
		draw_rect(Rect2(x, 2, 7, 3), Color("#9daed0"))
		draw_rect(Rect2(x + 2, 1, 5, 2), Color("#edf2fc"))
	for x in [7, 150]:
		draw_rect(Rect2(x, 8, 1, 1), Color("#ddb182"))

