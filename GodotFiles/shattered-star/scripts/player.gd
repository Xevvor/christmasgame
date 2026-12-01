extends "res://scripts/winter_actor.gd"

@export var speed := 72.0
var in_dialogue := false

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = Vector2.ZERO if in_dialogue else direction * speed
	move_and_slide()
	animate(velocity if get_real_velocity().length() > 2.0 else Vector2.ZERO)

