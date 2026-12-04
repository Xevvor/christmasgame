extends Node2D
## Low, sparse glimmers mark the edge of the clearing and the approach.

const MIST := preload("res://art/cartoon/enchanted-forest/ground-mist.png")
const MIST_BANKS := [Vector2(12,151), Vector2(157,274), Vector2(293,92),
	Vector2(452,253), Vector2(317,299), Vector2(456,103)]
const ANCHORS := [Vector2(70, 230), Vector2(140, 191), Vector2(206, 154),
	Vector2(268, 152), Vector2(307, 182), Vector2(320, 238),
	Vector2(400, 249), Vector2(453, 233), Vector2(483, 155), Vector2(452, 126)]
var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	for i in MIST_BANKS.size():
		var origin: Vector2 = MIST_BANKS[i]
		var drift := Vector2(sin(time * (0.18 + i * 0.014) + i) * 15.0,
			sin(time * 0.13 + i * 1.8) * 3.0).round()
		draw_texture(MIST, origin + drift, Color(1, 1, 1, 0.77 + sin(time * 0.35 + i) * 0.18))
	for i in ANCHORS.size():
		var life := fposmod(time / (5.0 + i % 4) + i * 0.31, 1.0)
		var pulse := pow(sin(life * PI), 2.0)
		var offset := Vector2(sin(life * TAU + i) * 7.0, -life * 12.0)
		var point: Vector2 = (ANCHORS[i] + offset).round()
		draw_rect(Rect2(point - Vector2.ONE, Vector2(3, 3)), Color(0.39, 0.78, 0.72, pulse * 0.18))
		draw_rect(Rect2(point, Vector2.ONE), Color(0.64, 0.93, 0.81, pulse * 0.75))
