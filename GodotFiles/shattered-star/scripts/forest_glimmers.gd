extends Node2D
## Low, sparse glimmers mark the edge of the clearing and the approach.

const ANCHORS := [Vector2(70, 230), Vector2(140, 191), Vector2(206, 154),
	Vector2(268, 152), Vector2(307, 182), Vector2(320, 238),
	Vector2(400, 249), Vector2(453, 233), Vector2(483, 155), Vector2(452, 126)]
var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	for i in ANCHORS.size():
		var life := fposmod(time / (5.0 + i % 4) + i * 0.31, 1.0)
		var pulse := pow(sin(life * PI), 2.0)
		var offset := Vector2(sin(life * TAU + i) * 7.0, -life * 12.0)
		var point: Vector2 = (ANCHORS[i] + offset).round()
		draw_rect(Rect2(point - Vector2.ONE, Vector2(3, 3)), Color(0.39, 0.78, 0.72, pulse * 0.18))
		draw_rect(Rect2(point, Vector2.ONE), Color(0.64, 0.93, 0.81, pulse * 0.75))
