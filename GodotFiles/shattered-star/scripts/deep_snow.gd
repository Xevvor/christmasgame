extends Node2D

const SPEED_FACTOR := 0.5

var radius := Vector2i(30, 17)
var widths: PackedInt32Array = []

func _ready() -> void:
	z_index = -1
	for y in range(-radius.y, radius.y):
		var height := (y + 0.5) / radius.y
		var edge := sqrt(1.0 - height * height)
		widths.append(maxi(1, floori(radius.x * edge) - (absi(y) % 4) / 2))
	queue_redraw()

func contains(point: Vector2) -> bool:
	var local := to_local(point)
	var row := floori(local.y) + radius.y
	return row >= 0 and row < widths.size() and local.x >= -widths[row] and local.x < widths[row]

func _draw() -> void:
	for row in range(widths.size()):
		var y := row - radius.y
		var width := widths[row]
		draw_rect(Rect2(-width, y, width * 2, 1), Color("#aaaed4"))
		if row < widths.size() - 3 and width > 3:
			draw_rect(Rect2(1 - width, y, width * 2 - 3, 1),
				Color("#edf2ff") if y <= 0 else Color("#d0d9ef"))
		if width > radius.x * 0.55 and y == -radius.y / 2:
			draw_rect(Rect2(-width + 4, y, width * 1.1, 1), Color("#fbf5eb"))
		if width > 14 and y in [2, 4, 7]:
			draw_rect(Rect2(-width * 0.34 + y, y, width * 0.65, 1), Color("#bcc7e5"))
