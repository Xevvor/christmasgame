extends SceneTree

const SCENE_PATH := "res://winter_crossing.tscn"
const TILESET_PATH := "res://art/cartoon/terrain.tres"
const ATLAS := preload("res://art/cartoon/terrain.png")

func _initialize() -> void:
	var scene := (load(SCENE_PATH) as PackedScene).instantiate()
	var ground := scene.get_node("Ground") as TileMapLayer
	var tiles := TileSet.new()
	var atlas := TileSetAtlasSource.new()
	atlas.texture = ATLAS
	atlas.texture_region_size = Vector2i(16, 16)
	for mask in range(16):
		for variant in range(4):
			atlas.create_tile(Vector2i(mask, variant))
	tiles.tile_size = atlas.texture_region_size
	tiles.add_source(atlas, 0)
	ground.tile_set = tiles

	for y in range(24):
		for x in range(40):
			var cell := Vector2i(x, y)
			var mask := 0
			for i in range(4):
				var corner := cell + Vector2i(i % 2, i >> 1)
				if is_trail(corner):
					mask |= 1 << i
			ground.set_cell(cell, 0, Vector2i(mask, absi(hash(cell)) % 4))

	var err := ResourceSaver.save(tiles, TILESET_PATH)
	if err == OK:
		tiles.take_over_path(TILESET_PATH)
		var packed := PackedScene.new()
		err = packed.pack(scene)
		if err == OK:
			err = ResourceSaver.save(packed, SCENE_PATH)
	scene.free()
	quit(err)

func is_trail(corner: Vector2i) -> bool:
	var x := float(corner.x)
	var y := float(corner.y)
	var middle := 11.6 + 1.7 * sin((x - 3.0) * 0.19) - 0.35 * sin(x * 0.44)
	var width := 1.05 + 0.45 * sin(x * 0.40) + 1.25 * exp(-pow((x - 13.0) / 4.0, 2.0))
	var spur_x := 27.0 + 2.1 * sin((y - 10.0) * 0.30)
	var right_spur := y > 11.0 and y < 15.0 and absf(x - spur_x) < (15.6 - y) * 0.65
	return absf(y - middle) < width or right_spur

