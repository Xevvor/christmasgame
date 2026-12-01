extends StaticBody2D

const FRAME_SIZE := Vector2i(36, 44)
const REST_FRAME := 3

var canopy: Sprite2D
var phase := 0.0
var wind_rate := 1.0

func plant(texture: Texture2D) -> void:
	canopy = Sprite2D.new()
	canopy.texture = texture
	canopy.hframes = 6
	canopy.frame = REST_FRAME
	canopy.centered = false
	canopy.offset = Vector2(-FRAME_SIZE.x * 0.5, 2 - FRAME_SIZE.y)
	add_child(canopy)

	var feet := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	feet.shape = shape
	add_child(feet)

func _process(delta: float) -> void:
	phase += delta * wind_rate
	var lull := 0.48 + 0.3 * sin(phase * 0.46)
	var gust := pow(maxf(0.0, sin(phase * 0.29 + 0.7)), 10.0)
	var bend := sin(phase * 2.3) * (lull + gust * 1.8) - gust * 0.55
	canopy.frame = clampi(REST_FRAME + roundi(bend), 0, canopy.hframes - 1)

