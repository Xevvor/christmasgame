extends Node2D

const NAME_FONT := preload("res://art/dialogue/PixelifySans.ttf")
const Portrait := preload("res://scripts/dialogue_portrait.gd")
const CHIRP := preload("res://art/dialogue/wooden-syllable.wav")
const BODY_SIZE := 19
const NAME_SIZE := 10
const TEXT_WIDTH := 290
const PAGE_LINES := 3
const PADDING := 8
const LINE_HEIGHT := 11
const PORTRAIT_WIDTH := 56
const PORTRAIT_GAP := 4
const OPEN_TIME := 0.18
const CLOSE_TIME := 0.12

var anchor: Node2D
var world_view: Viewport
var plaque := Node2D.new()
var portrait := Portrait.new()
var title := Label.new()
var body := Label.new()
var typeface: Font
var voice := AudioStreamPlayer.new()
var pages: Array[String] = []
var page_expressions: Array[StringName] = []
var page_index := 0
var extent := Vector2.ZERO
var text_width := 0.0
var box_top := 0.0
var tab_width := 0.0
var pointer := 0.0
var revealed := 0
var next_letter := 0.0
var voiced_letters := 0
var pitch := 1.0
var open_amount := 0.0
var closing := false
var pulse := 0.0
var voice_random := RandomNumberGenerator.new()

func _ready() -> void:
	z_index = 8
	add_child(plaque)
	plaque.draw.connect(draw_frame)
	typeface = ThemeDB.fallback_font
	configure_label(title, NAME_FONT, NAME_SIZE, Color("#ffe4a0"))
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	configure_label(body, typeface, BODY_SIZE, Color("#3d2932"))
	body.scale = Vector2(0.5, 0.5)
	body.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	body.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	body.add_theme_constant_override("line_spacing", LINE_HEIGHT * 2 - roundi(typeface.get_height(BODY_SIZE)))
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	plaque.add_child(portrait)
	voice.stream = CHIRP
	voice.bus = &"Dialogue"
	voice.volume_db = -14.0
	add_child(voice)
	hide()

func configure_label(item: Label, font: Font, font_size: int, color: Color) -> void:
	item.add_theme_font_override("font", font)
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", color)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_child(item)

func begin(actor: Node2D, display_name: String, lines: Array[String], voice_pitch: float,
		art: Texture2D = null, expressions: Array[StringName] = []) -> void:
	voice.stop()
	anchor = actor
	title.text = display_name
	pitch = voice_pitch
	pages.clear()
	page_expressions.clear()
	portrait.start(art)
	for index in range(lines.size()):
		var expression := expressions[index] if index < expressions.size() else &"neutral"
		paginate(lines[index], expression)
	page_index = 0
	closing = false
	open_amount = 0.0
	show_page()
	place_plaque()
	show()

func paginate(line: String, expression: StringName) -> void:
	var paragraph := TextParagraph.new()
	paragraph.width = TEXT_WIDTH
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	paragraph.add_string(line, typeface, BODY_SIZE)
	var rows: PackedStringArray = []
	for index in range(paragraph.get_line_count()):
		var span := paragraph.get_line_range(index)
		rows.append(line.substr(span.x, span.y - span.x).strip_edges())
		if rows.size() == PAGE_LINES:
			pages.append("\n".join(rows))
			page_expressions.append(expression)
			rows.clear()
	if not rows.is_empty() or line.is_empty():
		pages.append("\n".join(rows))
		page_expressions.append(expression)

