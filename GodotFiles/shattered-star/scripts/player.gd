extends "res://scripts/winter_actor.gd"

@export var speed := 76.0
var input_locked := false

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = Vector2.ZERO if input_locked else direction * speed
	move_and_slide()
	var motion := get_position_delta()
	animate(motion if motion.length_squared() > 0.025 else Vector2.ZERO)

func face_speaker(point: Vector2) -> void:
	if not Input.get_vector("move_left", "move_right", "move_up", "move_down").is_zero_approx():
		return
	update_facing(global_position.direction_to(point))
	animate(Vector2.ZERO)

