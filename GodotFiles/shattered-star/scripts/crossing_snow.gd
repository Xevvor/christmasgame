extends Node2D

const CELL_SIZE := 128
const LANES := 7
const SWAY := 3.0
const SOFT := Color(0.99, 0.97, 0.90, 0.32)
const BRIGHT := Color(0.99, 0.97, 0.90, 0.57)

var elapsed := 0.0
var woodland := false

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func flake_position(cell: Vector2i, lane: int, time: float) -> Vector2:
	var flake_hash := hash(Vector3i(cell.x, cell.y, lane))
	var start := Vector2(flake_hash % CELL_SIZE, (flake_hash >> 8) % CELL_SIZE)
	var sway := SWAY * sin(time + float((flake_hash >> 16) % 628) * 0.01)
	return Vector2(cell * CELL_SIZE) + start + wind(lane) * time + Vector2(sway, 0.0)

func wind(lane: int) -> Vector2:
	if woodland:
		return Vector2(8.0 + lane, 4.0 + lane % 3)
	return Vector2(4.4 + (lane % 3), 9.0 + (lane % 5))

func _draw() -> void:
	var view_bounds := (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(2.0)
	# Query the grid upstream of the view. Grid cells are stable flake IDs,
	# so entering the query never resets a flake's position or age.
	for lane in range(5 if woodland else LANES):
		var upstream := view_bounds.grow(SWAY + 1.0)
		upstream.position -= wind(lane) * elapsed
		var first := Vector2i((upstream.position / CELL_SIZE).floor())
		var last := Vector2i((upstream.end / CELL_SIZE).floor())
		for y in range(first.y, last.y + 1):
			for x in range(first.x, last.x + 1):
				var cell := Vector2i(x, y)
				var point := flake_position(cell, lane, elapsed).floor()
				if view_bounds.has_point(point):
					var bright := hash(Vector3i(x, y, lane)) % 4 == 0
					draw_rect(Rect2(point, Vector2.ONE), BRIGHT if bright else SOFT)
