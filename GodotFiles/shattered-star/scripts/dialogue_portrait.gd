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
var breath := 0.0
var random := RandomNumberGenerator.new()

func start(art: Texture2D) -> void:
	sheet = art
	mood = 0
	rest()
	blink_in = random.randf_range(1.7, 2.6)
	blink_time = 0.0
	double_blink = false
	focus = false
	breath = 0.0
	visible = sheet != null
	queue_redraw()

func express(expression: StringName) -> void:
	mood = maxi(0, EXPRESSIONS.find(expression))
	rest()

func speak(glyph: String) -> void:
	var letter := glyph.to_lower()
	if letter in [".", ",", "!", "?", ":", ";", "…", "—"]:
		rest()
		return
	if letter.to_lower() == letter.to_upper() and not letter.is_valid_int():
		return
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
	queue_redraw()

func animate(delta: float) -> void:
	if not visible:
		return
	breath = fmod(breath + delta, 4.2)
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
				double_blink = random.randf() < 0.17
				blink_in = 0.16 if double_blink else random.randf_range(2.6, 5.2)
	queue_redraw()

func _draw() -> void:
	if sheet == null:
		return
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 7), Vector2(7, 0), Vector2(48, 0), Vector2(56, 8),
		Vector2(56, 48), Vector2(50, 56), Vector2(6, 56), Vector2(0, 50)
	]), Color("#382831"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(2, 8), Vector2(8, 2), Vector2(47, 2), Vector2(54, 9),
		Vector2(54, 48), Vector2(49, 54), Vector2(7, 54), Vector2(2, 49)
	]), Color("#895138"))
	draw_rect(ART_RECT, Color("#876a70"))
	draw_rect(Rect2(7, 7, 42, 42), Color("#a0807d"))
	draw_rect(Rect2(45, 10, 1, 5), Color("#d7ad82"))
	draw_rect(Rect2(43, 12, 5, 1), Color("#d7ad82"))
	draw_rect(Rect2(10, 21, 2, 2), Color("#c59a83"))
	var upper := ART_RECT
	var head_shift := -0.75 if breath > 3.75 else 0.0
	# Keep the coat fixed at the lower end of the frame as the head lifts.
	var coat_row := 51 if head_shift < 0.0 else 52
	draw_texture_rect_region(sheet,
		Rect2(ART_RECT.position + Vector2(0, coat_row * 0.75), Vector2(48, (64 - coat_row) * 0.75)),
		Rect2(0, coat_row, 64, 64 - coat_row))
	upper.size.y = 39
	upper.position.y += head_shift
	draw_texture_rect_region(sheet, upper, Rect2(0, 0, 64, 52))
	var face := Rect2(ART_RECT.position + Vector2(0, head_shift), ART_RECT.size)
	var eye_col := 2 if blink_time > 0.0 else (3 if focus else 1)
	var eye_mood := 1 if mouth == 3 and mood == 0 else mood
	draw_cel(face, Vector2(eye_col, eye_mood))
	var mouth_cel := Vector2(4, mood)
	if mouth > 0:
		mouth_cel = Vector2(5 + (mouth - 1) % 2, floori((mouth - 1) * 0.5))
	draw_cel(face, mouth_cel)
	draw_rect(Rect2(8, 2, 37, 1), Color("#cd965f"))
	draw_rect(Rect2(8, 52, 39, 2), Color("#633a30"))
	draw_rect(Rect2(2, 12, 2, 3), Color("#e6bc76"))
	draw_rect(Rect2(52, 44, 2, 3), Color("#e6bc76"))

func draw_cel(target: Rect2, atlas_cell: Vector2) -> void:
	draw_texture_rect_region(sheet, target, Rect2(atlas_cell * CELL, CELL))
