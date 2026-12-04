extends Node2D

signal travel_requested(destination: String, entrance: StringName)

const ShardProgress := preload("res://scripts/shard_progress.gd")
const StarFragment := preload("res://scripts/star_fragment.gd")
const Player := preload("res://scripts/player.gd")
const Villager := preload("res://scripts/villager.gd")
const WindTree := preload("res://scripts/wind_tree.gd")
const DialoguePlaque := preload("res://scripts/dialogue_plaque.gd")
const ConversationMarker := preload("res://scripts/conversation_marker.gd")
const Text := preload("res://scripts/winter_text.gd")
const Typography := preload("res://scripts/ui_type.gd")
const SignReader := preload("res://scripts/sign_reader.gd")
const SignPrompt := preload("res://scripts/sign_prompt.gd")
const BOARD_EAST := preload("res://art/cartoon/signs/east.png")
const BOARD_WEST := preload("res://art/cartoon/signs/west.png")
const BOARD_PLAIN := preload("res://art/cartoon/signs/plain.png")
const CARVINGS := {
	&"cave_route": preload("res://art/cartoon/signs/carved-cave_route.png"),
	&"crossroads": preload("res://art/cartoon/signs/carved-crossroads.png"),
	&"east_exit": preload("res://art/cartoon/signs/carved-east_exit.png"),
	&"return": preload("res://art/cartoon/signs/carved-return.png"),
	&"bypass": preload("res://art/cartoon/signs/carved-bypass.png"),
	&"old_spruce": preload("res://art/cartoon/signs/carved-old_spruce.png"),
	&"timber": preload("res://art/cartoon/signs/carved-timber.png"),
}
const PLAYER_DIAGONALS := preload("res://art/cartoon/traveler-diagonal.png")
const ELIN_DIAGONALS := preload("res://art/cartoon/elin-diagonal.png")
const MIKA_DIAGONALS := preload("res://art/cartoon/mika-diagonal.png")
const PLAYER_ART := preload("res://art/cartoon/traveler.png")
const ELIN_ART := preload("res://art/cartoon/elin.png")
const MIKA_ART := preload("res://art/cartoon/mika.png")
const PINES := [preload("res://art/cartoon/pine.png"), preload("res://art/cartoon/spruce.png")]
const SHRUB := preload("res://art/cartoon/shrub.png")
const ROCK := preload("res://art/cartoon/rock.png")
const LANTERN := preload("res://art/cartoon/lantern.png")
const STUMP := preload("res://art/cartoon/stump.png")
const DRIFT := preload("res://art/cartoon/snowdrift.png")
const Snow := preload("res://scripts/crossing_snow.gd")
const GroundDetail := preload("res://scripts/crossing_ground_detail.gd")
const MAP_SIZE := Vector2i(640, 384)
const TALK_DISTANCE := 30.0
const LEAVE_DISTANCE := 46.0

@onready var ground: TileMapLayer = $Ground
@onready var world: Node2D = $World
@onready var interface: CanvasLayer = $Interface
var player: Player
var shards := ShardProgress.new()
var villagers: Array[Villager] = []
var nearby: Villager
var speaker: Villager
var reopen_delay := 0.0
var prompt := ConversationMarker.new()
var dialogue: DialoguePlaque
var controls_card: PanelContainer
var help_hint: Label
var help_tween: Tween
var hud := Control.new()
var signs: Array[Dictionary] = []
var sign_reader := SignReader.new()
var sign_hint := SignPrompt.new()
var incoming_player: Player
var entrance := &"start"
var transitioning := false
var journal_open := false
var scripted_lock := false
var area_title := "Žiemos kryžkelė"
var entrances := {&"start": Vector2(194, 205), &"east": Vector2(604, 207)}
var exit_rect := Rect2(620, 189, 20, 39)
var destination := "res://forest_outskirts.tscn"
var destination_entrance := &"west"
var secondary_exits: Array[Dictionary] = []
var snowdrifts: Array[Node2D] = []

