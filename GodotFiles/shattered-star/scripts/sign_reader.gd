extends Node2D

signal closed

const Typography := preload("res://scripts/ui_type.gd")
const Keycap := preload("res://scripts/interaction_keycap.gd")
const LIFT := preload("res://art/audio/wooden-sign-lift.wav")
const LOWER := preload("res://art/audio/wooden-sign-lower.wav")
const REST := Vector2(86, 62)
const BELOW := Vector2(86, 226)

var shade := ColorRect.new()
var board := Node2D.new()
var carving := Sprite2D.new()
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
	carving.centered = false
	carving.scale = Vector2(0.5, 0.5)
	carving.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	board.add_child(carving)
	add_child(board)
	setup_label(hint, 9, 101.0, Color("#fff0cc"))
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
	carving.texture = signpost.art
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
