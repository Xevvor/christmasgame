extends Node

const AreaPlaque := preload("res://scripts/area_plaque.gd")

@onready var viewport: SubViewport = $WorldDisplay/WorldViewport
@onready var area: Node2D = $WorldDisplay/WorldViewport/WinterCrossing
var plaque := AreaPlaque.new()
var fade := ColorRect.new()
var changing := false

func _enter_tree() -> void:
	$WorldDisplay/WorldViewport.set_meta(&"dialogue_overlay", $DialogueOverlay)

func _ready() -> void:
	area.travel_requested.connect(travel)
	fade.size = Vector2(384, 216)
	fade.color = Color("#181626")
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$WorldFade.add_child(fade)
	plaque.name = "AreaPlaque"
	plaque.position = Vector2((384 - AreaPlaque.WIDTH) / 2.0, 3)
	$DialogueOverlay.add_child(plaque)
	plaque.caption.text = area.area_title

func travel(destination: String, entrance: StringName) -> void:
	if changing:
		return
	var scene := load(destination) as PackedScene
	if scene == null:
		return
	changing = true
	area.prepare_departure()
	var departure := create_tween().set_parallel()
	departure.tween_property(fade, "modulate:a", 1.0, 0.18)
	departure.tween_property(plaque.caption, "modulate:a", 0.0, 0.15)
	await departure.finished
	var old := area
	area = scene.instantiate()
	area.entrance = entrance
	area.incoming_player = old.player
	area.transitioning = true
	viewport.add_child(area)
	area.travel_requested.connect(travel)
	old.queue_free()
	plaque.caption.text = area.area_title
	var arrival := create_tween().set_parallel()
	arrival.tween_property(fade, "modulate:a", 0.0, 0.20)
	arrival.tween_property(plaque.caption, "modulate:a", 1.0, 0.18)
	await arrival.finished
	area.transitioning = false
	area.player.input_locked = false
	changing = false