func _ready() -> void:
	ground.z_index = -2
	populate()
	player.snowdrifts = snowdrifts
	if has_snowfall():
		var snowfall := Snow.new()
		snowfall.woodland = uses_woodland_air()
		snowfall.name = "Snowfall"
		snowfall.z_index = 1
		add_child(snowfall)
	build_interface()

func award_shard(id: int) -> bool:
	if not shards.collect(id):
		return false
	var effect := StarFragment.new()
	effect.position = player.position
	world.add_child(effect)
	effect.burst()
	return true

func place_shard(id: int, point: Vector2) -> void:
	if shards.has_shard(id):
		return
	var shard := StarFragment.new()
	shard.name = "Shard%d" % id
	shard.position = point
	shard.target = player
	shard.claim = award_shard.bind(id)
	world.add_child(shard)

func has_snowfall() -> bool:
	return true

func uses_woodland_air() -> bool:
	return false

func populate() -> void:
	entrances[&"west"] = Vector2(31, 176)
	secondary_exits.append({"rect": Rect2(0, 155, 18, 38), "scene": "res://town.tscn", "entrance": &"east"})
	build_boundaries()
	var trees := [
		Vector2(24, 136), Vector2(47, 118), Vector2(70, 127), Vector2(82, 105),
		Vector2(100, 134), Vector2(79, 156), Vector2(119, 111), Vector2(42, 94),
		Vector2(247, 140), Vector2(268, 124), Vector2(282, 146), Vector2(301, 131),
		Vector2(290, 109), Vector2(315, 103), Vector2(331, 122), Vector2(320, 152),
		Vector2(489, 119), Vector2(513, 105), Vector2(538, 119), Vector2(529, 140),
		Vector2(562, 122), Vector2(583, 140), Vector2(606, 108),
		Vector2(45, 271), Vector2(67, 254), Vector2(87, 279), Vector2(97, 251),
		Vector2(111, 294), Vector2(130, 276), Vector2(66, 308),
		Vector2(247, 287), Vector2(270, 265), Vector2(289, 287), Vector2(307, 271),
		Vector2(289, 315), Vector2(317, 305), Vector2(331, 324),
		Vector2(487, 265), Vector2(511, 247), Vector2(533, 273), Vector2(551, 246),
		Vector2(574, 268), Vector2(601, 255), Vector2(612, 280),
		Vector2(120, 66), Vector2(151, 59), Vector2(375, 61), Vector2(401, 75),
		Vector2(174, 353), Vector2(204, 367), Vector2(453, 335), Vector2(480, 354)]
	for i in range(trees.size()):
		var tree := WindTree.new()
		tree.name = "Pine%02d" % (i + 1)
		tree.position = trees[i]
		tree.phase = i * 0.77
		tree.wind_rate = 0.79 + float((i * 13) % 17) / 37.0
		tree.plant(PINES[i % 2])
		add_ground_detail(tree, 8)
		world.add_child(tree)
	# From west to east, the lanterns alternate between the two road shoulders.
	for point in [Vector2(108, 231), Vector2(198, 180), Vector2(308, 214), Vector2(416, 133), Vector2(526, 188)]:
		place_prop(LANTERN, point, 4)
	for point in [Vector2(82, 235), Vector2(97, 230), Vector2(137, 147),
		Vector2(259, 161), Vector2(291, 155), Vector2(488, 228), Vector2(517, 198),
		Vector2(573, 230), Vector2(605, 231), Vector2(161, 303)]:
		place_prop(SHRUB, point, 0)
	for point in [Vector2(56, 222), Vector2(162, 173), Vector2(221, 256),
		Vector2(461, 247), Vector2(476, 239), Vector2(589, 161), Vector2(622, 169)]:
		place_prop(ROCK, point, 4)
	for point in [Vector2(116, 161), Vector2(311, 241), Vector2(484, 130)]:
		place_prop(STUMP, point, 4)
	for point in [Vector2(137, 243), Vector2(174, 258), Vector2(267, 234), Vector2(322, 225),
		Vector2(445, 247), Vector2(495, 216), Vector2(560, 218), Vector2(368, 280)]:
		place_prop(DRIFT, point, 0)
	add_sign(&"crossroads", Vector2(176, 191), 1)
	add_sign(&"east_exit", Vector2(604, 186), 1)
	var elin := add_villager("Elin", ELIN_ART, ELIN_DIAGONALS, Vector2(216, 184), 0.92,
		Text.ELIN.start.lines)
	var mika := add_villager("Mika", MIKA_ART, MIKA_DIAGONALS, Vector2(342, 183), 1.08,
		Text.MIKA_LINES)
	mika.route = [Vector2(374, 177), Vector2(405, 178), Vector2(401, 212), Vector2(350, 211), Vector2(342, 183)]
	elin.portrait = preload("res://art/dialogue/elin-portrait.png")
	elin.display_name = "Elė"
	elin.expressions = [&"happy", &"neutral"]
	elin.branches = Text.ELIN
	mika.portrait = preload("res://art/dialogue/mika-portrait.png")
	mika.display_name = "Mikas"
	mika.expressions = [&"neutral", &"concerned"]
	build_player()

