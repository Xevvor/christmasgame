extends Node2D

const Player := preload("res://scripts/player.gd")
const Villager := preload("res://scripts/villager.gd")
const WindTree := preload("res://scripts/wind_tree.gd")
const PLAYER_ART := preload("res://art/cartoon/traveler.png")
const ELIN_ART := preload("res://art/cartoon/elin.png")
const MIKA_ART := preload("res://art/cartoon/mika.png")
const PINES := [preload("res://art/pine.png"), preload("res://art/spruce.png")]
const SHRUB := preload("res://art/shrub.png")
const ROCK := preload("res://art/rock.png")
const LANTERN := preload("res://art/lantern.png")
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
	var trees := [Vector2(32, 126), Vector2(61, 110), Vector2(105, 88), Vector2(124, 125),
		Vector2(174, 89), Vector2(213, 104), Vector2(261, 83), Vector2(298, 112),
		Vector2(351, 86), Vector2(414, 105), Vector2(445, 83), Vector2(482, 125),
		Vector2(545, 99), Vector2(588, 123), Vector2(622, 95), Vector2(26, 255),
		Vector2(63, 273), Vector2(103, 241), Vector2(144, 300), Vector2(186, 253),
		Vector2(218, 278), Vector2(267, 252), Vector2(301, 295), Vector2(374, 272),
		Vector2(413, 241), Vector2(463, 271), Vector2(504, 247), Vector2(549, 296),
		Vector2(585, 254), Vector2(624, 276), Vector2(80, 352), Vector2(248, 363),
		Vector2(398, 349), Vector2(563, 361), Vector2(144, 46), Vector2(381, 37)]
	for i in range(trees.size()):
		var tree := WindTree.new()
		tree.name = "Pine%02d" % (i + 1)
		tree.position = trees[i]
		tree.phase = i * 0.77
		tree.plant(PINES[i % 2])
		world.add_child(tree)
	for point in [Vector2(140, 180), Vector2(270, 153), Vector2(428, 198), Vector2(543, 168)]:
		place_prop(LANTERN, point, 4)
	for point in [Vector2(80, 163), Vector2(168, 237), Vector2(232, 128),
		Vector2(323, 224), Vector2(360, 127), Vector2(533, 221), Vector2(605, 224),
		Vector2(331, 336), Vector2(116, 324)]:
		place_prop(SHRUB, point, 0)
	for point in [Vector2(55, 215), Vector2(151, 147), Vector2(242, 219),
		Vector2(310, 161), Vector2(388, 232), Vector2(576, 152), Vector2(465, 331)]:
		place_prop(ROCK, point, 4)
	add_villager("Elin", ELIN_ART, Vector2(218, 166),
		["Welcome to Winter Crossing. You picked a quiet morning.", "Follow the lanterns. They keep the old road visible after a snowfall."])
	var mika := add_villager("Mika", MIKA_ART, Vector2(342, 183),
		["I'm checking the lanterns before the next flurry.", "The spruce by the bend always catches the first snow."])
	mika.route = [Vector2(374, 177), Vector2(405, 178), Vector2(401, 212), Vector2(350, 211), Vector2(342, 183)]
	player = Player.new()
	player.name = "Player"
	player.position = Vector2(191, 191)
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
	prop.offset = Vector2(-floorf(texture.get_width() / 2.0), -texture.get_height() + 2)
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
