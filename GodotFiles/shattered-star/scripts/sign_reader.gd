extends Node2D

signal closed

const Typography := preload("res://scripts/ui_type.gd")
const Keycap := preload("res://scripts/interaction_keycap.gd")
const LIFT := preload("res://art/audio/wooden-sign-lift.wav")
const LOWER := preload("res://art/audio/wooden-sign-lower.wav")
const REST := Vector2(86, 62)
const BELOW := Vector2(86, 226)

var shade := ColorRect.new()
var board := Sprite2D.new()
var title := Label.new()
var detail := Label.new()
var hint := Label.new()
var voice := AudioStreamPlayer.new()
var animation: Tween
var closing := false

func _ready() -> void:
	z_index = 20
	shade.size = Vector2(384, 216)
	shade.color = Color("#181626")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	board.centered = false
	board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(board)
	setup_label(title, 14, 25.0, Color("#281714"))
	setup_label(detail, 10, 39.0, Color("#351f19"))
	setup_label(hint, 9, 101.0, Color("#fff0cc"))
	var carving := FontVariation.new()
	carving.base_font = Typography.raster()
	carving.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 650}
	title.add_theme_font_override("font", carving)
	var small_carving := carving.duplicate() as FontVariation
	small_carving.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 500}
	detail.add_theme_font_override("font", small_carving)
	title.add_theme_color_override("font_shadow_color", Color("#d8a97446"))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 1)
	hint.text = "%s / Esc – užverti" % Keycap.binding()
	hint.add_theme_color_override("font_outline_color", Color("#56352e"))
	hint.add_theme_constant_override("outline_size", 2)
	voice.volume_db = -12.0
	add_child(voice)
	reset()

func setup_label(label: Label, pixels: int, y: float, color: Color) -> void:
	Typography.apply(label, pixels)
	label.position = Vector2(30, y)
	label.size.x = 146
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", color)
	board.add_child(label)

func read_sign(signpost: Dictionary) -> void:
	if visible:
		return
	board.texture = signpost.art
	title.text = signpost.text
	detail.text = signpost.detail
	var shift := 5 if signpost.direction == -1 else (-5 if signpost.direction == 1 else 3)
	var face := title.get_theme_font("font")
	var pixels := 14
	while pixels > 11 and face.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x > 140:
		pixels -= 1
	title.add_theme_font_size_override("font_size", pixels)
	title.position.x = 30 + shift
	detail.position.x = 30 + shift
	show()
	voice.stream = LIFT
	voice.play()
	animation = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animation.tween_property(board, "position", REST, 0.43)
	animation.tween_property(shade, "modulate:a", 0.53, 0.37)

func close() -> void:
	if not visible or closing:
		return
	closing = true
	voice.stream = LOWER
	voice.play()
	animation.kill()
	animation = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	animation.tween_property(board, "position", BELOW, 0.30)
	animation.tween_property(shade, "modulate:a", 0.0, 0.30)
	await animation.finished
	reset()
	closed.emit()

func reset() -> void:
	if animation != null:
		animation.kill()
	hide()
	closing = false
	voice.stop()
	board.position = BELOW
	shade.modulate.a = 0.0