func build_boundaries() -> void:
	barrier(Vector2(-4, 192), Vector2(16, 384))
	barrier(Vector2(644, 192), Vector2(16, 384))
	barrier(Vector2(320, -4), Vector2(640, 16))
	barrier(Vector2(320, 388), Vector2(640, 16))

func build_player() -> void:
	if incoming_player != null:
		player = incoming_player
		player.reparent(world, false)
		player.position = entrances[entrance]
		player.velocity = Vector2.ZERO
		player.clear_stagger()
		player.update_facing(Vector2.LEFT if entrance == &"east" else Vector2.RIGHT)
		player.animate(Vector2.ZERO)
		player.get_node("FollowCamera").force_update_scroll()
		return
	player = Player.new()
	player.name = "Player"
	player.position = entrances[entrance]
	player.dress(PLAYER_ART, PLAYER_DIAGONALS, 3.75)
	add_ground_detail(player, 5)
	world.add_child(player)
	var camera := Camera2D.new()
	camera.name = "FollowCamera"
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = MAP_SIZE.x
	camera.limit_bottom = MAP_SIZE.y
	player.add_child(camera)

func add_villager(person: String, art: Texture2D, diagonals: Texture2D, point: Vector2, pitch: float, lines: Array) -> Villager:
	var npc := Villager.new()
	npc.name = person
	npc.position = point
	npc.display_name = person
	npc.lines.assign(lines)
	npc.voice_pitch = pitch
	npc.dress(art, diagonals, 3.5)
	add_ground_detail(npc, 5)
	world.add_child(npc)
	villagers.append(npc)
	return npc

func place_prop(texture: Texture2D, point: Vector2, radius: float, light_pool := true) -> Sprite2D:
	var prop := Sprite2D.new()
	prop.texture = texture
	prop.position = point
	prop.centered = false
	var anchor_x := 7.0 if texture == LANTERN else floorf(texture.get_width() / 2.0)
	prop.offset = Vector2(-anchor_x, -texture.get_height() + 2)
	world.add_child(prop)
	if radius > 0.0:
		add_ground_detail(prop, 4, light_pool and texture == LANTERN)
		var body := StaticBody2D.new()
		var hitbox := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = radius
		hitbox.shape = shape
		body.add_child(hitbox)
		prop.add_child(body)
	return prop

func add_sign(id: StringName, point: Vector2, direction: int) -> void:
	var art := BOARD_EAST if direction == 1 else (BOARD_WEST if direction == -1 else BOARD_PLAIN)
	var signpost := place_prop(art, point, 0)
	signpost.scale = Vector2.ONE * 0.125
	barrier(point, Vector2(8, 7))
	signs.append({"point": point, "art": CARVINGS[id], "sprite": signpost})

func add_ground_detail(parent: Node2D, extent: int, lantern := false) -> void:
	var detail := GroundDetail.new()
	detail.extent = extent
	detail.lantern = lantern
	parent.add_child(detail)

