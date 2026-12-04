extends Node2D
## Pixel engravings shared by the stones and the shrine frieze.

enum Rune { MOON, FIR, STAR }
const PATTERNS := [
	["..###..", ".##....", "##.....", "##.....", "##...#.", ".#####.", "..###.."],
	["...#...", "..###..", ".#####.", "..###..", ".#####.", "#######", "...#..."],
	["...#...", "...#...", "..###..", "#######", "..###..", "...#...", "...#..."],
]
const TYPEFACE := preload("res://art/dialogue/IBMPlexSans.ttf")
const INSET := Color("#192d44")
const STONE := Color("#b7c8ce")
const LIT := Color("#ffe4a3")
const DUST := Color("#bac8ca")

var runes: Array[int] = []
var engraving_positions: Array[Vector2] = []
var lit := 0
var ambient_time := 0.0
var turn_time := 0.0
var turn_length := 0.52
var shine_time := 0.0
var caption_visible := true

func _process(delta: float) -> void:
	if runes.size() > 1:
		ambient_time += delta
		queue_redraw()
	if turn_time > 0.0:
		turn_time = move_toward(turn_time, 0.0, delta)
		queue_redraw()

	if shine_time > 0.0:
		shine_time = move_toward(shine_time, 0.0, delta)
		queue_redraw()

func show_progress(count: int) -> void:
	lit = (1 << count) - 1
	queue_redraw()

func set_slot(index: int, matched: bool) -> void:
	var bit := 1 << index
	lit = (lit | bit) if matched else (lit & ~bit)
	queue_redraw()

func turn(duration: float) -> void:
	turn_length = duration
	turn_time = duration
	queue_redraw()

func shine() -> void:
	shine_time = 0.62
	queue_redraw()

func _draw() -> void:
	if runes.size() > 1:
		draw_shrine_motes()
	if runes.size() > 1 and caption_visible:
		const CAPTION := "Pasuk akmenis"
		var width := TYPEFACE.get_string_size(CAPTION, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
		draw_string(TYPEFACE, Vector2(roundf(-width * 0.5), 14), CAPTION,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("#f0e2bc"))
	var turn_amount := turn_time / turn_length
	for i in runes.size():
		var point := engraving_positions[i]
		var matched := (lit & (1 << i)) != 0
		var color := LIT if matched else STONE
		if matched and shine_time > 0.0:
			color = color.lerp(Color.WHITE, shine_time / 0.62)
		var width := 1.0 - 0.55 * sin(turn_amount * PI)
		draw_rune(runes[i], point, color, width)
		if i + 1 < runes.size():
			var arrow := ((point + engraving_positions[i + 1]) * 0.5).round()
			draw_rect(Rect2(arrow - Vector2(3, 0), Vector2(6, 1)), color)
			draw_rect(Rect2(arrow + Vector2(1, -1), Vector2(1, 3)), color)
			draw_rect(Rect2(arrow + Vector2(0, -2), Vector2.ONE), color)
			draw_rect(Rect2(arrow + Vector2(0, 2), Vector2.ONE), color)
	if turn_time > 0.0:
		var point := engraving_positions[0]
		var tint := LIT if lit != 0 else DUST
		tint.a = turn_amount * 0.83
		for i in 6:
			var angle := TAU * i / 6.0
			var offset := Vector2.from_angle(angle) * (7.0 + 8.0 * (1.0 - turn_amount))
			draw_rect(Rect2(point + offset.round(), Vector2.ONE), tint)

	if shine_time > 0.0:
		var lift := (1.0 - shine_time / 0.62) * 9.0
		var tint := Color(1.0, 0.85, 0.48, shine_time / 0.62)
		for offset in [Vector2(-8, 0), Vector2(8, -4), Vector2(4, -7)]:
			var point: Vector2 = engraving_positions[0] + offset - Vector2(0, roundf(lift))
			draw_rect(Rect2(point - Vector2(1, 0), Vector2(3, 1)), tint)
			draw_rect(Rect2(point - Vector2(0, 1), Vector2(1, 3)), tint)

func draw_shrine_motes() -> void:
	for i in 8:
		var phase := fposmod(ambient_time * 0.24 + i * 0.137, 1.0)
		var x := roundf(cos(i * 2.4 + phase * 1.8) * (27.0 + i * 4.0))
		var y := roundf(12.0 - phase * (18.0 + (i % 3) * 6.0))
		var color := Color("#ffe4a3") if lit == (1 << runes.size()) - 1 else Color("#a2e8d4")
		color.a = sin(PI * phase) * (0.72 if lit == (1 << runes.size()) - 1 else 0.54)
		draw_rect(Rect2(Vector2(x, y), Vector2.ONE), color)
		if lit == (1 << runes.size()) - 1 and i % 3 == 0:
			color.a *= 0.5
			draw_rect(Rect2(Vector2(x - 1, y), Vector2(3, 1)), color)
			draw_rect(Rect2(Vector2(x, y - 1), Vector2(1, 3)), color)

func draw_rune(rune: int, center: Vector2, color: Color, width: float) -> void:
	var pattern: Array = PATTERNS[rune]
	for y in pattern.size():
		for x in pattern[y].length():
			if pattern[y][x] == "#":
				var pixel := center + Vector2(roundf((x - 3) * width), y - 3)
				draw_rect(Rect2(pixel + Vector2(0, 1), Vector2.ONE), INSET)
				draw_rect(Rect2(pixel, Vector2.ONE), color)
