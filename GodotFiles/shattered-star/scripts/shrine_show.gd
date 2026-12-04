extends Node2D
## Presentation of the existing shrine reward. Gameplay owns the shard.

signal shard_revealed
signal finished

const ACTIVATE := preload("res://art/audio/shrine-activate.wav")
const AWAKEN := preload("res://art/audio/shrine-awaken.wav")
const DESCEND := preload("res://art/audio/shrine-descend.wav")
const IMPACT := preload("res://art/audio/shrine-impact.wav")
const REVEAL := preload("res://art/audio/shrine-reveal.wav")
const AWAKEN_AT := 0.8
const DESCEND_AT := 2.0
const IMPACT_AT := 5.55
const REVEAL_AT := 6.25
const END_AT := 7.35

var pedestal: Sprite2D
var frieze: Node2D
var camera: Camera2D
var anchor := Vector2.ZERO
var elapsed := 0.0
var active := false
var stone_audio := AudioStreamPlayer.new()
var debris_clock := 0.0
var dust: Array[Dictionary] = []
var random := RandomNumberGenerator.new()

func _ready() -> void:
	stone_audio.bus = &"Shrine"
	add_child(stone_audio)
	set_process(false)

func start() -> void:
	random.seed = 73817
	active = true
	play(ACTIVATE, -2.0)
	set_process(true)

func play(stream: AudioStream, volume: float) -> void:
	stone_audio.stream = stream
	stone_audio.volume_db = volume
	stone_audio.play()

func _process(delta: float) -> void:
	var previous := elapsed
	elapsed += delta
	if active:
		advance(previous)
		if elapsed < IMPACT_AT and elapsed >= AWAKEN_AT:
			debris_clock -= delta
			if debris_clock <= 0.0:
				debris_clock = 0.20 if elapsed >= DESCEND_AT else 0.29
				scatter(5 if elapsed >= DESCEND_AT else 3, false)
	for i in range(dust.size() - 1, -1, -1):
		dust[i].age += delta
		if dust[i].age >= dust[i].life:
			dust.remove_at(i)
	queue_redraw()
	if not active and dust.is_empty():
		set_process(false)

func advance(previous: float) -> void:
	if previous < AWAKEN_AT and elapsed >= AWAKEN_AT:
		play(AWAKEN, 0.0)
	if previous < DESCEND_AT and elapsed >= DESCEND_AT:
		play(DESCEND, -3.0)
	if previous < IMPACT_AT and elapsed >= IMPACT_AT:
		pedestal.hide()
		play(IMPACT, 0.0)
		scatter(22, false)
	if previous < REVEAL_AT and elapsed >= REVEAL_AT:
		play(REVEAL, -1.0)
		scatter(26, true)
		shard_revealed.emit()

	var progress := clampf((elapsed - DESCEND_AT) / (IMPACT_AT - DESCEND_AT), 0.0, 1.0)
	var shake := smoothstep(AWAKEN_AT, DESCEND_AT, elapsed)
	if elapsed >= IMPACT_AT:
		shake = 1.35 * (1.0 - smoothstep(IMPACT_AT, IMPACT_AT + 0.36, elapsed))
	var tremor := Vector2(sin(elapsed * 46.0), sin(elapsed * 38.0)) * shake
	camera.offset = tremor.round()
	if elapsed < IMPACT_AT:
		var ratio := clampf(smoothstep(0.0, 1.0, progress) + sin(progress * TAU * 2.0)
			* 0.02 * sin(progress * PI), 0.0, 1.0)
		var art := pedestal.texture.get_size()
		var depth := floorf(art.y * ratio)
		pedestal.position = anchor + Vector2(roundf(tremor.x), depth)
		if depth > 0:
			pedestal.region_enabled = true
			pedestal.region_rect = Rect2(0, 0, art.x, maxf(1, art.y - depth))
		frieze.visible = depth <= 21.0
		frieze.caption_visible = depth <= 13.0
	if elapsed >= END_AT:
		active = false
		camera.offset = Vector2.ZERO
		finished.emit()

func cancel_camera() -> void:
	if is_instance_valid(camera):
		camera.offset = Vector2.ZERO

func scatter(count: int, golden: bool) -> void:
	for i in count:
		var x := random.randf_range(-37.0, 37.0)
		var age := random.randf_range(0.0, 0.10)
		var is_chip := not golden and i % 4 == 0
		dust.append({
			"origin": Vector2(x, -random.randf_range(4.0, 14.0) if is_chip else -1.0),
			"velocity": Vector2(signf(x) * random.randf_range(5.0, 21.0),
				-random.randf_range(15.0, 36.0) if golden else -random.randf_range(3.0, 15.0)),
			"age": age, "life": random.randf_range(0.52, 1.04),
			"chip": is_chip, "gold": golden,
		})

func _draw() -> void:
	if elapsed < AWAKEN_AT and active:
		var progress := elapsed / AWAKEN_AT
		var tint := Color(0.76, 0.97, 0.89, sin(progress * PI) * 0.86)
		draw_arc(Vector2(0, 1), 16.0 + 39.0 * progress, 0.0, TAU, 28, tint, 1.0, false)
		draw_arc(Vector2(0, 1), 10.0 + 36.0 * progress, 0.0, TAU, 28, Color(tint, tint.a * 0.55), 1.0, false)
	if elapsed >= REVEAL_AT and elapsed < END_AT:
		var age := (elapsed - REVEAL_AT) / (END_AT - REVEAL_AT)
		var tint := Color(1.0, 0.81, 0.43, (1.0 - age) * 0.68)
		draw_arc(Vector2(0, 1), 11 + age * 32, 0, TAU, 24, tint, 1.0, false)
		for i in 4:
			draw_rect(Rect2(-1 + (i - 2) * 6, -33 + i % 3 * 4, 1, 21),
				Color(tint, tint.a * 0.4))
	for mote in dust:
		var age: float = mote.age
		var fraction: float = age / mote.life
		var point: Vector2 = mote.origin + mote.velocity * age
		if mote.chip:
			point.y += 52.0 * age * age
			point.y = minf(point.y, 4)
		point = point.round()
		var alpha := (1.0 - fraction) * minf(fraction * 12.0, 1.0)
		if mote.gold:
			var gold := Color(1.0, 0.83, 0.49, alpha)
			draw_rect(Rect2(point, Vector2.ONE), gold)
			draw_rect(Rect2(point - Vector2(1, 0), Vector2(3, 1)), Color(gold, alpha * 0.52))
		elif mote.chip:
			draw_rect(Rect2(point, Vector2(2, 2)), Color(0.51, 0.55, 0.66, alpha))
		else:
			var w := roundf(5.0 + fraction * 12.0)
			draw_rect(Rect2(point - Vector2(w * 0.5, 0).round(), Vector2(w, 3)),
				Color(0.68, 0.69, 0.75, alpha * 0.78))
			draw_rect(Rect2(point - Vector2(2, 2), Vector2(5, 2)),
				Color(0.79, 0.82, 0.83, alpha * 0.69))