func barrier(point: Vector2, dimensions: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = point
	var hitbox := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	hitbox.shape = shape
	body.add_child(hitbox)
	add_child(body)
	return body

func build_interface() -> void:
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud_parent: Node = get_viewport().get_meta(&"dialogue_overlay", interface)
	hud_parent.add_child(hud)
	help_hint = label("F1  Valdymas", 9, Color("#fff0d6"))
	help_hint.position = Vector2(310, 202)
	help_hint.add_theme_color_override("font_outline_color", Color("#25264d"))
	help_hint.add_theme_constant_override("outline_size", 4)
	hud.add_child(help_hint)

	controls_card = PanelContainer.new()
	controls_card.name = "Controls"
	controls_card.position = Vector2(8, 26)
	controls_card.add_theme_stylebox_override("panel", panel_style())
	hud.add_child(controls_card)
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 2)
	controls_card.add_child(controls)
	controls.add_child(label("Valdymas", 11, Color("#ffd365")))
	for line in Text.CONTROLS:
		controls.add_child(label(line, 9))
	if entrance == &"start":
		show_controls()
	else:
		controls_card.hide()

	add_child(prompt)
	add_child(sign_hint)
	hud.add_child(sign_reader)
	sign_reader.closed.connect(func():
		player.input_locked = false
		help_hint.show())

	dialogue = DialoguePlaque.new()
	dialogue.name = "DialoguePlaque"
	dialogue.world_view = get_viewport()
	dialogue.listener = player
	var overlay: Node = get_viewport().get_meta(&"dialogue_overlay", self)
	overlay.add_child(dialogue)
	if overlay != self:
		dialogue.top_margin = 25.0

func label(value: String, size: int, color := Color("#fff0d6")) -> Label:
	var item := Label.new()
	item.text = value
	Typography.apply(item, size)
	item.add_theme_color_override("font_color", color)
	return item

func panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#25264d")
	style.border_color = Color("#949ed6")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.anti_aliasing = false
	style.shadow_color = Color("#16163366")
	style.shadow_offset = Vector2(2, 2)
	style.shadow_size = 1
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func show_controls(automatic := true) -> void:
	if help_tween != null:
		help_tween.kill()
	help_hint.hide()
	controls_card.show()
	controls_card.modulate.a = 1.0
	if not automatic:
		return
	help_tween = create_tween()
	help_tween.tween_interval(6.0)
	help_tween.tween_property(controls_card, "modulate:a", 0.0, 0.45)
	help_tween.tween_callback(controls_card.hide)
	help_tween.tween_callback(func(): help_hint.visible = speaker == null and not sign_reader.visible)

func nearest_villager() -> Villager:
	var result: Villager
	var distance := TALK_DISTANCE
	for npc in villagers:
		if npc.lines.is_empty():
			continue
		var candidate := npc.position.distance_to(player.position)
		if candidate < distance:
			distance = candidate
			result = npc
	if is_instance_valid(nearby) and result != null and not nearby.lines.is_empty():
		var current := nearby.position.distance_to(player.position)
		if current < TALK_DISTANCE and current <= distance + 4.0:
			return nearby
	return result

func nearest_sign(npc: Villager) -> Dictionary:
	var best := minf(26.0, player.position.distance_to(npc.position)) if npc != null else 26.0
	var result := {}
	for signpost in signs:
		var distance := player.position.distance_to(signpost.point)
		if distance < best:
			result = signpost
			best = distance
	return result

func _process(delta: float) -> void:
	if transitioning or journal_open or scripted_lock:
		return
	reopen_delay = maxf(0.0, reopen_delay - delta)
	if speaker != null:
		if player.global_position.distance_to(speaker.global_position) > LEAVE_DISTANCE:
			end_dialogue()
		else:
			speaker.face_listener(player.global_position)
			player.input_locked = dialogue.choosing
	nearby = nearest_villager()
	var ready_to_interact := speaker == null and reopen_delay == 0.0 and not sign_reader.visible
	var signpost := nearest_sign(nearby) if ready_to_interact else {}
	sign_hint.track(signpost.get("sprite"), delta)
	if sign_hint.visible or sign_reader.visible:
		prompt.amount = 0.0
		prompt.hide()
	else:
		prompt.track(nearby if ready_to_interact else null, delta)


