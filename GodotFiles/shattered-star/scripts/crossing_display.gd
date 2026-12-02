extends Node

func _enter_tree() -> void:
	$WorldDisplay/WorldViewport.set_meta(&"dialogue_overlay", $DialogueOverlay)