func show_page() -> void:
	voice.stop()
	var message := pages[page_index]
	var rows := message.split("\n")
	var name_width := NAME_FONT.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
	tab_width = clampf(ceilf(name_width) + 18.0, 40.0, 106.0)
	text_width = tab_width + 10.0
	for row in rows:
		var width := typeface.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, BODY_SIZE).x * 0.5
		text_width = maxf(text_width, ceilf(width) + PADDING * 2 + 5.0)
	var frame_height := 24 + rows.size() * LINE_HEIGHT
	var portrait_width := PORTRAIT_WIDTH + PORTRAIT_GAP if portrait.visible else 0
	extent = Vector2(text_width + portrait_width, maxi(PORTRAIT_WIDTH if portrait.visible else 0, frame_height))
	box_top = extent.y - frame_height
	title.position = Vector2(PADDING + 4, box_top + 1)
	title.size.x = tab_width - 15
	body.position = Vector2(PADDING, box_top + 15)
	portrait.express(page_expressions[page_index])
	body.text = message
	body.visible_characters = 0
	revealed = 0
	voiced_letters = 0
	next_letter = 0.11
	pulse = 0.0

func advance() -> bool:
	if revealed < body.text.length():
		finish_reveal()
		return true
	if page_index + 1 == pages.size():
		return false
	page_index += 1
	show_page()
	return true

func finish_reveal() -> void:
	revealed = body.text.length()
	body.visible_characters = -1
	voice.stop()
	portrait.rest()

func dismiss() -> void:
	voice.stop()
	portrait.express(&"neutral")
	closing = true

func _process(delta: float) -> void:
	if not visible:
		return
	if not is_instance_valid(anchor):
		voice.stop()
		portrait.rest()
		hide()
		return
	var duration := CLOSE_TIME if closing else OPEN_TIME
	open_amount = move_toward(open_amount, 0.0 if closing else 1.0, delta / duration)
	if closing and is_zero_approx(open_amount):
		hide()
		anchor = null
		return
	if not closing:
		portrait.animate(delta)
		update_text(delta)
	place_plaque()

func update_text(delta: float) -> void:
	if revealed == body.text.length():
		pulse += delta
		return
	next_letter -= delta
	var chirp_due := false
	while next_letter <= 0.0 and revealed < body.text.length():
		var glyph := body.text[revealed]
		revealed += 1
		portrait.speak(glyph)
		next_letter += 0.024 + float(revealed % 3) * 0.004
		if glyph in [".", "?", "!", "…"]:
			next_letter += 0.15
		elif glyph in [",", ";", ":", "—"]:
			next_letter += 0.075
		elif glyph.to_lower() != glyph.to_upper() or glyph.is_valid_int():
			voiced_letters += 1
			chirp_due = chirp_due or voiced_letters % 3 == 1
	if revealed == body.text.length():
		finish_reveal()
	else:
		body.visible_characters = revealed
		if chirp_due and not voice.playing:
			voice.pitch_scale = pitch * voice_random.randf_range(0.94, 1.06)
			voice.play()

func place_plaque() -> void:
	var lift := ease(open_amount, 0.55)
	plaque.modulate.a = lift
	var view := world_view.get_visible_rect()
	var camera_transform := world_view.get_canvas_transform()
	var foot := camera_transform * anchor.global_position
	var desired := foot - Vector2(extent.x * 0.5, extent.y + 37.0 - 4.0 * (1.0 - lift))
	var top_left := desired.clamp(view.position + Vector2(3, 3), view.end - extent - Vector2(3, 11)).round()
	plaque.global_position = (camera_transform.affine_inverse() * top_left) if get_viewport() == world_view else top_left
	pointer = clampf(roundf(foot.x - top_left.x), 8, extent.x - 8)
	var portrait_lift := lift if closing else ease(clampf((open_amount - 0.12) / 0.88, 0.0, 1.0), 0.55)
	portrait.position = Vector2(text_width + PORTRAIT_GAP, extent.y - PORTRAIT_WIDTH + roundf(3.0 * (1.0 - portrait_lift)))
	portrait.modulate.a = portrait_lift
	plaque.queue_redraw()