func _input(event: InputEvent) -> void:
	if transitioning:
		return
	if event.is_action_pressed("fullscreen") and not event.is_echo():
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if journal_open or scripted_lock:
		return
	if sign_reader.visible:
		if not event.is_echo() and (event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel")):
			sign_reader.close()
		return
	if speaker == null and event is InputEventKey and event.physical_keycode == KEY_F1 and event.pressed and not event.echo:
		if controls_card.visible:
			if help_tween != null:
				help_tween.kill()
			controls_card.hide()
			help_hint.show()
		else:
			show_controls(false)
		return
	if speaker != null and event.is_action_pressed("ui_cancel"):
		end_dialogue()
		return
	if speaker != null and dialogue.choosing and not event.is_echo():
		if event.is_action_pressed("move_up") or event.is_action_pressed("move_down"):
			dialogue.move_choice(-1 if event.is_action_pressed("move_up") else 1)
			return
		if event.is_action_pressed("interact"):
			var choice := dialogue.choices[dialogue.selected]
			var effect: Callable = choice.get("event", Callable())
			var branch: String = choice.get("target", "")
			if choice.get("end", false) or not speaker.branches.has(branch):
				end_dialogue()
			else:
				show_branch(branch)
			if effect.is_valid():
				effect.call()
			return
	if not event.is_action_pressed("interact") or event.is_echo():
		return
	if speaker != null:
		if not dialogue.advance():
			end_dialogue()
		player.input_locked = dialogue.choosing
		return
	if reopen_delay > 0.0:
		return
	var npc := nearest_villager()
	var signpost := nearest_sign(npc)
	if not signpost.is_empty():
		controls_card.hide()
		help_hint.hide()
		sign_hint.clear()
		prompt.hide()
		player.input_locked = true
		sign_reader.read_sign(signpost)
		return
	speaker = npc
	if speaker == null:
		return
	speaker.begin_dialogue(player.global_position)
	player.face_speaker(speaker.global_position)
	if speaker.branches.is_empty():
		dialogue.begin(speaker, speaker.display_name, speaker.lines, speaker.voice_pitch,
			speaker.portrait, speaker.expressions)
	else:
		show_branch("start")
	controls_card.hide()
	prompt.amount = 0.0
	prompt.hide()
	help_hint.hide()

func show_branch(branch: String) -> void:
	var node: Dictionary = speaker.branches[branch]
	var lines: Array[String] = []
	var moods: Array[StringName] = []
	lines.assign(node.lines)
	moods.assign(node.get("moods", []))
	dialogue.begin(speaker, speaker.display_name, lines, speaker.voice_pitch,
		speaker.portrait, moods, node.get("choices", []))
	player.input_locked = false

func end_dialogue() -> void:
	speaker.end_dialogue()
	speaker = null
	reopen_delay = 0.18
	dialogue.dismiss()
	player.input_locked = false
	help_hint.visible = not controls_card.visible

func can_use_sleigh() -> bool:
	return (not transitioning and not journal_open and not scripted_lock and speaker == null
		and not sign_reader.visible and not player.input_locked and player.stagger_left <= 0.0)

func _physics_process(_delta: float) -> void:
	if transitioning or journal_open or scripted_lock:
		return
	if not destination.is_empty() and exit_rect.has_point(player.position):
		travel_requested.emit(destination, destination_entrance)
		return
	for entry in secondary_exits:
		if entry.rect.has_point(player.position):
			travel_requested.emit(entry.scene, entry.entrance)
			return

func prepare_departure() -> void:
	transitioning = true
	if speaker != null:
		end_dialogue()
	dialogue.hide()
	sign_reader.reset()
	sign_hint.clear()
	prompt.hide()
	hud.hide()
	player.input_locked = true
	player.velocity = Vector2.ZERO

func _exit_tree() -> void:
	if is_instance_valid(hud) and hud.get_parent() != interface:
		hud.queue_free()
	if is_instance_valid(dialogue) and dialogue.get_parent() != self:
		dialogue.queue_free()
