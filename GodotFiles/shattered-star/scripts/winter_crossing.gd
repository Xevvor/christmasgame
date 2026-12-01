extends Node2D

const Player := preload("res://scripts/player.gd")
const Villager := preload("res://scripts/villager.gd")
const WindTree := preload("res://scripts/wind_tree.gd")
const PLAYER_ART := preload("res://art/cartoon/traveler.png")
const ELIN_ART := preload("res://art/cartoon/elin.png")
const MIKA_ART := preload("res://art/cartoon/mika.png")
const PINES := [preload("res://art/cartoon/pine.png"), preload("res://art/cartoon/spruce.png")]
const SHRUB := preload("res://art/cartoon/shrub.png")
const ROCK := preload("res://art/cartoon/rock.png")
const LANTERN := preload("res://art/cartoon/lantern.png")
const STUMP := preload("res://art/cartoon/stump.png")
const SIGN := preload("res://art/cartoon/sign.png")
const DRIFT := preload("res://art/cartoon/snowdrift.png")
const MAP_SIZE := Vector2i(640, 384)

@onready var ground: TileMapLayer = $Ground
@onready var world: Node2D = $World
@onready var interface: CanvasLayer = $Interface
var player: Player
var villagers: Array[Villager] = []
var nearby: Villager
var speaker: Villager
var line_index := 0
var prompt: Label
var dialogue: PanelContainer
var title_label: Label
var dialogue_text: Label

func _ready() -> void:
	populate()
	build_interface()

func populate() -> void:
	barrier(Vector2(-4, 192), Vector2(16, 384))
	barrier(Vector2(644, 192), Vector2(16, 384))
	barrier(Vector2(320, -4), Vector2(640, 16))
	barrier(Vector2(320, 388), Vector2(640, 16))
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
		var silhouette := AtlasTexture.new()
		silhouette.atlas = PINES[i % 2]
		silhouette.region = Rect2i(108, 0, 36, 44)
		tree.plant(silhouette)
		world.add_child(tree)
	for point in [Vector2(118, 206), Vector2(241, 189), Vector2(327, 191), Vector2(430, 184), Vector2(554, 182)]:
		place_prop(LANTERN, point, 4)
	for point in [Vector2(82, 235), Vector2(97, 230), Vector2(137, 147),
		Vector2(259, 172), Vector2(291, 160), Vector2(488, 178), Vector2(517, 198),
		Vector2(573, 220), Vector2(605, 223), Vector2(161, 303)]:
		place_prop(SHRUB, point, 0)
	for point in [Vector2(56, 222), Vector2(162, 173), Vector2(221, 256),
		Vector2(451, 230), Vector2(476, 239), Vector2(589, 178), Vector2(622, 169)]:
		place_prop(ROCK, point, 4)
	for point in [Vector2(116, 161), Vector2(311, 241), Vector2(484, 130)]:
		place_prop(STUMP, point, 4)
	for point in [Vector2(137, 243), Vector2(174, 245), Vector2(267, 234), Vector2(313, 210),
		Vector2(445, 247), Vector2(505, 163), Vector2(560, 218), Vector2(368, 280)]:
		place_prop(DRIFT, point, 0)
	place_prop(SIGN, Vector2(176, 191), 4)
	add_villager("Elin", ELIN_ART, Vector2(216, 184),
		["Welcome to Winter Crossing. You picked a quiet morning.", "Follow the lanterns. They keep the old road visible after a snowfall."])
	var mika := add_villager("Mika", MIKA_ART, Vector2(342, 183),
		["I'm checking the lanterns before the next flurry.", "The spruce by the bend always catches the first snow."])
	mika.route = [Vector2(374, 177), Vector2(405, 178), Vector2(401, 212), Vector2(350, 211), Vector2(342, 183)]
	player = Player.new()
	player.name = "Player"
	player.position = Vector2(194, 205)
	player.dress(PLAYER_ART)
	world.add_child(player)
	var camera := Camera2D.new()
	camera.name = "FollowCamera"
	camera.limit_right = MAP_SIZE.x
	camera.limit_bottom = MAP_SIZE.y
	player.add_child(camera)

func add_villager(person: String, art: Texture2D, point: Vector2, lines: Array[String]) -> Villager:
	var npc := Villager.new()
	npc.name = person
	npc.position = point
	npc.display_name = person
	npc.lines = lines
	npc.dress(art)
	world.add_child(npc)
	villagers.append(npc)
	return npc

