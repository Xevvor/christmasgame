extends Node2D

const Typography := preload("res://scripts/ui_type.gd")
const ROLL := preload("res://art/audio/parchment-roll.wav")
const UNROLL := preload("res://art/audio/parchment-unroll.wav")
const LEFT_CURL := preload("res://art/cartoon/scroll-curl-left.png")
const RIGHT_CURL := preload("res://art/cartoon/scroll-curl-right.png")
const CLOSE_TIME := 0.30
const OPEN_TIME := 0.34
const INK := Color("#694436")
const FACE := Color("#f1dab0")
const LIGHT := Color("#fff1cc")
const FOLD := Color("#c29059")
const PAPER_FACE := Rect2i(0, 3, 0, 16)

var rustle := AudioStreamPlayer.new()
var surface := Control.new()
var caption := Label.new()
var paper_width := 88
var span := 0
var roll_animation: Tween
var next_title := ""
var openness := 1.0:
	set(value):
		openness = value
		update_paper()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
	var pixels := 10
	while pixels > 1 and (face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x > 148
			or face.get_height(pixels) > PAPER_FACE.size.y - 2):
		pixels -= 1
	caption.add_theme_font_size_override("font_size", pixels)
	var measured := face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
	paper_width = clampi(ceili((measured + 16) / 2.0) * 2, 88, 164)
	update_paper()

func close_for_travel() -> void:
	next_title = ""
	if roll_animation != null:
		roll_animation.kill()
	if openness <= 0.0:
		return
	play_rustle(false)
	roll_animation = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	roll_animation.tween_property(self, "openness", 0.0, CLOSE_TIME * openness)
	roll_animation.tween_callback(open_destination)

func arrive(value: String) -> void:
	next_title = value
	if openness <= 0.0:
		open_destination()

func open_destination() -> void:
	if next_title.is_empty():
		return
	set_area_title(next_title)
	next_title = ""
	play_rustle(true)
	roll_animation = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	roll_animation.tween_property(self, "openness", 1.0, OPEN_TIME)

func play_rustle(opening: bool) -> void:
	rustle.stream = UNROLL if opening else ROLL
	rustle.play()

func update_paper() -> void:
	span = roundi(paper_width * 0.5 * openness)
	var revealed := maxi(span - 5, 0)
	surface.position = Vector2(-revealed, 0)
	surface.size = Vector2(maxi(1, revealed * 2), 20)
	surface.visible = revealed > 0
	caption.size = Vector2(paper_width, caption.get_minimum_size().y)
	caption.position = Vector2(revealed - paper_width * 0.5,
		roundf(PAPER_FACE.get_center().y - caption.size.y * 0.5))
	queue_redraw()

func _draw() -> void:
	if span > 0:
		draw_rect(Rect2(-span, 2, 2 * span, 18), INK)
		draw_rect(Rect2(-span, 3, 2 * span, 16), FACE)
		draw_rect(Rect2(-span, 3, 2 * span, 1), LIGHT)
		draw_rect(Rect2(-span, 18, 2 * span, 1), FOLD)
		# Nicks in the edge stay at fixed points on the exposed paper.
		for x in [-24, -9, 17, 33]:
			if absi(x) < span - 5:
				draw_rect(Rect2(x, 2 if x % 2 else 19, 2, 1), FACE)
	var roll_center := maxi(span, 4)
	draw_texture(LEFT_CURL, Vector2(-roll_center - 6, -1))
	draw_texture(RIGHT_CURL, Vector2(roll_center - 6, -1))
