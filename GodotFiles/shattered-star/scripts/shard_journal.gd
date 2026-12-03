extends Node2D

const Progress := preload("res://scripts/shard_progress.gd")
const Typography := preload("res://scripts/ui_type.gd")
const SHARD := preload("res://art/cartoon/star-shard.png")
const FOLIO := preload("res://art/cartoon/celestial-folio.png")
const SHARDS := preload("res://art/cartoon/celestial-shards.png")
const RIBBON := preload("res://art/cartoon/celestial-ribbon.png")
const CELL := Vector2(88, 96)

var progress: Progress
var total_text: Label
var notice := Node2D.new()
var notice_tween: Tween
var notice_total: Label
var reveal: Tween

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 24
	hide()
	add_label("Kelrodė žvaigždė", 16, 37, Color("#f6e5c4"))
	total_text = add_label("", 12, 158, Color("#fff1cc"))
	add_label("Tab / Esc – užverti", 9, 178, Color("#e3c9cf"))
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

func open() -> void:
	if notice_tween != null:
		notice_tween.kill()
	notice.hide()
	if reveal != null:
		reveal.kill()
	modulate.a = 0.0
	show()
	reveal = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	reveal.tween_property(self, "modulate:a", 1.0, 0.15)

func on_collection(_id: int) -> void:
	update_total()
	if notice_tween != null:
		notice_tween.kill()
	notice_total.text = total_text.text + "   ·   Tab"
	notice.modulate.a = 0.0
	notice.position.y = 191
	notice.show()
	notice_tween = notice.create_tween().set_trans(Tween.TRANS_SINE)
	notice_tween.tween_interval(0.12)
	notice_tween.tween_property(notice, "modulate:a", 1.0, 0.2)
	notice_tween.parallel().tween_property(notice, "position:y", 179.0, 0.24)
	notice_tween.tween_interval(3.0)
	notice_tween.tween_property(notice, "modulate:a", 0.0, 0.36)
	notice_tween.parallel().tween_property(notice, "position:y", 185.0, 0.36)
	notice_tween.tween_callback(notice.hide)

func attach_notice(overlay: CanvasLayer) -> void:
	notice.z_index = 12
	notice.position = Vector2(13, 179)
	notice.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var background := Sprite2D.new()
	background.texture = RIBBON
	background.centered = false
	notice.add_child(background)
	var icon := Sprite2D.new()
	icon.texture = SHARD
	icon.position = Vector2(22, 17)
	notice.add_child(icon)
	notice_label("Rasta žvaigždės šukė!", Vector2(38, 5), 10, Color("#f6e5c4"))
	notice_total = notice_label("", Vector2(38, 17), 8, Color("#e8cbbd"))
	overlay.add_child(notice)
	notice.hide()

func notice_label(value: String, point: Vector2, pixels: int, tint: Color) -> Label:
	var label := Label.new()
	Typography.apply(label, pixels)
	label.position = point
	label.text = value
	label.add_theme_color_override("font_color", tint)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice.add_child(label)
	return label

func _draw() -> void:
	draw_rect(Rect2(0, 0, 384, 216), Color("#211827ad"))
	draw_texture(FOLIO, Vector2(66, 21))
	for id in Progress.TOTAL:
		var row := floori(id / 4.0) + (3 if progress.has_shard(id) else 0)
		var cel := Rect2(Vector2(id % 4, row) * CELL, CELL)
		draw_texture_rect_region(SHARDS, Rect2(Vector2(148, 60), CELL), cel)