func place_prop(texture: Texture2D, point: Vector2, radius: float) -> void:
	var prop := Sprite2D.new()
	prop.texture = texture
	prop.position = point
	prop.centered = false
	var anchor_x := 7.0 if texture == LANTERN else floorf(texture.get_width() / 2.0)
	prop.offset = Vector2(-anchor_x, -texture.get_height() + 2)
	world.add_child(prop)
	if radius > 0.0:
		var body := StaticBody2D.new()
		var hitbox := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = radius
		hitbox.shape = shape
		body.add_child(hitbox)
		prop.add_child(body)

func barrier(point: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = point
	var hitbox := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	hitbox.shape = shape
	body.add_child(hitbox)
	add_child(body)

func build_interface() -> void:
	var plate := Panel.new()
	plate.position = Vector2(6, 6)
	plate.size = Vector2(185, 34)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_style := StyleBoxFlat.new()
	plate_style.bg_color = Color("#192f3b")
	plate_style.border_color = Color("#a5c8d1")
	plate_style.set_border_width_all(1)
	plate.add_theme_stylebox_override("panel", plate_style)
	interface.add_child(plate)
	var header := Label.new()
	header.position = Vector2(12, 8)
	header.text = "Winter Crossing"
	header.add_theme_font_size_override("font_size", 12)
	header.add_theme_color_override("font_color", Color("#f2c780"))
	interface.add_child(header)
	var controls := Label.new()
	controls.position = Vector2(12, 23)
	controls.text = "WASD / arrows  Move     F11  Fullscreen"
	controls.add_theme_font_size_override("font_size", 9)
	controls.add_theme_color_override("font_color", Color("#e2ecf4"))
	interface.add_child(controls)
	prompt = Label.new()
	prompt.add_theme_font_size_override("font_size", 10)
	prompt.add_theme_color_override("font_color", Color("#f9e3b4"))
	prompt.add_theme_color_override("font_outline_color", Color("#152834"))
	prompt.add_theme_constant_override("outline_size", 4)
	prompt.hide()
	interface.add_child(prompt)
	dialogue = PanelContainer.new()
	dialogue.name = "Dialogue"
	interface.add_child(dialogue)
	dialogue.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue.offset_left = 12
	dialogue.offset_right = -12
	dialogue.offset_top = -76
	dialogue.offset_bottom = -10
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192f3b")
	style.border_color = Color("#a5c8d1")
	style.set_border_width_all(1)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 5
	style.content_margin_bottom = 4
	dialogue.add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 1)
	dialogue.add_child(content)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", Color("#f2c780"))
	content.add_child(title_label)
	dialogue_text = Label.new()
	dialogue_text.add_theme_font_size_override("font_size", 11)
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(dialogue_text)
	var footer := Label.new()
	footer.text = "E / Space  Continue     Esc  Close"
	footer.add_theme_font_size_override("font_size", 9)
	footer.add_theme_color_override("font_color", Color("#a5c8d1"))
	content.add_child(footer)
	dialogue.hide()

func _process(_delta: float) -> void:
	nearby = null
	var distance := 30.0
	for npc in villagers:
		var candidate := npc.position.distance_to(player.position)
		if candidate < distance:
			distance = candidate
			nearby = npc
	prompt.visible = nearby != null and speaker == null
	if prompt.visible:
		prompt.text = "E  Talk to " + nearby.display_name
		var point := get_viewport().get_canvas_transform() * nearby.global_position
		var width := prompt.get_theme_font("font").get_string_size(prompt.text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		prompt.position = (point + Vector2(-width / 2.0, -46)).round()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("fullscreen") and not event.is_echo():
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if speaker != null and event.is_action_pressed("ui_cancel"):
		end_dialogue()
	if not event.is_action_pressed("interact") or event.is_echo():
		return
	if speaker != null:
		line_index += 1
		if line_index == speaker.lines.size():
			end_dialogue()
		else:
			dialogue_text.text = speaker.lines[line_index]
	elif nearby != null:
		speaker = nearby
		speaker.begin_dialogue(player.position)
		player.in_dialogue = true
		line_index = 0
		title_label.text = speaker.display_name
		dialogue_text.text = speaker.lines[0]
		dialogue.show()

func end_dialogue() -> void:
	speaker.end_dialogue()
	speaker = null
	player.in_dialogue = false
	dialogue.hide()
