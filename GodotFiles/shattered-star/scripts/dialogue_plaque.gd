extends Node2D

const Typography := preload("res://scripts/ui_type.gd")
const NAME_FONT := Typography.FONT
const Keycap := preload("res://scripts/interaction_keycap.gd")
const Portrait := preload("res://scripts/dialogue_portrait.gd")
const CHIRP := preload("res://art/dialogue/wooden-syllable.wav")
const BODY_SIZE := 21
const NAME_SIZE := 10
const TEXT_WIDTH := 290
const PAGE_LINES := 3
const PADDING := 8
const LINE_HEIGHT := 13
const PORTRAIT_WIDTH := 56
const PORTRAIT_GAP := 4
const OPEN_TIME := 0.18
const CLOSE_TIME := 0.12

var anchor: Node2D
var listener: Node2D
var world_view: Viewport
var top_margin := 3.0
var plaque := Node2D.new()
var portrait := Portrait.new()
var title := Label.new()
var body := Label.new()
var typeface: Font
var sentence_ends := RegEx.create_from_string("[.!?…]+[“”’»\"')\\]]*(?=\\s|$)")
var abbreviation := RegEx.create_from_string("(?:^|\\s)(?i:pvz|t\\. y|t\\. t|kt|pan|nr|pav|val|min|m|d|g|dr|prof|t)\\.$|(?:^|\\s)\\p{Lu}\\.$")
var voice := AudioStreamPlayer.new()
var choice_panel := Node2D.new()
var choices: Array[Dictionary] = []
var choice_labels: Array[Label] = []
var choosing := false
var selected := 0
var choice_height := 0.0
var choice_fade := 0.0
var pages: Array[String] = []
var page_expressions: Array[StringName] = []
var page_index := 0
var extent := Vector2.ZERO
var text_width := 0.0
var box_top := 0.0
var tab_width := 0.0
var pointer := 0.0
var speaker_side := 1
var selection_y := 0.0
var revealed := 0
var next_letter := 0.0
var voiced_letters := 0
var pitch := 1.0
var open_amount := 0.0
var closing := false
var pulse := 0.0
var continuation := Keycap.new()
var voice_random := RandomNumberGenerator.new()

func _ready() -> void:
	z_index = 8
	add_child(plaque)
	plaque.draw.connect(draw_frame)
	typeface = Typography.raster(0.5)
	configure_label(title, Typography.raster(), NAME_SIZE, Color("#ffe4a0"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	configure_label(body, typeface, BODY_SIZE, Color("#3d2932"))
	body.scale = Vector2(0.5, 0.5)
	body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	body.add_theme_constant_override("line_spacing", LINE_HEIGHT * 2 - roundi(typeface.get_height(BODY_SIZE)))
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	plaque.add_child(portrait)
	plaque.add_child(continuation)
	continuation.hide()
	plaque.add_child(choice_panel)
	choice_panel.draw.connect(draw_choices)
	choice_panel.hide()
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
		art: Texture2D = null, expressions: Array[StringName] = [], options: Array = []) -> void:
	voice.stop()
	anchor = actor
	title.text = display_name
	pitch = voice_pitch
	pages.clear()
	page_expressions.clear()
	choices.clear()
	for option in options:
		var condition: Callable = option.get("condition", Callable())
		if not condition.is_valid() or condition.call():
			choices.append(option)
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

func split_sentences(paragraph: String) -> PackedStringArray:
	var result := PackedStringArray()
	var start := 0
	for boundary in sentence_ends.search_all(paragraph):
		var finish := boundary.get_end()
		var sentence := paragraph.substr(start, finish - start).strip_edges()
		var rest := paragraph.substr(finish).strip_edges()
		if not rest.is_empty():
			if abbreviation.search(sentence) != null:
				continue
			var mark := boundary.get_string()
			var next := rest.left(1)
			if (mark == "…" or mark == "...") and next != next.to_upper():
				continue
		if not sentence.is_empty():
			result.append(sentence)
		start = finish
	var remainder := paragraph.substr(start).strip_edges()
	if not remainder.is_empty():
		result.append(remainder)
	return result

func wrap_text(value: String, adaptive := false) -> PackedStringArray:
	var paragraph := TextParagraph.new()
	paragraph.width = TEXT_WIDTH
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	if adaptive:
		paragraph.break_flags |= TextServer.BREAK_ADAPTIVE
	paragraph.add_string(value, typeface, BODY_SIZE)
	var rows := PackedStringArray()
	for index in range(paragraph.get_line_count()):
		var span := paragraph.get_line_range(index)
		rows.append(value.substr(span.x, span.y - span.x).strip_edges())
	return rows

func paginate(line: String, expression: StringName) -> void:
	var start := pages.size()
	var pending := ""
	for paragraph in line.split("\n", false):
		for sentence in split_sentences(paragraph):
			var combined := sentence if pending.is_empty() else pending + " " + sentence
			var rows := wrap_text(combined)
			if fits_page(rows):
				pending = combined
				continue
			if not pending.is_empty():
				add_page(wrap_text(pending), expression)
			rows = wrap_text(sentence)
			if fits_page(rows):
				pending = sentence
			else:
				push_warning("Dialogue sentence exceeds page size: " + sentence)
				# Keep unexpected content readable. Authored dialogue is checked
				# separately so this fallback is reserved for invalid content.
				rows = wrap_text(sentence, true)
				for index in range(0, rows.size(), PAGE_LINES):
					add_page(rows.slice(index, index + PAGE_LINES), expression)
				pending = ""
		if not pending.is_empty():
			add_page(wrap_text(pending), expression)
			pending = ""
	if pages.size() == start:
		add_page(PackedStringArray([""]), expression)

func fits_page(rows: PackedStringArray) -> bool:
	if rows.size() > PAGE_LINES:
		return false
	for row in rows:
		if typeface.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, BODY_SIZE).x > TEXT_WIDTH:
			return false
	return true

