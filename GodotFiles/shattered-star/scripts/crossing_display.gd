extends Node

const ShardProgress := preload("res://scripts/shard_progress.gd")
const ProgressStore := preload("res://scripts/progress_store.gd")
const SleighTravel := preload("res://scripts/sleigh_travel.gd")
const ShardJournal := preload("res://scripts/shard_journal.gd")
const AreaScroll := preload("res://scripts/area_scroll.gd")
const Text := preload("res://scripts/ui_type.gd")

@onready var viewport: SubViewport = $WorldDisplay/WorldViewport
@onready var area: Node2D = $WorldDisplay/WorldViewport/LanternTown
var shards := ShardProgress.new()
var save_path := ProgressStore.SAVE_PATH
var sleigh := SleighTravel.new()
var journal := ShardJournal.new()
var journal_previous_lock := false
var scroll := AreaScroll.new()
var fade := ColorRect.new()
var changing := false
var reset_deadline := 0
var reset_notice: Label
var reset_timer: Timer

func _enter_tree() -> void:
	shards = ProgressStore.load_progress(save_path, shards)
	$WorldDisplay/WorldViewport/LanternTown.shards = shards
	$WorldDisplay/WorldViewport.set_meta(&"dialogue_overlay", $DialogueOverlay)

func _ready() -> void:
	get_window().size_changed.connect(update_fullscreen_scale, CONNECT_DEFERRED)
	update_fullscreen_scale()
	area.travel_requested.connect(travel)
	fade.size = Vector2(384, 216)
	fade.color = Color("#181626")
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$WorldFade.add_child(fade)
	scroll.name = "AreaScroll"
	scroll.position = Vector2(192, 3)
	$DialogueOverlay.add_child(scroll)
	scroll.set_area_title(area.area_title)

	journal.progress = shards
	journal.name = "ShardJournal"
	$DialogueOverlay.add_child(journal)
	journal.attach_notice($DialogueOverlay)

	sleigh.name = "MagicSleigh"
	sleigh.display = self
	sleigh.unlocked = shards.sleigh_unlocked()
	$DialogueOverlay.add_child(sleigh)
	shards.collected.connect(save_shards)
	shards.collected.connect(sleigh.on_collection)

func save_shards(_id: int) -> void:
	var result := ProgressStore.save_progress(save_path, shards)
	if result != OK:
		push_warning("Could not save shard progress: " + error_string(result))

func update_fullscreen_scale() -> void:
	var window := get_window()
	# Fit the complete frame on displays such as 720p that need a fractional step.
	var fullscreen := window.mode == Window.MODE_FULLSCREEN or window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL if fullscreen else Window.CONTENT_SCALE_STRETCH_INTEGER

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.physical_keycode == KEY_R and event.alt_pressed:
		get_viewport().set_input_as_handled()
		if OS.is_debug_build() and event.pressed and not event.echo and not changing:
			request_test_reset()
		return
	if changing:
		return
	if sleigh.handle_input(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_echo() or sleigh.blocks_area():
		return
	var toggle := event.is_action_pressed("star_progress")
	if journal.visible and (toggle or event.is_action_pressed("ui_cancel")):
		journal.hide()
		area.journal_open = false
		area.player.input_locked = journal_previous_lock
		get_viewport().set_input_as_handled()
	elif toggle and not area.sign_reader.visible:
		journal_previous_lock = area.player.input_locked
		area.journal_open = true
		area.player.input_locked = true
		journal.open()
		get_viewport().set_input_as_handled()

func request_test_reset() -> void:
	var now := Time.get_ticks_msec()
	if reset_deadline <= now:
		reset_deadline = now + 2000
		show_reset_notice("Bandymas · dar kartą Alt + R per 2 sek. išvalys pažangą.")
		return
	reset_deadline = 0
	var scene := load(scene_file_path) as PackedScene
	if scene == null:
		show_reset_notice("Nepavyko paleisti žaidimo iš naujo.")
		return
	var result := ProgressStore.save_progress(save_path, ShardProgress.new())
	if result != OK:
		show_reset_notice("Nepavyko išvalyti pažangos.")
		push_warning("Could not reset shard progress: " + error_string(result))
		return
	changing = true
	restart_after_reset.call_deferred(scene)

func show_reset_notice(message: String) -> void:
	if reset_notice == null:
		reset_notice = Label.new()
		reset_notice.add_theme_font_override("font", Text.FONT)
		reset_notice.add_theme_font_size_override("font_size", 9)
		reset_notice.add_theme_color_override("font_color", Color("#fff0cf"))
		reset_notice.add_theme_color_override("font_outline_color", Color("#271b2a"))
		reset_notice.add_theme_constant_override("outline_size", 4)
		reset_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		reset_notice.size.x = 384
		reset_notice.position.y = 185
		reset_notice.z_index = 20
		reset_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$DialogueOverlay.add_child(reset_notice)
		reset_timer = Timer.new()
		reset_timer.one_shot = true
		reset_timer.timeout.connect(reset_notice.hide)
		add_child(reset_timer)
	reset_notice.text = message
	reset_notice.show()
	reset_timer.start(2.0)

func restart_after_reset(scene: PackedScene) -> void:
	var replacement := scene.instantiate()
	replacement.save_path = save_path
	var tree := get_tree()
	var parent := get_parent()
	var was_current := tree.current_scene == self
	parent.remove_child(self)
	parent.add_child(replacement)
	if was_current:
		tree.current_scene = replacement
	queue_free()


func travel(destination: String, entrance: StringName, magical := false) -> void:
	if changing or journal.visible or (sleigh.blocks_area() and not magical):
		return
	var scene := load(destination) as PackedScene
	if scene == null:
		return
	changing = true
	area.prepare_departure()
	scroll.close_for_travel()
	await create_tween().tween_property(fade, "modulate:a", 1.0, 0.52 if magical else 0.18).finished
	var old := area
	area = scene.instantiate()
	area.entrance = entrance
	area.shards = shards
	area.incoming_player = old.player
	area.transitioning = true
	viewport.add_child(area)
	area.travel_requested.connect(travel)
	old.queue_free()
	scroll.arrive(area.area_title)
	if magical:
		sleigh.show_travel_arrival()
	await create_tween().tween_property(fade, "modulate:a", 0.0, 0.55 if magical else 0.20).finished
	area.transitioning = false
	area.player.input_locked = false
	changing = false
