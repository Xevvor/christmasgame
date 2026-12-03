extends Node

const ShardProgress := preload("res://scripts/shard_progress.gd")
const ShardJournal := preload("res://scripts/shard_journal.gd")
const AreaScroll := preload("res://scripts/area_scroll.gd")

@onready var viewport: SubViewport = $WorldDisplay/WorldViewport
@onready var area: Node2D = $WorldDisplay/WorldViewport/LanternTown
var shards := ShardProgress.new()
var journal := ShardJournal.new()
var journal_previous_lock := false
var scroll := AreaScroll.new()
var fade := ColorRect.new()
var changing := false

func _enter_tree() -> void:
	$WorldDisplay/WorldViewport/LanternTown.shards = shards
	$WorldDisplay/WorldViewport.set_meta(&"dialogue_overlay", $DialogueOverlay)

func _ready() -> void:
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

func _input(event: InputEvent) -> void:
	if changing or event.is_echo():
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
		journal.show()
		get_viewport().set_input_as_handled()


func travel(destination: String, entrance: StringName) -> void:
	if changing or journal.visible:
		return
	var scene := load(destination) as PackedScene
	if scene == null:
		return
	changing = true
	area.prepare_departure()
	scroll.play_rustle(false)
	var departure := create_tween().set_parallel()
	departure.tween_property(fade, "modulate:a", 1.0, 0.18)
	departure.tween_property(scroll, "openness", 0.0, 0.17).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await departure.finished
	var old := area
	area = scene.instantiate()
	area.entrance = entrance
	area.shards = shards
	area.incoming_player = old.player
	area.transitioning = true
	viewport.add_child(area)
	area.travel_requested.connect(travel)
	old.queue_free()
	scroll.set_area_title(area.area_title)
	scroll.play_rustle(true)
	var arrival := create_tween().set_parallel()
	arrival.tween_property(fade, "modulate:a", 0.0, 0.20)
	arrival.tween_property(scroll, "openness", 1.0, 0.19).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await arrival.finished
	area.transitioning = false
	area.player.input_locked = false
	changing = false