func add_page(rows: PackedStringArray, expression: StringName) -> void:
	pages.append("\n".join(rows))
	page_expressions.append(expression)

func show_page() -> void:
	voice.stop()
	choosing = false
	choice_panel.hide()
	var message := pages[page_index]
	var rows := message.split("\n")
	var name_width := NAME_FONT.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
	tab_width = clampf(ceilf(name_width) + 23.0, 40.0, 106.0)
	text_width = tab_width + 10.0
	if not choices.is_empty():
		text_width = maxf(text_width, 166.0)
	for row in rows:
		var width := typeface.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, BODY_SIZE).x * 0.5
		text_width = maxf(text_width, ceilf(width) + PADDING * 2 + continuation.extent + 7.0)
	var frame_height := 24 + rows.size() * LINE_HEIGHT
	var portrait_width := PORTRAIT_WIDTH + PORTRAIT_GAP if portrait.visible else 0
	extent = Vector2(text_width + portrait_width, maxi(PORTRAIT_WIDTH if portrait.visible else 0, frame_height))
	box_top = extent.y - frame_height
	# The crest owns the right end of the tab. Balance the name within the
	# remaining wood and center the cap-height ink against the crest.
	var name_top := roundf((9.6 - Typography.raster().get_ascent(NAME_SIZE)) * 2.0) * 0.5
	title.position = Vector2(11, box_top + name_top)
	title.size.x = tab_width - 17.0
	body.position = Vector2(PADDING, box_top + 15)
	portrait.express(page_expressions[page_index])
	body.text = message
	body.visible_characters = 0
	revealed = 0
	voiced_letters = 0
	next_letter = 0.11
	pulse = 0.0
	continuation.hide()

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
	if page_index == pages.size() - 1 and not choices.is_empty():
		show_choices()

