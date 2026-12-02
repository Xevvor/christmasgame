extends RefCounted

const FONT := preload("res://art/dialogue/IBMPlexSans.ttf")
static var raster_fonts: Dictionary = {}

static func raster(layout_scale := 1.0, density := 2.0) -> FontFile:
	var oversample := layout_scale * density
	if not raster_fonts.has(oversample):
		var face := FONT.duplicate() as FontFile
		face.oversampling = oversample
		face.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		raster_fonts[oversample] = face
	return raster_fonts[oversample]

static func apply(item: Label, size: int) -> void:
	item.add_theme_font_override("font", raster())
	item.add_theme_font_size_override("font_size", size)
	item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
