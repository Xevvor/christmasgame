extends Node2D
## One-shot ceiling hazard. Re-entering the cave rebuilds the ledges.

signal shaking_started
signal fall_started
signal impacted(hit: bool)

const ART := preload("res://art/cartoon/icicle-cave/hanging-icicle.png")
const WARNING := preload("res://art/audio/icicle-warning.wav")
const SHATTER := preload("res://art/audio/icicle-shatter.wav")
const SHAKE_TIME := 1.0
const FALL_TIME := 0.15
const IMPACT_RADIUS := 19.0
const BURST_TIME := 0.36
const FLECKS: Array[Vector2] = [
	Vector2(-17, -8), Vector2(-11, 6), Vector2(-5, -12), Vector2(4, -15),
	Vector2(9, 7), Vector2(15, -5), Vector2(20, 2),
]

enum Phase { HANGING, SHAKING, FALLING, SHATTERING, SPENT }

var target: CharacterBody2D
var phase := Phase.HANGING
var elapsed := 0.0
var hang_height := 33.0
var trigger_radius := 47.0
var voice := AudioStreamPlayer2D.new()
var mark := Node2D.new()

func _ready() -> void:
	mark.z_index = -1
	mark.draw.connect(draw_impact_mark)
	add_child(mark)
	voice.volume_db = -12.0
	add_child(voice)

func _physics_process(delta: float) -> void:
	elapsed += delta
	match phase:
		Phase.HANGING:
			if is_instance_valid(target) and not target.input_locked and close_to_player(trigger_radius):
				change_phase(Phase.SHAKING)
				play_sound(WARNING)
				shaking_started.emit()
		Phase.SHAKING:
			if elapsed + 0.000001 >= SHAKE_TIME:
				change_phase(Phase.FALLING)
				fall_started.emit()
		Phase.FALLING:
			if elapsed + 0.000001 >= FALL_TIME:
				var hit := close_to_player(IMPACT_RADIUS)
				if hit:
					target.stagger(0.55)
				change_phase(Phase.SHATTERING)
				play_sound(SHATTER)
				impacted.emit(hit)
		Phase.SHATTERING:
			if elapsed >= BURST_TIME:
				change_phase(Phase.SPENT)
				set_physics_process(false)
	queue_redraw()
	mark.queue_redraw()

func close_to_player(distance: float) -> bool:
	return is_instance_valid(target) and target.get_parent() == get_parent() \
		and global_position.distance_squared_to(target.global_position) <= distance * distance

func change_phase(next: Phase) -> void:
	phase = next
	elapsed = 0.0

func play_sound(stream: AudioStream) -> void:
	voice.stream = stream
	voice.play()

func draw_impact_mark() -> void:
	if phase >= Phase.SHATTERING:
		return
	var tint := Color("#212e4d59")
	var urgent := 1.0 if phase == Phase.FALLING else clampf(elapsed / SHAKE_TIME, 0.0, 1.0)
	var rim := Color("#e8f3ffc9").lerp(Color("#ffcf99"), urgent)
	if phase == Phase.HANGING:
		mark.draw_circle(Vector2.ZERO, 5.0, Color("#24375445"))
		return
	mark.draw_circle(Vector2.ZERO, IMPACT_RADIUS, tint)
	mark.draw_arc(Vector2.ZERO, IMPACT_RADIUS, 0.0, TAU, 24, rim, 1.0)
	var inner := Color(rim, 0.28 + urgent * 0.29)
	mark.draw_arc(Vector2.ZERO, lerpf(3.0, IMPACT_RADIUS - 2.0, urgent),
		0.0, TAU, 20, inner, 1.0)

func _draw() -> void:
	var socket := Vector2(0, -hang_height - ART.get_height())
	# A dark ceiling spur runs into the ledge above, with a frost seam on its lip.
	draw_colored_polygon(PackedVector2Array([
		socket + Vector2(-24, -23), socket + Vector2(-11, -25), socket + Vector2(3, -23),
		socket + Vector2(16, -24), socket + Vector2(21, -16), socket + Vector2(18, -8),
		socket + Vector2(10, -5), socket + Vector2(7, 3), socket + Vector2(-4, 4),
		socket + Vector2(-11, 0), socket + Vector2(-15, -8), socket + Vector2(-22, -13),
	]), Color("#2a314c"))
	draw_colored_polygon(PackedVector2Array([
		socket + Vector2(-21, -21), socket + Vector2(-10, -23), socket + Vector2(6, -19),
		socket + Vector2(16, -20), socket + Vector2(19, -15), socket + Vector2(10, -12),
		socket + Vector2(5, -4), socket + Vector2(-4, 1), socket + Vector2(-9, -4),
		socket + Vector2(-13, -11), socket + Vector2(-19, -15),
	]), Color("#515d78"))
	draw_polyline(PackedVector2Array([socket + Vector2(-11, -12), socket + Vector2(-8, -5),
		socket + Vector2(-3, -1), socket + Vector2(5, -2), socket + Vector2(8, -6)]),
		Color("#839bac"), 2.0)
	if phase <= Phase.FALLING:
		var offset := Vector2.ZERO
		if phase == Phase.SHAKING:
			offset.x = roundf(sin(elapsed * 55.0) * (1.0 + elapsed * 3.0))
		elif phase == Phase.FALLING:
			offset.y = roundf(hang_height * pow(minf(elapsed / FALL_TIME, 1.0), 1.7))
		draw_texture(ART, socket + Vector2(-8, 0) + offset)
	elif phase == Phase.SHATTERING:
		var progress := clampf(elapsed / BURST_TIME, 0.0, 1.0)
		var frost := Color(0.78, 0.92, 0.97, 1.0 - progress)
		for index in FLECKS.size():
			var point := (FLECKS[index] * (0.25 + 0.85 * progress)).round()
			draw_rect(Rect2(point, Vector2(2 + index % 2, 1 + index % 2)), frost)
