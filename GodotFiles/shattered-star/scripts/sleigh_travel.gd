extends Node2D

const ICON := preload("res://art/cartoon/magic-sleigh.png")
const DOCK_ICON := preload("res://art/cartoon/sleigh-dock-icon.png")
const HUD_STATES := preload("res://art/cartoon/sleigh-hud-states.png")
const TRAVEL_STATES := preload("res://art/cartoon/sleigh-travel-states.png")
const CANCEL_STATES := preload("res://art/cartoon/sleigh-cancel-states.png")
const PANEL := preload("res://art/cartoon/sleigh-confirmation-panel.png")
const KEYCAP := preload("res://art/cartoon/sleigh-keycap.png")
const SPARKLES := preload("res://art/cartoon/sleigh-sparkles.png")
const GIFT_GLOW := preload("res://art/cartoon/sleigh-gift-glow.png")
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
const HUD_SIZE := Vector2(30, 26)
const DOCK_CENTER := DOCK + Vector2(15, 12)
const SPRUCE_APPROACH := [Vector2(205, 239), Vector2(270, 251), Vector2(329, 232),
	Vector2(384, 205), Vector2(417, 198), Vector2(449, 193), Vector2(451, 169), Vector2(447, 149)]
const FOREST_APPROACH := [Vector2(152, 203), Vector2(196, 184), Vector2(236, 170),
	Vector2(284, 186), Vector2(318, 221), Vector2(347, 222), Vector2(349, 204)]

enum Stage { READY, ARRIVAL, SPEECH, GIFT, CONFIRM, TRAVEL }

var display: Node
var stage := Stage.READY
var unlocked := false
var hud := Button.new()
var hud_art: TextureRect
var hud_keycap: TextureRect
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
var gift_dust: Array[Dictionary] = []
var sparkle_random := RandomNumberGenerator.new()
var trail_origin := Vector2.ZERO
var flight_started := false
var audio := AudioStreamPlayer.new()

func _ready() -> void:
	hud.name = "SleighButton"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hud.position = DOCK
	hud.size = HUD_SIZE
	hud.pivot_offset = DOCK_CENTER - DOCK
	hud.focus_mode = Control.FOCUS_NONE
	hud.tooltip_text = "Stebuklingos rogės"
	style_button(hud, HUD_STATES, HUD_SIZE)
	hud_art = texture_rect(DOCK_ICON, Vector2(3, 3))
	hud.add_child(hud_art)
	hud_keycap = texture_rect(KEYCAP, Vector2(9, 22))
	hud.add_child(hud_keycap)
	var key := make_label("R", 8, Color("#50323d"))
	Text.apply(key, 8)
	key.position = Vector2(0, -2)
	key.size.x = 13
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_keycap.add_child(key)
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

func texture_rect(texture: Texture2D, point: Vector2) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.position = point
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

func style_button(button: Button, atlas: Texture2D, tile: Vector2) -> void:
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.add_theme_font_override("font", Text.raster(1.0, 1.0))
	button.add_theme_font_size_override("font_size", 11)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("#fff0cf"))
	var states := ["normal", "hover", "pressed", "disabled"]
	for i in states.size():
		var box := StyleBoxTexture.new()
		box.texture = atlas
		box.region_rect = Rect2(Vector2(tile.x * i, 0), tile)
		box.set_content_margin_all(0)
		button.add_theme_stylebox_override(states[i], box)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#ffe4a9")
	focus.set_border_width_all(1)
	focus.set_corner_radius_all(3)
	focus.anti_aliasing = false
	button.add_theme_stylebox_override("focus", focus)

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
	var panel := texture_rect(PANEL, Vector2(77, 51))
	modal.add_child(panel)
	for row in [
		["Stebuklingos rogės", 14, 11, Color("#fff0cf")],
		["Ar nori grįžti į Žibintų miestelį?", 12, 39, Color("#472b37")],
		["Į šią vietą turėsi sugrįžti pats.", 10, 55, Color("#6a4647")],
	]:
		var label := make_label(row[0], row[1], row[3])
		label.add_theme_font_override("font", Text.raster(1.0, 1.0))
		label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.position = Vector2(0, row[2])
		label.size.x = 230
		panel.add_child(label)
	confirm.text = "Keliauti"
	cancel.text = "Atšaukti"
	var choice_size := Vector2(82, 20)
	style_button(confirm, TRAVEL_STATES, choice_size)
	style_button(cancel, CANCEL_STATES, choice_size)
	for button in [confirm, cancel]:
		panel.add_child(button)
		button.size = choice_size
	confirm.position = Vector2(25, 76)
	cancel.position = Vector2(123, 76)
	confirm.pressed.connect(confirm_travel)
	cancel.pressed.connect(close_confirmation)

