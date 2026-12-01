extends Node2D

const FLAKES := 36
var elapsed := 0.0

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	var size := get_viewport_rect().size
	for i in range(FLAKES):
		var x := fposmod(i * 83.0 + elapsed * (4.4 + (i % 3)) + 3.0 * sin(elapsed + i), size.x)
		var y := fposmod(i * 61.0 + elapsed * (9.0 + (i % 5)), size.y)
		var color := Color(0.99, 0.97, 0.90, 0.57 if i % 4 == 0 else 0.32)
		draw_rect(Rect2(Vector2(floorf(x), floorf(y)), Vector2.ONE), color)

