extends Node2D

const ICON := preload("res://art/cartoon/magic-sleigh.png")
const ELF := preload("res://art/cartoon/elf-messenger.png")
const ELF_DIAGONAL := preload("res://art/cartoon/elf-messenger-diagonal.png")
const PORTRAIT := preload("res://art/dialogue/elf-messenger-portrait.png")
const Actor := preload("res://scripts/winter_actor.gd")
const Text := preload("res://scripts/ui_type.gd")
const Progress := preload("res://scripts/shard_progress.gd")
const REWARD := preload("res://art/audio/sleigh-gift.wav")
const BELLS := preload("res://art/audio/sleigh-travel.wav")
const TOWN := "res://town.tscn"
const DOCK := Vector2(8, 94)
const CENTER := Vector2(192, 105)

enum Stage { READY, ARRIVAL, SPEECH, GIFT, CONFIRM, TRAVEL }

var display: Node
var stage := Stage.READY
var unlocked := false
var hud := Button.new()
var modal := Control.new()
var cancel := Button.new()
var confirm := Button.new()
var upper := ColorRect.new()
var lower := ColorRect.new()
var gift := Sprite2D.new()
var gift_caption: Label
var elf: Actor
var shown_area: Node
var shine := 0.0
var sparkle_clock := 0.0
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	hud.name = "SleighButton"
	hud.position = DOCK
	hud.size = Vector2(42, 34)
	hud.focus_mode = Control.FOCUS_NONE
	hud.tooltip_text = "Stebuklingos rogės"
	style_button(hud)
	var art := TextureRect.new()
	art.texture = ICON
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.position = Vector2(4, 1)
	art.size = Vector2(33, 25)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(art)
	var key := make_label("R", 8, Color("#f9dda0"))
	key.position = Vector2(17, 24)
	hud.add_child(key)
	hud.pressed.connect(open_confirmation)
	add_child(hud)
	hud.hide()

	configure_bar(upper, Vector2(0, -14))
	configure_bar(lower, Vector2(0, 216))
	gift.texture = ICON
	gift.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gift.z_index = 10
	gift.hide()
	add_child(gift)
	gift_caption = make_label("Stebuklingos rogės", 12, Color("#ffedbc"))
	gift_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gift_caption.add_theme_color_override("font_outline_color", Color("#402737"))
	gift_caption.add_theme_constant_override("outline_size", 4)
	gift_caption.size.x = 170
	gift_caption.position = Vector2(107, 136)
	gift_caption.z_index = 10
	gift_caption.hide()
	add_child(gift_caption)
	build_confirmation()
	add_child(audio)

func configure_bar(bar: ColorRect, point: Vector2) -> void:
	bar.position = point
	bar.size = Vector2(384, 14)
	bar.color = Color.BLACK
	bar.z_index = 9
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)

func make_label(value: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_override("font", Text.FONT)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func style(fill: Color, edge: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	box.anti_aliasing = false
	return box

func style_button(button: Button) -> void:
	button.add_theme_font_override("font", Text.FONT)
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_stylebox_override("normal", style(Color("#5a3541"), Color("#b68056")))
	button.add_theme_stylebox_override("hover", style(Color("#785061"), Color("#f0ce84")))
	button.add_theme_stylebox_override("pressed", style(Color("#4b2b37"), Color("#f0ce84")))
	button.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, Color("#ffe39c")))
	button.add_theme_stylebox_override("disabled", style(Color("#353044"), Color("#65536a")))

func build_confirmation() -> void:
	modal.name = "SleighConfirmation"
	modal.z_index = 13
	modal.size = Vector2(384, 216)
	add_child(modal)
	modal.hide()
	var dim := ColorRect.new()
	dim.color = Color("#17112391")
	dim.size = modal.size
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	modal.add_child(dim)
	var frame := Panel.new()
	frame.position = Vector2(72, 53)
	frame.size = Vector2(240, 110)
	var wood := style(Color("#633a38"), Color("#d5a469"))
	wood.shadow_color = Color("#1c1323")
	wood.shadow_size = 2
	wood.set_border_width_all(2)
	frame.add_theme_stylebox_override("panel", wood)
	modal.add_child(frame)
	var parchment := Panel.new()
	parchment.position = Vector2(6, 6)
	parchment.size = Vector2(228, 98)
	parchment.add_theme_stylebox_override("panel", style(Color("#f4dfb2"), Color("#bf8e62")))
	frame.add_child(parchment)
	for row in [
		["Stebuklingos rogės", 14, 6],
		["Ar nori grįžti į Žibintų miestelį?", 11, 33],
		["Į šią vietą turėsi sugrįžti pats.", 10, 48],
	]:
		var label := make_label(row[0], row[1], Color("#4b2d3a"))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.position = Vector2(0, row[2])
		label.size.x = 228
		parchment.add_child(label)
	confirm.text = "Keliauti"
	cancel.text = "Atšaukti"
	for button in [confirm, cancel]:
		style_button(button)
		button.size = Vector2(80, 20)
		parchment.add_child(button)
	confirm.position = Vector2(26, 67)
	cancel.position = Vector2(122, 67)
	confirm.pressed.connect(confirm_travel)
	cancel.pressed.connect(close_confirmation)