func available() -> bool:
	return display != null and stage == Stage.READY and unlocked and not display.changing 		and display.area.scene_file_path != TOWN and display.area.can_use_sleigh()

func blocks_area() -> bool:
	return stage != Stage.READY

func _process(delta: float) -> void:
	hud.visible = unlocked and stage != Stage.GIFT
	hud.disabled = not available() and stage != Stage.ARRIVAL
	hud_art.modulate.a = 0.62 if hud.disabled else 1.0
	hud_keycap.modulate.a = 0.68 if hud.disabled else 1.0
	if shine > 0.0:
		sparkle_clock += delta
		queue_redraw()
	elif not gift_dust.is_empty():
		sparkle_clock += delta
		queue_redraw()
	for i in range(gift_dust.size() - 1, -1, -1):
		if sparkle_clock >= gift_dust[i].start + gift_dust[i].life:
			gift_dust.remove_at(i)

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
	# Both routes start beyond the camera and follow the existing trails.
	var path := SPRUCE_APPROACH if id == Progress.OLD_SPRUCE else FOREST_APPROACH
	elf = Actor.new()
	elf.name = "ElfMessenger"
	elf.collision_layer = 0
	elf.collision_mask = 0
	elf.dress(ELF, ELF_DIAGONAL, 4.0)
	elf.position = path[0]
	shown_area.world.add_child(elf)
	shown_area.add_ground_detail(elf, 4)
	for point in path.slice(1):
		var origin := elf.position
		var distance := origin.distance_to(point)
		var walk := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		walk.tween_method(move_elf.bind(origin, point), 0.0, 1.0, distance / 70.0)
		await walk.finished
	elf.update_facing(shown_area.player.position - elf.position)
	elf.animate(Vector2.ZERO)
	shown_area.player.update_facing(elf.position - shown_area.player.position)
	shown_area.player.animate(Vector2.ZERO)
	var lines: Array[String] = [
		"Turiu dovaną tau nuo Kalėdų Senelio.",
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
	prepare_gift_dust()
	gift.position = CENTER
	gift.scale = Vector2.ONE * 0.35
	gift.modulate.a = 1.0
	gift.show()
	gift_caption.show()
	var appear := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	appear.tween_property(gift, "scale", Vector2.ONE * 1.8, 0.46)
	await appear.finished
	await get_tree().create_timer(0.76).timeout
	gift_caption.hide()
	flight_started = true
	trail_origin = CENTER
	var fly := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fly.tween_method(fly_gift, 0.0, 1.0, 1.02)
	await fly.finished
	unlocked = true
	stage = Stage.ARRIVAL
	gift.hide()
	clear_magic()
	hud.scale = Vector2.ONE * 1.19
	var settle := create_tween().set_trans(Tween.TRANS_QUAD)
	settle.tween_property(hud, "scale", Vector2.ONE * 0.93, 0.16)
	settle.tween_property(hud, "scale", Vector2.ONE, 0.20)
	await settle.finished
	if is_instance_valid(elf):
		create_tween().tween_property(elf, "modulate:a", 0.0, 0.24)
	await slide_bars(false).finished
	display.scroll.show()
	clear_magic()
	elf.queue_free()
	lock_area(shown_area, false)
	shown_area = null
	stage = Stage.READY

func fly_gift(progress: float) -> void:
	gift.position = CENTER.bezier_interpolate(Vector2(143, 48), Vector2(57, 55), DOCK_CENTER, progress)
	gift.scale = Vector2.ONE * lerpf(1.8, 0.58, progress)
	shine = lerpf(1.0, 0.25, progress)
	if trail_origin.distance_squared_to(gift.position) >= 38.0:
		for i in 3:
			var offset := Vector2(sparkle_random.randf_range(-6, 8), sparkle_random.randf_range(-8, 8))
			add_gift_dust(trail_origin + offset, Vector2(7, -9), sparkle_clock,
				sparkle_random.randf_range(0.24, 0.51), 1 if i == 0 else 2)
		trail_origin = gift.position

func prepare_gift_dust() -> void:
	sparkle_random.seed = 42020
	flight_started = false
	gift_dust.clear()
	# Stagger lopsided groups just outside the body and runners.
	var clusters := [Vector2(-28, -1), Vector2(27, -10), Vector2(14, 17), Vector2(-4, -26)]
	for group in clusters.size():
		for i in 10:
			var offset := Vector2(sparkle_random.randf_range(-10, 10), sparkle_random.randf_range(-7, 7))
			var origin: Vector2 = CENTER + clusters[group] + offset
			var drift := (origin - CENTER).normalized() * sparkle_random.randf_range(4, 17)
			drift.y -= sparkle_random.randf_range(6, 17)
			var delay := group * 0.09 + sparkle_random.randf_range(0.02, 0.35)
			add_gift_dust(origin, drift, delay, sparkle_random.randf_range(0.4, 0.86),
				0 if i < 2 else 1 if i < 5 else 2)

func add_gift_dust(origin: Vector2, drift: Vector2, start: float, life: float, row: int) -> void:
	gift_dust.append({"origin": origin, "drift": drift, "start": start, "life": life, "row": row})

func draw_gift_magic() -> void:
	if stage == Stage.GIFT:
		var size := GIFT_GLOW.get_size() * (0.62 if flight_started else lerpf(0.6, 1.0, minf(sparkle_clock * 3.0, 1.0)))
		draw_texture_rect(GIFT_GLOW, Rect2((gift.position - size / 2.0).round(), size.round()),
			false, Color(1.0, 1.0, 1.0, shine))
	for particle in gift_dust:
		var elapsed := sparkle_clock - float(particle.start)
		var phase := elapsed / float(particle.life)
		if phase < 0.0 or phase >= 1.0:
			continue
		var point: Vector2 = particle.origin + particle.drift * elapsed
		point.x += sin(elapsed * 9.0 + point.y) * 1.6
		var frame := mini(4, int(phase * 5.0))
		var opacity := smoothstep(0.0, 0.14, phase) * (1.0 - smoothstep(0.52, 1.0, phase))
		draw_texture_rect_region(SPARKLES, Rect2(point.round() - Vector2(4, 4), Vector2(9, 9)),
			Rect2(frame * 9, int(particle.row) * 9, 9, 9), Color(1.0, 1.0, 1.0, opacity))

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
	if stage == Stage.GIFT or not gift_dust.is_empty():
		draw_gift_magic()
	if stage != Stage.TRAVEL or shine <= 0.0:
		return
	var radius := 20.0 + 12.0 * sin(minf(sparkle_clock, 1.0) * PI)
	for rim in [0.7, 0.92, 1.16]:
		draw_circle(gift.position, radius * float(rim), Color(0.94, 0.76, 0.48, 0.044))
	for i in 3:
		var start := sparkle_clock * 3.2 + i * TAU / 3.0
		draw_arc(gift.position + Vector2(0, i - 1), radius + i,
			start, start + PI * 0.40, 14, Color(0.96, 0.83, 0.52, 0.48 * shine), 1.0)
	for i in 16:
		var age := fposmod(sparkle_clock * 1.35 + i * 0.17, 1.0)
		var orbit := Vector2.from_angle(i * 2.4 + age * 1.8) * (12.0 + 32.0 * age)
		var point := (gift.position + orbit).round()
		var tint := Color(1.0, 0.86, 0.56, sin(age * PI) * 0.92 * shine)
		draw_rect(Rect2(point, Vector2.ONE), tint)
		if i % 3 == 0:
			draw_rect(Rect2(point - Vector2(2, 0), Vector2(5, 1)), Color(tint, tint.a * 0.65))
			draw_rect(Rect2(point - Vector2(0, 2), Vector2(1, 5)), Color(tint, tint.a * 0.65))
