extends RefCounted

const ShardProgress := preload("res://scripts/shard_progress.gd")
const SAVE_PATH := "user://progress.cfg"

static func load_progress(path: String, fallback: ShardProgress) -> ShardProgress:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return fallback
	var mask: Variant = config.get_value("progress", "shards", 0)
	if not mask is int:
		return fallback
	return ShardProgress.new(mask)

static func save_progress(path: String, progress: ShardProgress) -> Error:
	var config := ConfigFile.new()
	config.set_value("progress", "shards", progress.snapshot())
	var temporary := path + ".tmp"
	var error := config.save(temporary)
	if error != OK:
		return error
	return DirAccess.rename_absolute(temporary, path)
