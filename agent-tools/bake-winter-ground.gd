extends SceneTree

const SCENE_PATH := "res://winter_crossing.tscn"
const TILESET_PATH := "res://art/winter_terrain.tres"

const MAP_SIZE := Vector2i(640, 384)
const TERRAIN := preload("res://art/winter_terrain.png")

func _initialize() -> void:
	var scene := (load(SCENE_PATH) as PackedScene).instantiate()
	var ground := scene.get_node("Ground") as TileMapLayer
	build_ground(ground)
	var err := ResourceSaver.save(ground.tile_set, TILESET_PATH, ResourceSaver.FLAG_CHANGE_PATH)
	if err == OK:
		ground.tile_set.take_over_path(TILESET_PATH)
		var packed := PackedScene.new()
		err = packed.pack(scene)
		if err == OK:
			err = ResourceSaver.save(packed, SCENE_PATH)
	scene.free()
	quit(err)

func build_ground(ground: TileMapLayer) -> void:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(16, 16)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = TERRAIN
	atlas.texture_region_size = tiles.tile_size
	for mask in range(16):
		for variant in range(4):
			atlas.create_tile(Vector2i(mask, variant))
	tiles.add_source(atlas, 0)
	ground.tile_set = tiles
	for y in range(MAP_SIZE.y / 16):
		for x in range(MAP_SIZE.x / 16):
			var cell := Vector2i(x, y)
			var mask := 0
			for i in range(4):
				var corner := cell + Vector2i(i % 2, i / 2)
				var middle := 11.0 + 1.65 * sin(corner.x * 0.21) + 0.7 * sin(corner.x * 0.49)
				if absf(corner.y - middle) < 2.75 + 0.31 * sin(corner.x * 1.43):
					mask |= 1 << i
			ground.set_cell(cell, 0, Vector2i(mask, absi(hash(cell)) % 4))