func draw_frame() -> void:
	var w := text_width
	var h := extent.y
	var y := box_top
	var ink := Color("#392630")
	var wood := Color("#7d4733")
	var gold := Color("#e8b975")
	var parchment := Color("#f9e9c7")
	# The long edges and end-grain caps share a tapered, hand-cut silhouette.
	plaque.draw_rect(Rect2(4, y + 13, w - 4, h - y - 11), Color("#30203865"))
	plaque.draw_colored_polygon(PackedVector2Array([
		Vector2(0, y + 15), Vector2(5, y + 9), Vector2(w - 8, y + 9),
		Vector2(w - 3, y + 11), Vector2(w, y + 17), Vector2(w, h - 7),
		Vector2(w - 6, h), Vector2(5, h), Vector2(0, h - 6)
	]), ink)
	plaque.draw_colored_polygon(PackedVector2Array([
		Vector2(2, y + 16), Vector2(6, y + 11), Vector2(w - 8, y + 11),
		Vector2(w - 2, y + 17), Vector2(w - 2, h - 7), Vector2(w - 7, h - 2),
		Vector2(6, h - 2), Vector2(2, h - 6)
	]), wood)
	plaque.draw_rect(Rect2(7, y + 11, w - 15, 1), Color("#c89058"))
	plaque.draw_rect(Rect2(6, y + 14, w - 12, h - y - 19), Color("#c39165"))
	plaque.draw_colored_polygon(PackedVector2Array([
		Vector2(6, y + 15), Vector2(w - 12, y + 15), Vector2(w - 6, y + 20),
		Vector2(w - 6, h - 8), Vector2(w - 8, h - 6), Vector2(10, h - 6),
		Vector2(6, h - 10)
	]), parchment)
	plaque.draw_colored_polygon(PackedVector2Array([
		Vector2(w - 12, y + 15), Vector2(w - 12, y + 20), Vector2(w - 6, y + 20)
	]), Color("#e6cca1"))
	plaque.draw_rect(Rect2(10, h - 7, w - 20, 1), Color("#e9d2a7"))
	for i in range(19, int(w) - 13, 23):
		plaque.draw_rect(Rect2(i, h - 9 - i % 2, 2, 1), Color("#f0dbb6"))
	for i in range(13, int(w) - 13, 19):
		plaque.draw_rect(Rect2(i, h - 4 + (i % 2), 5, 1), Color("#a96e48"))
	plaque.draw_rect(Rect2(3, y + 17, 1, 5), gold)
	plaque.draw_rect(Rect2(w - 4, h - 13, 1, 4), gold)
	var tab := tab_width
	plaque.draw_colored_polygon(PackedVector2Array([
		Vector2(6, y + 13), Vector2(6, y + 4), Vector2(10, y),
		Vector2(tab + 3, y), Vector2(tab + 7, y + 5), Vector2(tab + 4, y + 13)
	]), ink)
	plaque.draw_rect(Rect2(9, y + 2, tab - 3, 10), Color("#8b5138"))
	plaque.draw_rect(Rect2(11, y + 2, tab - 8, 1), Color("#bb8052"))
	draw_star(Vector2(tab - 1, y + 7), gold)
	if not closing and revealed == body.text.length():
		draw_star(Vector2(w - 12, h - 9 - floorf(fmod(pulse * 3.0, 2.0))), Color("#92572f"))
	if portrait.visible:
		plaque.draw_rect(Rect2(w - 2, h - 20, 7, 5), ink)
		plaque.draw_rect(Rect2(w - 1, h - 19, 6, 2), Color("#b17b50"))
	# If screen-edge fitting puts the portrait over the speaker, the tail
	# joins the portrait frame instead of pointing back across the parchment.
	for step in range(3):
		var half_width := 4 - step
		plaque.draw_rect(Rect2(pointer - half_width, h - 1 + step * 2, half_width * 2 + 1, 2), ink)
		plaque.draw_rect(Rect2(pointer - half_width + 1, h - 1 + step * 2, half_width * 2 - 1, 1), wood)
	plaque.draw_rect(Rect2(pointer, h + 5, 1, 1), ink)

func draw_star(point: Vector2, color: Color) -> void:
	plaque.draw_colored_polygon(PackedVector2Array([
		point + Vector2(0, -3), point + Vector2(1, -1), point + Vector2(3, 0),
		point + Vector2(1, 1), point + Vector2(0, 3), point + Vector2(-1, 1),
		point + Vector2(-3, 0), point + Vector2(-1, -1)
	]), color)
