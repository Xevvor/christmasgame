extends CharacterBody2D

const DIRECTIONS := ["down", "right", "up", "left"]
const FRAME_SIZE := Vector2i(24, 32)
var facing := 0
var sprite: AnimatedSprite2D

func dress(sheet: Texture2D, walk_fps := 7.5) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for row in range(DIRECTIONS.size()):
		for walking in [false, true]:
			var animation := animation_name(row, walking)
			frames.add_animation(animation)
			frames.set_animation_speed(animation, walk_fps if walking else 4.0)
			for column in range(3, 9) if walking else range(3):
				var frame := AtlasTexture.new()
				frame.atlas = sheet
				frame.region = Rect2i(Vector2i(column, row) * FRAME_SIZE, FRAME_SIZE)
				frame.filter_clip = true
				var duration := 5.0 if column == 0 else 1.0
				frames.add_frame(animation, frame, duration)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.position = Vector2(-12, -30)
	add_child(sprite)
	var feet := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.0
	feet.shape = shape
	add_child(feet)
	animate(Vector2.ZERO)

func update_facing(direction: Vector2) -> void:
	if direction.is_zero_approx():
		return
	var horizontal := absf(direction.x)
	var vertical := absf(direction.y)
	var use_x := horizontal > vertical
	if absf(horizontal - vertical) < 0.08:
		use_x = facing == 1 or facing == 3
	if use_x:
		facing = 1 if direction.x > 0 else 3
	else:
		facing = 0 if direction.y > 0 else 2

func animate(direction: Vector2) -> void:
	update_facing(direction)
	var walking := not direction.is_zero_approx()
	var next := animation_name(facing, walking)
	if next == sprite.animation:
		return
	var preserve_stride := walking and String(sprite.animation).begins_with("walk_")
	var stride_frame := sprite.frame
	var stride_progress := sprite.frame_progress
	sprite.play(next)
	if preserve_stride:
		sprite.set_frame_and_progress(stride_frame, stride_progress)

func animation_name(row: int, walking: bool) -> StringName:
	return StringName(("walk_" if walking else "idle_") + DIRECTIONS[row])