func available() -> bool:
	return display != null and stage == Stage.READY and unlocked and not display.changing 		and display.area.scene_file_path != TOWN and display.area.can_use_sleigh()

func blocks_area() -> bool:
	return stage != Stage.READY

func _process(delta: float) -> void:
	hud.visible = unlocked and stage != Stage.GIFT
	hud.disabled = not available()
	if shine > 0.0:
		sparkle_clock += delta
		queue_redraw()

func handle_input(event: InputEvent) -> bool:
	if event.is_action_pressed("fullscreen"):
		return false
	if event.is_action_pressed("sleigh"):
		if not event.is_echo():
			open_confirmation()
		return true
	if stage == Stage.CONFIRM:
		if event.is_action_pressed("ui_cancel"):
			close_confirmation()
			return true
		return event.is_action_pressed("star_progress") or event.is_action_pressed("interact")
	if stage == Stage.SPEECH and event.is_action_pressed("interact") and not event.is_echo():
		if not shown_area.dialogue.advance():
			shown_area.dialogue.dismiss()
			show_gift()
		return true
	return stage != Stage.READY and event.is_action_pressed("star_progress")

func on_collection(id: int) -> void:
	if unlocked or stage != Stage.READY or not Progress.unlocks_sleigh(id):
		return
	stage = Stage.ARRIVAL
	shown_area = display.area
	lock_area(shown_area, true)
	play_arrival(id)

func lock_area(area: Node, locked: bool) -> void:
	area.scripted_lock = locked
	area.player.input_locked = locked
	if locked:
		area.controls_card.hide()
		area.sign_hint.clear()
		area.prompt.hide()

func play_arrival(id: int) -> void:
	await get_tree().create_timer(0.76).timeout
	if id == Progress.FOREST_SHRINE and shown_area.opening:
		await get_tree().create_timer(0.35).timeout
	display.scroll.hide()
	var notice_fade := create_tween()
	notice_fade.tween_property(display.journal.notice, "modulate:a", 0.0, 0.18)
	notice_fade.tween_callback(display.journal.notice.hide)
	slide_bars(true)
	# Both paths approach on the side of the collectible clear of its landmark.
	var path: Array = [Vector2(482, 150), Vector2(454, 151), Vector2(446, 148)] 		if id == Progress.OLD_SPRUCE else [Vector2(292, 217), Vector2(335, 230), Vector2(350, 217), Vector2(349, 204)]
	elf = Actor.new()
	elf.name = "ElfMessenger"
	elf.collision_layer = 0
	elf.collision_mask = 0
	elf.dress(ELF, ELF_DIAGONAL, 4.0)
	elf.position = path[0]
	elf.modulate.a = 0.0
	shown_area.world.add_child(elf)
	shown_area.add_ground_detail(elf, 4)
	create_tween().tween_property(elf, "modulate:a", 1.0, 0.22)
	for point in path.slice(1):
		var origin := elf.position
		var distance := origin.distance_to(point)
		var walk := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		walk.tween_method(move_elf.bind(origin, point), 0.0, 1.0, distance / 54.0)
		await walk.finished
	elf.update_facing(shown_area.player.position - elf.position)
	elf.animate(Vector2.ZERO)
	shown_area.player.update_facing(elf.position - shown_area.player.position)
	shown_area.player.animate(Vector2.ZERO)
	var lines: Array[String] = [
		"Pagaliau tave radau! Turiu dovaną nuo Kalėdų Senelio.",
		"Tai stebuklingos rogės. Jos parveš tave į Žibintų miestelį.",
		"Paspausk R, kai norėsi grįžti. Sėkmės kelionėje!",
	]
	shown_area.dialogue.begin(elf, "Elfas Gilius", lines, 1.12, PORTRAIT)
	stage = Stage.SPEECH

