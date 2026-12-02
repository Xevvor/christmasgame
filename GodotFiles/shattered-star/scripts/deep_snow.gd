extends Node2D

const SPEED_FACTOR := 0.5

var artwork: Texture2D
var footprint: BitMap
var origin := Vector2.ZERO

func _ready() -> void:
	z_index = -1
	origin = -(artwork.get_size() * 0.5).floor()
	footprint = BitMap.new()
	footprint.create_from_image_alpha(artwork.get_image())
	queue_redraw()

func contains(point: Vector2) -> bool:
	var pixel := Vector2i((to_local(point) - origin).floor())
	return Rect2i(Vector2i.ZERO, footprint.get_size()).has_point(pixel) and footprint.get_bitv(pixel)

func _draw() -> void:
	draw_texture(artwork, origin)
