extends Node2D
## Pixel engravings shared by the stones and the shrine frieze.

enum Rune { MOON, FIR, STAR }
const PATTERNS := [
	["..###..", ".##....", "##.....", "##.....", "##...#.", ".#####.", "..###.."],
	["...#...", "..###..", ".#####.", "..###..", ".#####.", "#######", "...#..."],
	["...#...", "...#...", "..###..", "#######", "..###..", "...#...", "...#..."],
]
const INSET := Color("#192d44")
const STONE := Color("#b7c8ce")
const LIT := Color("#ffe4a3")
const ERROR := Color("#e9a29b")

var runes: Array[int] = []
var engraving_positions: Array[Vector2] = []
var lit := 0
var feedback := 0.0
var fault := false
var ambient_time := 0.0

func _process(delta: float) -> void:
	if runes.size() > 1:
		ambient_time += delta
		queue_redraw()
	if feedback > 0.0:
		feedback = move_toward(feedback, 0.0, delta)
		queue_redraw()

func show_progress(count: int) -> void:
	lit = count
	queue_redraw()

func flash(wrong: bool) -> void:
	fault = wrong
	feedback = 0.65
	queue_redraw()

func _draw() -> void:
	if runes.size() > 1:
		draw_shrine_motes()
	for i in runes.size():
		var point := engraving_positions[i]
		var color := LIT if i < lit else STONE
		if fault:
			color = color.lerp(ERROR, feedback / 0.65)
		draw_rune(runes[i], point, color)
		if i + 1 < runes.size():
			var arrow := (point + engraving_positions[i + 1]) * 0.5
			arrow = arrow.round()
			draw_rect(Rect2(arrow - Vector2(3, 0), Vector2(6, 1)), color)
			draw_rect(Rect2(arrow + Vector2(1, -1), Vector2(1, 3)), color)
			draw_rect(Rect2(arrow + Vector2(0, -2), Vector2.ONE), color)
			draw_rect(Rect2(arrow + Vector2(0, 2), Vector2.ONE), color)
	if not fault and lit > 0 and feedback > 0.0:
		var shine := Color(1.0, 0.86, 0.57, feedback * 0.6)
		var point := engraving_positions[lit - 1]
		draw_rect(Rect2(point - Vector2(6, 5), Vector2.ONE), shine)
		draw_rect(Rect2(point + Vector2(6, -7), Vector2.ONE), shine)

func draw_shrine_motes() -> void:
	for i in 8:
		var phase := fposmod(ambient_time * 0.24 + i * 0.137, 1.0)
		var x := roundf(cos(i * 2.4 + phase * 1.8) * (27.0 + i * 4.0))
		var y := roundf(12.0 - phase * (18.0 + (i % 3) * 6.0))
		var color := Color("#ffe4a3") if lit == runes.size() else Color("#a2e8d4")
		color.a = sin(PI * phase) * (0.72 if lit == runes.size() else 0.54)
		draw_rect(Rect2(Vector2(x, y), Vector2.ONE), color)
		if lit == runes.size() and i % 3 == 0:
			color.a *= 0.5
			draw_rect(Rect2(Vector2(x - 1, y), Vector2(3, 1)), color)
			draw_rect(Rect2(Vector2(x, y - 1), Vector2(1, 3)), color)

func draw_rune(rune: int, center: Vector2, color: Color) -> void:
	var pattern: Array = PATTERNS[rune]
	for y in pattern.size():
		for x in pattern[y].length():
			if pattern[y][x] == "#":
				var pixel := center + Vector2(x - 3, y - 3)
				draw_rect(Rect2(pixel + Vector2(0, 1), Vector2.ONE), INSET)
				draw_rect(Rect2(pixel, Vector2.ONE), color)
