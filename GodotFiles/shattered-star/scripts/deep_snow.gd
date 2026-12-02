extends Node2D

const SPEED_FACTOR := 0.5

var radius := Vector2i(30, 17)
var widths: PackedInt32Array = []
var centers: PackedInt32Array = []

func _ready() -> void:
	z_index = -1
	for y in range(-radius.y, radius.y):
		var height := (y + 0.5) / radius.y
		var edge := sqrt(1.0 - height * height)
		widths.append(maxi(1, floori(radius.x * edge * (0.95 - height * 0.12))))
		centers.append(roundi(-5.0 * height + 3.0 * sin(height * 2.8)))
	queue_redraw()

func contains(point: Vector2) -> bool:
	var local := to_local(point)
	var row := floori(local.y) + radius.y
	return row >= 0 and row < widths.size() and absf(local.x - centers[row]) < widths[row]

func _draw() -> void:
	for row in range(widths.size()):
		var y := row - radius.y
		var width := widths[row]
		var left := centers[row] - width
		draw_rect(Rect2(left, y, width * 2, 1), Color("#aaaed4"))
		if row < widths.size() - 3 and width > 3:
			draw_rect(Rect2(left + 1, y, width * 2 - 3, 1), Color("#d0d9ef"))
		var cap := radius.y - row
		var shoulder := width - 4 + cap * 2
		if shoulder > 3 and width > 3:
			draw_rect(Rect2(left + 1, y, mini(shoulder, width * 2 - 3), 1), Color("#edf2ff"))
		if width > radius.x * 0.55 and y == floori(-radius.y * 0.5):
			draw_rect(Rect2(left + 5, y, floorf(width * 0.88), 1), Color("#fbf5eb"))
		if width > 14 and y in [2, 4, 7]:
			draw_rect(Rect2(floorf(centers[row] - width * 0.24 + y), y, floorf(width * 0.6), 1), Color("#bcc7e5"))
