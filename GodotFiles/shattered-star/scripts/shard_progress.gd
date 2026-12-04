extends RefCounted

signal collected(id: int)

const TOTAL := 12
const FIRST_GIFT := 0
const OLD_SPRUCE := 1
const FOREST_SHRINE := 2
const VALID_MASK := (1 << TOTAL) - 1

# Stable bit indices are the save payload. A new play session starts with zero.
var _mask: int
var forest_shrine_open := false

func _init(saved_mask := 0) -> void:
	_mask = saved_mask & VALID_MASK

static func unlocks_sleigh(id: int) -> bool:
	return id == OLD_SPRUCE or id == FOREST_SHRINE

func sleigh_unlocked() -> bool:
	return has_shard(OLD_SPRUCE) or has_shard(FOREST_SHRINE)

func snapshot() -> int:
	return _mask

func has_shard(id: int) -> bool:
	return id >= 0 and id < TOTAL and (_mask & (1 << id)) != 0

func collect(id: int) -> bool:
	if id < 0 or id >= TOTAL or has_shard(id):
		return false
	_mask |= 1 << id
	collected.emit(id)
	return true

func count() -> int:
	var found := 0
	for id in TOTAL:
		if has_shard(id):
			found += 1
	return found
