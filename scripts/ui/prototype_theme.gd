extends RefCounted

static func surface(fill: String, edge: String, radius: int = 6) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(edge)
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 18
	theme.set_color("font_color", "Label", Color("#ded8cc"))
	theme.set_color("font_color", "Button", Color("#ded8cc"))
	theme.set_color("font_hover_color", "Button", Color("#fff1ce"))
	theme.set_color("font_disabled_color", "Button", Color("#81858d"))
	theme.set_stylebox("normal", "Button", surface("#252b34", "#53535a"))
	theme.set_stylebox("hover", "Button", surface("#39352e", "#c7a76b"))
	theme.set_stylebox("pressed", "Button", surface("#51432e", "#e1bc78"))
	theme.set_stylebox("disabled", "Button", surface("#20242b", "#383d45"))
	var focus := surface("#00000000", "#e1bc78")
	focus.set_border_width_all(2)
	theme.set_stylebox("focus", "Button", focus)
	theme.set_stylebox("panel", "PanelContainer", surface("#1c222b", "#41454d"))
	return theme
