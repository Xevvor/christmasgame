extends Node2D
## Short, uneven ribbons of snow anchored to the traveler's feet.

const GOLD := preload("res://art/cartoon/sleigh-sparkles.png")
const SNOW := preload("res://art/cartoon/sleigh-snow.png")
const CELL := Vector2(9, 9)

var viewport: SubViewport
var traveler: Node2D
var fade: ColorRect
var arriving := false
var elapsed := 0.0
var flakes: Array[Vector4] = []

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)

func play(actor: Node2D, arrival: bool) -> void:
	traveler = actor
	arriving = arrival
	elapsed = 0.0
	flakes.clear()
	var random := RandomNumberGenerator.new()
	random.seed = 721 if arrival else 921
	# Two short gusts with uneven spacing leave gaps through which the traveler reads.
	for i in (27 if arrival else 42):
		var second_gust := i % 3 == 0
		var onset := random.randf_range(0.0, 0.21) + (0.13 if second_gust else 0.0)
		var heading := random.randf_range(-0.45, 0.6) + (2.65 if second_gust else 0.0)
		var radius := random.randf_range(12.0, 24.0)
		var life := random.randf_range(0.24, 0.53)
		flakes.append(Vector4(onset, heading, radius, life))
	set_process(true)

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()
	if elapsed >= 0.9:
		set_process(false)

func _draw() -> void:
	if not is_instance_valid(traveler):
		return
	var visibility := 1.0 - fade.modulate.a
	if visibility <= 0.0:
		return
	var feet := viewport.get_canvas_transform() * traveler.global_position
	for i in flakes.size():
		var flake := flakes[i]
		var phase := (elapsed - flake.x) / flake.w
		if phase <= 0.0 or phase >= 1.0:
			continue
		var angle := flake.y + phase * (2.5 + float(i % 5) * 0.27)
		var radius := flake.z + phase * (18.0 if arriving else -5.0)
		var lift := phase * (11.0 + float(i % 9) * 2.4)
		var drift := Vector2.from_angle(angle) * radius
		var position_on_ribbon := feet + Vector2(drift.x + phase * 7.0,
			drift.y * 0.31 - lift - (11.0 if arriving else 1.0))
		var opacity := smoothstep(0.0, 0.13, phase) * (1.0 - smoothstep(0.46, 1.0, phase))
		# Far-side flakes stay soft as they pass the silhouette.
		opacity *= 0.59 if drift.y < 0.0 else 1.0
		var frame := mini(4, int(phase * 5.0))
		var row := 0 if i % 9 == 0 else 1 if i % 3 == 0 else 2
		var atlas := GOLD if i % 4 == 0 else SNOW
		draw_texture_rect_region(atlas, Rect2(position_on_ribbon.round() - Vector2(4, 4), CELL),
			Rect2(Vector2(frame, row) * CELL, CELL), Color(1.0, 1.0, 1.0, opacity * visibility))
