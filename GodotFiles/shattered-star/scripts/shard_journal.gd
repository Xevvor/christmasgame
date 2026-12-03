extends Node2D

const Progress := preload("res://scripts/shard_progress.gd")
const Typography := preload("res://scripts/ui_type.gd")
const SHARD := preload("res://art/cartoon/star-shard.png")
const CENTER := Vector2(192, 106)
const PANEL := Rect2(70, 27, 244, 171)
const GOLD := Color("#d6aa73")
const BORDER := Color("#8f647e")

var progress: Progress
var total_text: Label
var notice := Node2D.new()
var notice_tween: Tween

func _ready() -> void:
	z_index = 24
	hide()
	add_label("Kelrodė žvaigždė", 16, 36, Color("#ffe4aa"))
	total_text = add_label("", 12, 161, Color("#fff1cc"))
	add_label("Tab / Esc – užverti", 9, 179, Color("#d8c6df"))
	update_total()
	progress.collected.connect(on_collection)

func add_label(value: String, size: int, y: int, tint: Color) -> Label:
	var label := Label.new()
	Typography.apply(label, size)
	label.text = value
	label.position = Vector2(72, y)
	label.size.x = 240
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", tint)
	add_child(label)
	return label

func update_total() -> void:
	total_text.text = "Surinkta %d / %d" % [progress.count(), Progress.TOTAL]
	queue_redraw()

func on_collection(_id: int) -> void:
	update_total()
	if notice_tween != null:
		notice_tween.kill()
	notice.show()
	notice.modulate.a = 1.0
	notice_tween = notice.create_tween()
	notice_tween.tween_interval(2.4)
	notice_tween.tween_property(notice, "modulate:a", 0.0, 0.35)
	notice_tween.tween_callback(notice.hide)

func attach_notice(overlay: CanvasLayer) -> void:
	notice.z_index = 12
	notice.position = Vector2(15, 188)
	var background := ColorRect.new()
	background.size = Vector2(145, 22)
	background.color = Color("#30243fe8")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice.add_child(background)
	var icon := Sprite2D.new()
	icon.texture = SHARD
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.position = Vector2(12, 11)
	icon.scale = Vector2(0.65, 0.65)
	notice.add_child(icon)
	var label := Label.new()
	Typography.apply(label, 9)
	label.text = "Rasta šukė   ·   Tab"
	label.position = Vector2(24, 4)
	label.add_theme_color_override("font_color", Color("#ffe4aa"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice.add_child(label)
	overlay.add_child(notice)
	notice.hide()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 384, 216), Color("#171427b8"))
	draw_rect(PANEL.grow(2), Color("#161225"))
	draw_rect(PANEL, Color("#49324e"))
	draw_rect(PANEL.grow(-3), Color("#27213a"))
	draw_rect(PANEL.grow(-5), BORDER, false, 1)
	for corner in [Vector2(76, 33), Vector2(307, 33), Vector2(76, 191), Vector2(307, 191)]:
		draw_rect(Rect2(corner - Vector2(1, 1), Vector2(3, 3)), GOLD)
	draw_line(Vector2(111, 63), Vector2(273, 63), Color("#513e60"))
	for point in [Vector2(121, 106), Vector2(263, 106), Vector2(137, 130), Vector2(247, 130)]:
		draw_rect(Rect2(point - Vector2(2, 0), Vector2(5, 1)), BORDER)
		draw_rect(Rect2(point - Vector2(0, 2), Vector2(1, 5)), GOLD)
	for id in Progress.TOTAL:
		var first := star_point(id)
		var second := star_point((id + 1) % Progress.TOTAL)
		var tip := (first + second) * 0.05
		var start := CENTER + first.lerp(second, 0.06) * 0.96
		var finish := CENTER + second.lerp(first, 0.06) * 0.96
		var hub := CENTER + tip
		var piece := PackedVector2Array([hub, start, finish])
		var held := progress.has_shard(id)
		var fill := Color("#f0bd64") if held else Color("#433652")
		var edge := Color("#ffe99a") if held else Color("#806683")
		draw_colored_polygon(piece, fill)
		draw_polyline(PackedVector2Array([hub, start, finish, hub]), edge)
		if held:
			draw_colored_polygon(PackedVector2Array([hub, start, start.lerp(finish, 0.55)]),
				Color("#fff1ae"))

func star_point(index: int) -> Vector2:
	var angle := -PI * 0.5 + TAU * index / Progress.TOTAL
	var distance := 45.0 if index % 2 == 0 else 20.0
	return (Vector2.from_angle(angle) * distance).round()