func dismiss() -> void:
	voice.stop()
	portrait.express(&"neutral")
	choosing = false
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
		if choosing:
			choice_fade = move_toward(choice_fade, 1.0, delta * 8.0)
			selection_y = lerpf(selection_y, choice_labels[selected].position.y, 1.0 - exp(-delta * 23.0))
			choice_panel.queue_redraw()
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
	var footprint := extent + Vector2(0, choice_height + 4.0 if choice_panel.visible else 0.0)
	var desired := foot - Vector2(footprint.x * 0.5, footprint.y + 37.0 - 4.0 * (1.0 - lift))
	var top_left := desired.clamp(view.position + Vector2(3, top_margin), view.end - footprint - Vector2(3, 11)).round()
	if choice_panel.visible:
		top_left = fit_choices(top_left, footprint, foot, camera_transform, view)
		speaker_side = 1 if foot.x >= top_left.x + text_width * 0.5 else -1
	plaque.global_position = (camera_transform.affine_inverse() * top_left) if get_viewport() == world_view else top_left
	pointer = clampf(roundf(foot.x - top_left.x), 8, extent.x - 8)
	var portrait_lift := lift if closing else ease(clampf((open_amount - 0.12) / 0.88, 0.0, 1.0), 0.55)
	portrait.position = Vector2(text_width + PORTRAIT_GAP, extent.y - PORTRAIT_WIDTH + roundf(3.0 * (1.0 - portrait_lift)))
	portrait.modulate.a = portrait_lift
	if choice_panel.visible:
		choice_panel.position.y = extent.y + 4.0
		choice_panel.modulate.a = choice_fade
		pointer = minf(pointer, text_width - 8.0)
	continuation.visible = not closing and not choosing and revealed == body.text.length()
	continuation.position = Vector2(text_width - 9.0 - continuation.extent * 0.5,
		extent.y - 15.0 + sin(pulse * TAU / 1.55) * 0.65)
	continuation.modulate.a = clampf(pulse * 10.0, 0.0, 1.0)
	plaque.queue_redraw()

func fit_choices(origin: Vector2, footprint: Vector2, foot: Vector2, camera: Transform2D, view: Rect2) -> Vector2:
	var people: Array[Vector2] = [foot]
	if is_instance_valid(listener):
		people.append(camera * listener.global_position)
	var best := origin
	var best_cost := INF
	var candidates := [origin, Vector2(foot.x - text_width - 17, origin.y),
			Vector2(foot.x + 17, origin.y), Vector2(view.position.x + 3, origin.y),
			Vector2(view.end.x - footprint.x - 3, origin.y)]
	for person in people:
		candidates.append(Vector2(person.x - footprint.x - 11.0, origin.y))
		candidates.append(Vector2(person.x - text_width - 11.0, origin.y))
	for candidate in candidates:
		var point: Vector2 = candidate.clamp(view.position + Vector2(3, top_margin), view.end - footprint - Vector2(3, 11)).round()
		var cost := point.distance_to(origin) * 0.25
		for person in people:
			var actor_rect := Rect2(person + Vector2(-9, -31), Vector2(18, 33))
			cost += actor_rect.intersection(Rect2(point, extent)).get_area()
			cost += actor_rect.intersection(Rect2(point + Vector2(0, extent.y + 4), Vector2(text_width, choice_height))).get_area()
		if cost < best_cost:
			best = point
			best_cost = cost
	return best

func draw_frame() -> void:
	var w := text_width
	var h := extent.y
	var y := box_top
	var ink := Color("#392630")
	var wood := Color("#7d4733")
	var gold := Color("#e8b975")
	var parchment := Color("#f9e9c7")
	# Pixel strips share a top-left light source and a worn lower edge.
	plaque.draw_rect(Rect2(3, y + 12, w - 1, h - y - 10), Color("#30203865"))
	plaque.draw_rect(Rect2(1, y + 11, w - 2, h - y - 12), ink)
	plaque.draw_rect(Rect2(4, y + 9, w - 8, h - y - 9), ink)
	plaque.draw_rect(Rect2(3, y + 12, w - 6, h - y - 14), wood)
	plaque.draw_rect(Rect2(6, y + 10, w - 13, 1), Color("#ad744c"))
	plaque.draw_rect(Rect2(5, y + 14, w - 10, h - y - 19), Color("#c99e71"))
	plaque.draw_rect(Rect2(6, y + 15, w - 12, h - y - 21), parchment)
	plaque.draw_rect(Rect2(7, h - 7, w - 15, 1), Color("#e9d2a7"))
	plaque.draw_rect(Rect2(w - 12, y + 15, 6, 1), Color("#e4c69c"))
	plaque.draw_rect(Rect2(w - 9, y + 16, 3, 1), Color("#e4c69c"))
	for i in range(13, int(w) - 13, 23):
		plaque.draw_rect(Rect2(i, h - 4 + (i % 2), 5, 1), Color("#a96e48"))
	plaque.draw_rect(Rect2(3, y + 17, 1, 3), gold)
	var tab := tab_width
	plaque.draw_rect(Rect2(7, y + 2, tab - 1, 11), ink)
	plaque.draw_rect(Rect2(9, y, tab - 5, 13), ink)
	plaque.draw_rect(Rect2(9, y + 2, tab - 4, 9), Color("#8b5138"))
	plaque.draw_rect(Rect2(11, y + 1, tab - 9, 1), Color("#bb8052"))
	draw_star(Vector2(tab - 1, y + 6), gold)
	if portrait.visible:
		plaque.draw_rect(Rect2(w - 2, h - 20, 7, 5), ink)
		plaque.draw_rect(Rect2(w - 1, h - 19, 6, 2), Color("#b17b50"))
	# If screen-edge fitting puts the portrait over the speaker, the tail
	# joins the portrait frame instead of pointing back across the parchment.
	if choice_panel.visible:
		for step in range(3):
			var x := w + step if speaker_side > 0 else -step - 1.0
			plaque.draw_rect(Rect2(x, h - 8 + step, 1, 5 - 2 * step), ink)
		return
	for step in range(3):
		var half_width := 4 - step
		plaque.draw_rect(Rect2(pointer - half_width, h - 1 + step * 2, half_width * 2 + 1, 2), ink)
		plaque.draw_rect(Rect2(pointer - half_width + 1, h - 1 + step * 2, half_width * 2 - 1, 1), wood)
	plaque.draw_rect(Rect2(pointer, h + 5, 1, 1), ink)

