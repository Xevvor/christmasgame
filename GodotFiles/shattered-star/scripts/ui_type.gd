extends RefCounted

const FONT := preload("res://art/dialogue/IBMPlexSans.ttf")

static func apply(item: Label, size: int) -> void:
	item.add_theme_font_override("font", FONT)
	item.add_theme_font_size_override("font_size", size)
	item.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
