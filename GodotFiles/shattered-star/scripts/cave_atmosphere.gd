extends Node2D
## Drops and crystal glints are painted beneath actors and hazard markings.

const WET_EDGES := [Vector2(571, 279), Vector2(454, 293), Vector2(176, 250),
	Vector2(114, 180), Vector2(275, 108), Vector2(419, 130)]
const CRYSTALS := [Vector2(594, 214), Vector2(309, 212), Vector2(151, 122),
	Vector2(307, 74), Vector2(473, 298)]

var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	for i in WET_EDGES.size():
		var base: Vector2 = WET_EDGES[i]
		var phase := fposmod(time + i * 1.53, 4.0 + i * 0.59)
		if phase < 0.35:
			var drop := base - Vector2(0, roundf(11.0 * (1.0 - pow(phase / 0.35, 2.0))))
			draw_rect(Rect2(drop, Vector2(1, 2)), Color("#a6c8d784"))
		elif phase < 0.85:
			var spread := (phase - 0.35) * 2.0
			var shine := Color(0.65, 0.78, 0.84, 0.35 * (1.0 - spread))
			draw_line(base - Vector2(roundf(4 * spread), 0), base + Vector2(roundf(4 * spread), 0), shine)
	for i in CRYSTALS.size():
		var moment := fposmod(time + i * 1.7, 7.3)
		if moment < 0.52:
			var tint := Color(0.79, 0.94, 1.0, sin(moment / 0.52 * PI) * 0.55)
			draw_rect(Rect2(CRYSTALS[i], Vector2.ONE), tint)

	# The only warm-green reflections come from the forest opening.
	for i in 5:
		var life := fposmod(time * 0.32 + i * 0.22, 1.0)
		var point := Vector2(525 - 51 * life, 104 + sin(i * 2.2 + life * 4.5) * 5).round()
		draw_rect(Rect2(point, Vector2.ONE), Color(0.67, 0.93, 0.83, sin(life * PI) * 0.68))
