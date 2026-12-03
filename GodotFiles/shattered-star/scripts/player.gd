extends "res://scripts/winter_actor.gd"

@export var speed := 76.0
const DeepSnow := preload("res://scripts/deep_snow.gd")
var input_locked := false
var snowdrifts: Array[Node2D] = []
var terrain_factor := 1.0
var foot_snow := Node2D.new()
var snow_step := 0.0
var stagger_left := 0.0

func _ready() -> void:
	foot_snow.z_index = 1
	foot_snow.hide()
	foot_snow.draw.connect(draw_foot_snow)
	add_child(foot_snow)

func draw_foot_snow() -> void:
	foot_snow.draw_rect(Rect2(-4, 1, 3, 1), Color("#e0e6f8"))
	foot_snow.draw_rect(Rect2(1, 0, 3, 1), Color("#e0e6f8"))
	if snow_step > 0.0:
		var side := -1 if snow_step < 0.5 else 1
		foot_snow.draw_rect(Rect2(side * 5, 1, 1, 1), Color("#f3f0ff"))

func stagger(duration: float) -> void:
	stagger_left = maxf(stagger_left, duration)
	sprite.self_modulate = Color("#b2d8fa")

func clear_stagger() -> void:
	if stagger_left > 0.0:
		stagger_left = 0.0
		sprite.self_modulate = Color.WHITE

func _physics_process(delta: float) -> void:
	if stagger_left > 0.0:
		if delta >= stagger_left:
			clear_stagger()
		else:
			stagger_left -= delta
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	terrain_factor = 1.0
	for drift in snowdrifts:
		if is_instance_valid(drift) and drift.contains(global_position):
			terrain_factor = DeepSnow.SPEED_FACTOR
			break
	velocity = Vector2.ZERO if input_locked or stagger_left > 0.0 else direction * speed * terrain_factor
	move_and_slide()
	var motion := get_position_delta()
	foot_snow.visible = terrain_factor < 1.0
	if foot_snow.visible:
		snow_step = fmod(snow_step + motion.length() * 0.16, 1.0) if motion.length_squared() > 0.025 else 0.0
		foot_snow.queue_redraw()
	sprite.speed_scale = terrain_factor if motion.length_squared() > 0.025 else 1.0
	animate(motion if motion.length_squared() > 0.025 else Vector2.ZERO)

func face_speaker(point: Vector2) -> void:
	if not Input.get_vector("move_left", "move_right", "move_up", "move_down").is_zero_approx():
		return
	update_facing(global_position.direction_to(point))
	animate(Vector2.ZERO)

