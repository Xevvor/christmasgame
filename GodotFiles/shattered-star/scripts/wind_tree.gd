extends StaticBody2D

var canopy: Sprite2D
var phase := 0.0

func plant(texture: Texture2D) -> void:
	canopy = Sprite2D.new()
	canopy.texture = texture
	canopy.centered = false
	canopy.offset = Vector2(-floorf(texture.get_width() / 2.0), -texture.get_height() + 3)
	add_child(canopy)
	var feet := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	feet.shape = shape
	add_child(feet)

func _process(delta: float) -> void:
	phase += delta
	canopy.rotation = sin(phase * 1.55) * 0.035

