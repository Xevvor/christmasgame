extends "res://scripts/winter_actor.gd"

var display_name := ""
var lines: Array[String] = []
var route: Array[Vector2] = []
var talking := false
var next_stop := 0
var wait_time := 0.6

func _physics_process(delta: float) -> void:
	if talking or route.is_empty():
		velocity = Vector2.ZERO
		animate(velocity)
		return
	if wait_time > 0.0:
		wait_time -= delta
		return
	var target := route[next_stop]
	if position.distance_to(target) < 2.0:
		next_stop = (next_stop + 1) % route.size()
		wait_time = 1.15
		velocity = Vector2.ZERO
		animate(velocity)
		return
	velocity = position.direction_to(target) * 29.0
	move_and_slide()
	animate(velocity if get_real_velocity().length() > 2.0 else Vector2.ZERO)

func face(point: Vector2) -> void:
	animate(position.direction_to(point))
	animate(Vector2.ZERO)