func move_elf(amount: float, from: Vector2, to: Vector2) -> void:
	var position_on_path := from.lerp(to, amount)
	elf.animate(position_on_path - elf.position)
	elf.position = position_on_path

func slide_bars(entering: bool) -> Tween:
	var bars := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	bars.tween_property(upper, "position:y", 0.0 if entering else -14.0, 0.25)
	bars.tween_property(lower, "position:y", 202.0 if entering else 216.0, 0.25)
	return bars

func show_gift() -> void:
	stage = Stage.GIFT
	show_magic(CENTER, REWARD)
	gift.position = CENTER
	gift.scale = Vector2.ONE * 0.35
	gift.modulate.a = 1.0
	gift.show()
	gift_caption.show()
	var appear := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	appear.tween_property(gift, "scale", Vector2.ONE * 1.8, 0.4)
	await appear.finished
	await get_tree().create_timer(0.24).timeout
	gift_caption.hide()
	var fly := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC)
	fly.tween_property(gift, "position", DOCK + Vector2(21, 14), 0.58)
	fly.tween_property(gift, "scale", Vector2.ONE * 0.76, 0.58)
	await fly.finished
	unlocked = true
	stage = Stage.ARRIVAL
	gift.hide()
	hud.scale = Vector2.ONE * 1.15
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(hud, "scale", Vector2.ONE, 0.27)
	if is_instance_valid(elf):
		create_tween().tween_property(elf, "modulate:a", 0.0, 0.24)
	await slide_bars(false).finished
	display.scroll.show()
	clear_magic()
	elf.queue_free()
	lock_area(shown_area, false)
	shown_area = null
	stage = Stage.READY

func open_confirmation() -> void:
	if not available():
		return
	stage = Stage.CONFIRM
	shown_area = display.area
	lock_area(shown_area, true)
	modal.show()
	cancel.grab_focus()

func close_confirmation() -> void:
	if stage != Stage.CONFIRM:
		return
	modal.hide()
	lock_area(shown_area, false)
	shown_area = null
	stage = Stage.READY

func confirm_travel() -> void:
	if stage != Stage.CONFIRM:
		return
	stage = Stage.TRAVEL
	modal.hide()
	var screen_point: Vector2 = display.viewport.get_canvas_transform() * shown_area.player.global_position
	show_magic(screen_point - Vector2(0, 13), BELLS)
	await get_tree().create_timer(0.73).timeout
	clear_magic()
	await display.travel(TOWN, &"sleigh", true)
	lock_area(display.area, false)
	shown_area = null
	stage = Stage.READY

func show_magic(point: Vector2, stream: AudioStream) -> void:
	gift.position = point
	sparkle_clock = 0.0
	shine = 1.0
	audio.stream = stream
	audio.volume_db = -6
	audio.play()

func clear_magic() -> void:
	shine = 0.0
	queue_redraw()

func _draw() -> void:
	if shine <= 0.0:
		return
	var radius := 20.0 + 12.0 * sin(minf(sparkle_clock, 1.0) * PI)
	for rim in [0.7, 0.92, 1.16]:
		draw_circle(gift.position, radius * float(rim), Color(0.94, 0.76, 0.48, 0.044))
	for i in 3:
		var start := sparkle_clock * 3.2 + i * TAU / 3.0
		draw_arc(gift.position + Vector2(0, i - 1), radius + i,
			start, start + PI * 0.40, 14, Color(0.96, 0.83, 0.52, 0.48), 1.0)
	for i in 16:
		var age := fposmod(sparkle_clock * 1.35 + i * 0.17, 1.0)
		var orbit := Vector2.from_angle(i * 2.4 + age * 1.8) * (12.0 + 32.0 * age)
		var point := (gift.position + orbit).round()
		var tint := Color(1.0, 0.86, 0.56, sin(age * PI) * 0.92)
		draw_rect(Rect2(point, Vector2.ONE), tint)
		if i % 3 == 0:
			draw_rect(Rect2(point - Vector2(2, 0), Vector2(5, 1)), Color(tint, tint.a * 0.65))
			draw_rect(Rect2(point - Vector2(0, 2), Vector2(1, 5)), Color(tint, tint.a * 0.65))