func draw_star(point: Vector2, color: Color) -> void:
	plaque.draw_rect(Rect2(point - Vector2(0, 3), Vector2(1, 7)), color)
	plaque.draw_rect(Rect2(point - Vector2(3, 0), Vector2(7, 1)), color)
	plaque.draw_rect(Rect2(point - Vector2.ONE, Vector2(3, 3)), color)

func show_choices() -> void:
	if choosing:
		return
	for item in choice_labels:
		item.queue_free()
	choice_labels.clear()
	selected = 0
	choice_fade = 0.0
	choice_height = 5.0
	for option in choices:
		var item := Label.new()
		item.add_theme_font_override("font", typeface)
		item.add_theme_font_size_override("font_size", BODY_SIZE)
		item.add_theme_color_override("font_color", Color("#402932"))
		item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		item.scale = Vector2(0.5, 0.5)
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item.text = option.text
		item.position = Vector2(26, choice_height)
		item.size.x = (text_width - 33.0) * 2.0
		choice_panel.add_child(item)
		choice_labels.append(item)
		choice_height += ceilf(item.get_minimum_size().y * 0.5) + 2.0
	choice_height += 4.0
	choosing = true
	selection_y = choice_labels[0].position.y
	choice_panel.show()
	choice_panel.queue_redraw()

func move_choice(direction: int) -> void:
	selected = posmod(selected + direction, choices.size())
	choice_panel.queue_redraw()

func draw_choices() -> void:
	choice_panel.draw_rect(Rect2(0, 0, text_width, choice_height), Color("#4b3037"))
	choice_panel.draw_rect(Rect2(2, 2, text_width - 4, choice_height - 4), Color("#875138"))
	choice_panel.draw_rect(Rect2(4, 4, text_width - 8, choice_height - 8), Color("#f9e9c7"))
	if not choice_labels.is_empty():
		var item := choice_labels[selected]
		choice_panel.draw_rect(Rect2(5, selection_y, text_width - 10, ceilf(item.get_minimum_size().y * 0.5)), Color("#ecd1a4"))
		for i in range(3):
			choice_panel.draw_rect(Rect2(8 + i, selection_y + 3 + i, 1, 5 - 2 * i), Color("#794626"))
	for index in range(choice_labels.size()):
		if choices[index].get("importance") == &"story":
			var center := Vector2(18, choice_labels[index].position.y + 6)
			var motif := ["....#....", "...#+#...", "...#+#...", "###+++###",
				".#+++++#.", "..#+++#..", "..#+#+#..", "..##.##.."]
			for y in range(motif.size()):
				for x in range(motif[y].length()):
					var pixel: String = motif[y][x]
					if pixel != ".":
						choice_panel.draw_rect(Rect2(center + Vector2(x - 4, y - 4), Vector2.ONE),
							Color("#eac477") if pixel == "+" else Color("#92602f"))
