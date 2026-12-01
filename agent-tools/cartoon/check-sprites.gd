extends SceneTree

const ART := "res://art/cartoon/"
const ACTORS := ["traveler", "elin", "mika"]
const TREES := ["pine", "spruce"]
const ACTOR_FRAME := Vector2i(24, 32)
const TREE_FRAME := Vector2i(36, 44)

func _initialize() -> void:
	var failures: Array[String] = []
	var actor_sheet := Image.create_empty(216, 384, false, Image.FORMAT_RGBA8)
	actor_sheet.fill(Color("#e3eaf9"))
	for i in range(ACTORS.size()):
		var texture := load(ART + ACTORS[i] + ".png") as Texture2D
		var image := texture.get_image()
		if image.get_size() != ACTOR_FRAME * Vector2i(9, 4):
			failures.append(ACTORS[i] + " has wrong atlas dimensions")
			continue
		for row in range(4):
			for column in range(9):
				var frame := image.get_region(Rect2i(Vector2i(column, row) * ACTOR_FRAME, ACTOR_FRAME))
				var bounds := frame.get_used_rect()
				if bounds.size.x < 8 or bounds.end.y != 31 or bounds.position.x < 1:
					failures.append("%s row %d column %d has odd bounds %s" % [ACTORS[i], row, column, bounds])
				if not has_connected_pixels(frame, bounds):
					failures.append("%s row %d column %d has a broken silhouette" % [ACTORS[i], row, column])
				for y in range(frame.get_height()):
					for x in range(frame.get_width()):
						var alpha := frame.get_pixel(x, y).a
						if alpha != 0.0 and alpha != 1.0:
							failures.append("Translucent actor pixel")
				actor_sheet.blend_rect(frame, Rect2i(Vector2i.ZERO, ACTOR_FRAME),
					Vector2i(column * ACTOR_FRAME.x, i * 128 + row * ACTOR_FRAME.y))

	var tree_sheet := Image.create_empty(216, 88, false, Image.FORMAT_RGBA8)
	tree_sheet.fill(Color("#e3eaf9"))
	for i in range(TREES.size()):
		var image := (load(ART + TREES[i] + ".png") as Texture2D).get_image()
		if image.get_size() != TREE_FRAME * Vector2i(6, 1):
			failures.append(TREES[i] + " has wrong atlas dimensions")
			continue
		var anchor := image.get_region(Rect2i(0, 38, 36, 6)).get_data()
		var distinct: Array[int] = []
		for f in range(6):
			var frame := image.get_region(Rect2i(f * TREE_FRAME.x, 0, TREE_FRAME.x, TREE_FRAME.y))
			if frame.get_region(Rect2i(0, 38, 36, 6)).get_data() != anchor:
				failures.append(TREES[i] + " has a moving trunk")
			var hash_value := hash(frame.get_data())
			if not distinct.has(hash_value):
				distinct.append(hash_value)
			if not has_connected_pixels(frame, frame.get_used_rect()):
				failures.append("%s tree frame %d has disconnected pixels" % [TREES[i], f])
			tree_sheet.blend_rect(frame, Rect2i(Vector2i.ZERO, TREE_FRAME), Vector2i(f * 36, i * 44))
		if distinct.size() != 6:
			failures.append(TREES[i] + " has duplicate frames")
	if not failures.is_empty():
		for problem in failures:
			printerr(problem)
		quit(1)
		return

	var output := ProjectSettings.globalize_path("res://").path_join("../../agent-tools/cartoon/verification-v003").simplify_path()
	DirAccess.make_dir_recursive_absolute(output)
	actor_sheet.save_png(output.path_join("character-frames.png"))
	tree_sheet.save_png(output.path_join("tree-frames.png"))
	print("108 actor frames and 12 tree frames checked")
	quit()

func has_connected_pixels(image: Image, bounds: Rect2i) -> bool:
	var opaque := {}
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			if image.get_pixel(x, y).a > 0.0:
				opaque[Vector2i(x, y)] = true
	if opaque.is_empty():
		return false
	var pending: Array[Vector2i] = [opaque.keys()[0]]
	opaque.erase(pending[0])
	while not pending.is_empty():
		var pixel := pending.pop_back() as Vector2i
		for offset: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbor := pixel + offset
			if opaque.erase(neighbor):
				pending.append(neighbor)
	return opaque.is_empty()
