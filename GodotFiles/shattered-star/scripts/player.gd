extends "res://scripts/winter_actor.gd"

@export var speed := 76.0
const DeepSnow := preload("res://scripts/deep_snow.gd")
var input_locked := false
var snowdrifts: Array[Node2D] = []
var terrain_factor := 1.0

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	terrain_factor = 1.0
	for drift in snowdrifts:
		if is_instance_valid(drift) and drift.contains(global_position):
			terrain_factor = DeepSnow.SPEED_FACTOR
			break
	velocity = Vector2.ZERO if input_locked else direction * speed * terrain_factor
	move_and_slide()
	var motion := get_position_delta()
	sprite.speed_scale = terrain_factor if motion.length_squared() > 0.025 else 1.0
	animate(motion if motion.length_squared() > 0.025 else Vector2.ZERO)

func face_speaker(point: Vector2) -> void:
	if not Input.get_vector("move_left", "move_right", "move_up", "move_down").is_zero_approx():
		return
	update_facing(global_position.direction_to(point))
	animate(Vector2.ZERO)

