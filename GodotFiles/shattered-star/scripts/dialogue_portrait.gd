extends Node2D

const CELL := Vector2(64, 64)
const ART_RECT := Rect2(4, 4, 48, 48)
const EXPRESSIONS := [&"neutral", &"happy", &"concerned"]

var sheet: Texture2D
var mood := 0
var mouth := 0
var mouth_time := 0.0
var blink_in := 2.4
var blink_time := 0.0
var double_blink := false
var focus := false
var emphasis := 0.0
var spoken := false
var random := RandomNumberGenerator.new()

func start(art: Texture2D) -> void:
	sheet = art
	mood = 0
	rest()
	blink_in = random.randf_range(1.7, 2.6)
	blink_time = 0.0
	double_blink = false
	focus = false
	visible = sheet != null
	queue_redraw()

func express(expression: StringName) -> void:
	mood = maxi(0, EXPRESSIONS.find(expression))
	spoken = false
	emphasis = 0.0
	rest()

func speak(glyph: String) -> void:
	var letter := glyph.to_lower()
	if letter in [".", ",", "!", "?", ":", ";", "…", "—"]:
		rest()
		return
	if letter.to_lower() == letter.to_upper() and not letter.is_valid_int():
		return
	if not spoken:
		spoken = true
		if mood == 0:
			emphasis = 0.19
	if letter in ["m", "b", "p"]:
		mouth = 0
	elif letter in ["o", "u", "ū", "ų", "w", "q"]:
		mouth = 4
	elif letter in ["a", "ą"]:
		mouth = 2
	elif letter in ["e", "ę", "ė", "i", "į", "y"]:
		mouth = 3
	elif letter in ["f", "v", "s", "š", "z", "ž", "c", "č"]:
		mouth = 5
	else:
		mouth = 1
	mouth_time = 0.075
	queue_redraw()

func rest() -> void:
	mouth = 0
	mouth_time = 0.0
	emphasis = 0.0
	queue_redraw()

func animate(delta: float) -> void:
	if not visible:
		return
	emphasis = maxf(0.0, emphasis - delta)
	if mouth_time > 0.0:
		mouth_time -= delta
		if mouth_time <= 0.0:
			rest()
	if blink_time > 0.0:
		blink_time -= delta
	else:
		blink_in -= delta
		if blink_in <= 0.0:
			blink_time = 0.095
			if double_blink:
				double_blink = false
				blink_in = random.randf_range(2.6, 5.2)
			else:
				focus = random.randf() < 0.27
				double_blink = random.randf() < 0.09
				blink_in = 0.16 if double_blink else random.randf_range(2.6, 5.2)
	queue_redraw()

func _draw() -> void:
	if sheet == null:
		return
	draw_rect(Rect2(1, 3, 54, 51), Color("#34242d"))
	draw_rect(Rect2(4, 1, 49, 55), Color("#34242d"))
	draw_rect(Rect2(3, 3, 51, 51), Color("#774935"))
	draw_rect(Rect2(5, 3, 46, 1), Color("#b37e54"))
	draw_rect(Rect2(2, 9, 2, 20), Color("#553431"))
	draw_rect(Rect2(12, 53, 26, 1), Color("#9b6548"))
	draw_rect(ART_RECT, Color("#876a70"))
	draw_rect(Rect2(7, 7, 42, 42), Color("#a0807d"))
	draw_rect(Rect2(10, 21, 2, 2), Color("#c59a83"))
	draw_cel(ART_RECT, Vector2.ZERO)
	var eye_col := 2 if blink_time > 0.0 else (3 if focus else 1)
	draw_cel(ART_RECT, Vector2(eye_col, 1 if emphasis > 0.0 else mood))
	var mouth_cel := Vector2(4, mood)
	if mouth > 0:
		mouth_cel = Vector2(5 + (mouth - 1) % 2, floori((mouth - 1) * 0.5))
	draw_cel(ART_RECT, mouth_cel)
	draw_rect(Rect2(8, 2, 37, 1), Color("#cd965f"))
	draw_rect(Rect2(8, 52, 39, 2), Color("#633a30"))
	draw_rect(Rect2(2, 12, 2, 3), Color("#e6bc76"))
	draw_rect(Rect2(52, 44, 2, 3), Color("#e6bc76"))

func draw_cel(target: Rect2, atlas_cell: Vector2) -> void:
	draw_texture_rect_region(sheet, target, Rect2(atlas_cell * CELL, CELL))
