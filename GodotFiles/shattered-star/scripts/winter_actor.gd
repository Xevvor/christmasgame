extends CharacterBody2D

const DIRECTIONS := ["down", "right", "up", "left", "down_right", "up_right", "up_left", "down_left"]
const ANGLE_ROWS := [1, 4, 0, 7, 3, 6, 2, 5]
const FRAME_SIZE := Vector2i(24, 32)
const WALK_BEATS := [0.95, 1.15, 0.90, 0.95, 1.15, 0.90]
var facing := 0
var sprite: AnimatedSprite2D

func dress(sheet: Texture2D, diagonals: Texture2D, walk_fps := 7.5) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for row in range(DIRECTIONS.size()):
		for walking in [false, true]:
			var animation := animation_name(row, walking)
			frames.add_animation(animation)
			frames.set_animation_speed(animation, walk_fps if walking else 4.0)
			for column in range(3, 9) if walking else range(3):
				var frame := AtlasTexture.new()
				frame.atlas = sheet if row < 4 else diagonals
				frame.region = Rect2i(Vector2i(column, row % 4) * FRAME_SIZE, FRAME_SIZE)
				frame.filter_clip = true
				var duration := 1.0
				if walking:
					duration = WALK_BEATS[column - 3]
				elif column == 0:
					duration = 5.0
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
	var angle := direction.angle()
	var current_angle := ANGLE_ROWS.find(facing) * PI / 4.0
	if absf(angle_difference(current_angle, angle)) > PI / 8.0 + deg_to_rad(5.0):
		facing = ANGLE_ROWS[posmod(roundi(angle / (PI / 4.0)), 8)]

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
