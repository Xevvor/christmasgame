extends Node

@onready var viewport: SubViewport = $WorldDisplay/WorldViewport
@onready var area: Node2D = $WorldDisplay/WorldViewport/WinterCrossing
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
	fade.z_index = 32
	$DialogueOverlay.add_child(fade)

func travel(destination: String, entrance: StringName) -> void:
	if changing:
		return
	var scene := load(destination) as PackedScene
	if scene == null:
		return
	changing = true
	area.prepare_departure()
	await create_tween().tween_property(fade, "modulate:a", 1.0, 0.18).finished
	var old := area
	area = scene.instantiate()
	area.entrance = entrance
	area.incoming_player = old.player
	area.transitioning = true
	viewport.add_child(area)
	area.travel_requested.connect(travel)
	old.queue_free()
	await create_tween().tween_property(fade, "modulate:a", 0.0, 0.20).finished
	area.transitioning = false
	area.player.input_locked = false
	changing = false
