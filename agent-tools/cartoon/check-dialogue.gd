extends SceneTree
## Validate shipped sentences with the same renderer and available width as gameplay.

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func require(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func run() -> void:
	var game = load("res://crossing_display.tscn").instantiate()
	root.add_child(game)
	await process_frame
	audit_area(game.area)
	var plaque = game.area.dialogue
	require(plaque.split_sentences("Ji rado, pvz. šukę. „Ar ji šilta?“ Taip… Paimk!").size() == 4,
		"Abbreviations, quotes and ellipses should preserve sentence boundaries.")
	require(plaque.split_sentences("Na… gal ji dar šilta.").size() == 1,
		"An ellipsis followed by a continuation belongs to the same sentence.")
	plaque.paginate("Šilta. Spindi!\nPaimk ją.", &"happy")
	require(plaque.pages == ["Šilta. Spindi!", "Paimk ją."], "Short sentences should pack within each paragraph.")
	require(plaque.page_expressions == [&"happy", &"happy"], "Every page should inherit the source expression.")
	await game.travel("res://winter_crossing.tscn", &"west")
	audit_area(game.area)
	await game.travel("res://forest_outskirts.tscn", &"west")
	audit_area(game.area)
	game.queue_free()
	await process_frame
	print("Dialogue validation: %d failures." % failures)
	quit(failures)

func audit_area(area: Node) -> void:
	var plaque = area.dialogue
	for speaker in area.villagers:
		var branches: Array = speaker.branches.values() if not speaker.branches.is_empty() else [{"lines": speaker.lines}]
		for branch in branches:
			for line: String in branch.lines:
				for paragraph in line.split("\n", false):
					for sentence in plaque.split_sentences(paragraph):
						require(plaque.fits_page(plaque.wrap_text(sentence)),
							"%s has an oversized sentence: %s" % [speaker.display_name, sentence])
