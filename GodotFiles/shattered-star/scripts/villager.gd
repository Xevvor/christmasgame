extends "res://scripts/winter_actor.gd"

enum State { IDLE, WALKING, BLOCKED, TALKING }

const SPEED := 25.0
const ARRIVAL_DISTANCE := 1.5
const RETRY_DELAY := 0.18
const REROUTE_DELAY := 1.2

var display_name := ""
var voice_pitch := 1.0
var lines: Array[String] = []
var portrait: Texture2D
var expressions: Array[StringName] = []
var branches: Dictionary = {}
var route: Array[Vector2] = []
var state := State.IDLE
var next_stop := 0
var wait_time := 0.6
var blocked_time := 0.0

func _physics_process(delta: float) -> void:
	if state == State.TALKING or route.is_empty():
		return
	wait_time -= delta
	if wait_time > 0.0:
		return
	var offset := route[next_stop] - position
	if offset.length() <= ARRIVAL_DISTANCE:
		next_stop = (next_stop + 1) % route.size()
		stop(State.IDLE, 0.9)
		blocked_time = 0.0
		return

	var motion := offset.limit_length(SPEED * delta)
	# Patrollers yield before moving. Continuous slide/recovery on both
	# actors lets each body move into the other's separation margin.
	if test_move(global_transform, motion, null, safe_margin, true):
		blocked_time += RETRY_DELAY
		if blocked_time >= REROUTE_DELAY:
			try_other_waypoint(delta)
		stop(State.BLOCKED, RETRY_DELAY)
		return

	var previous_position := position
	move_and_collide(motion)
	velocity = motion / delta
	state = State.WALKING
	blocked_time = 0.0
	animate(position - previous_position)

func try_other_waypoint(delta: float) -> void:
	for step in range(1, route.size()):
		var candidate := (next_stop + step) % route.size()
		var offset := route[candidate] - position
		if offset.length() <= ARRIVAL_DISTANCE:
			continue
		# Check the path to the candidate before changing heading.
		if not test_move(global_transform, offset, null, safe_margin, true):
			next_stop = candidate
			break
	blocked_time = maxf(0.0, delta)

func stop(next_state: State, delay: float) -> void:
	state = next_state
	wait_time = delay
	velocity = Vector2.ZERO
	animate(velocity)

func begin_dialogue(point: Vector2) -> void:
	stop(State.TALKING, 0.0)
	face_listener(point)

func face_listener(point: Vector2) -> void:
	update_facing(global_position.direction_to(point))
	animate(Vector2.ZERO)

func end_dialogue() -> void:
	blocked_time = 0.0
	stop(State.IDLE, 0.25)

