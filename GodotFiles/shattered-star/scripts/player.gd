extends "res://scripts/winter_actor.gd"

@export var speed := 76.0
var in_dialogue := false

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = Vector2.ZERO if in_dialogue else direction * speed
	move_and_slide()
	var moving := get_position_delta().length_squared() > 0.025
	if not in_dialogue:
		update_facing(direction)
	animate(direction if moving else Vector2.ZERO)

