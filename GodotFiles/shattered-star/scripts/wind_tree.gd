extends StaticBody2D

const REST_FRAME := 3

var canopy: Sprite2D
var phase := 0.0
var wind_rate := 1.0

func plant(texture: Texture2D, frames := 6, solid := true) -> void:
	canopy = Sprite2D.new()
	canopy.texture = texture
	canopy.hframes = frames
	canopy.frame = REST_FRAME if frames > 1 else 0
	canopy.centered = false
	var frame_width := floorf(float(texture.get_width()) / frames)
	canopy.offset = Vector2(-floorf(frame_width * 0.5), 2 - texture.get_height())
	set_process(frames > 1)
	add_child(canopy)

	if not solid:
		return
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

