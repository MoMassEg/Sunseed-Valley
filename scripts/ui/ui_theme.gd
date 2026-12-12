class_name UITheme
extends RefCounted
## Shared cozy wooden-parchment UI style builders used across HUD and modal screens.


static func make_panel_style(bg: Color = Color(0.14, 0.10, 0.07, 0.94), border: Color = Color(0.76, 0.58, 0.30, 0.9), radius: int = 12, pad: int = 16) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	sb.shadow_size = 6
	return sb


static func make_button_style(bg: Color = Color(0.28, 0.20, 0.13), border: Color = Color(0.84, 0.65, 0.34), radius: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


static func style_button(btn: Button, accent: bool = false) -> void:
	var normal_bg := Color(0.30, 0.48, 0.22) if accent else Color(0.26, 0.19, 0.13)
	var hover_bg := Color(0.38, 0.58, 0.28) if accent else Color(0.36, 0.26, 0.17)
	var press_bg := Color(0.22, 0.36, 0.16) if accent else Color(0.18, 0.13, 0.09)
	var border := Color(0.95, 0.80, 0.38) if accent else Color(0.78, 0.60, 0.32)

	btn.add_theme_stylebox_override("normal", make_button_style(normal_bg, border))
	btn.add_theme_stylebox_override("hover", make_button_style(hover_bg, Color(1.0, 0.88, 0.48)))
	btn.add_theme_stylebox_override("pressed", make_button_style(press_bg, border))
	btn.add_theme_stylebox_override("disabled", make_button_style(Color(0.18, 0.15, 0.13, 0.65), Color(0.4, 0.35, 0.28, 0.6)))
	btn.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.92))
	btn.add_theme_color_override("font_disabled_color", Color(0.6, 0.56, 0.5))


static func create_modal_frame(owner_layer: CanvasLayer, title_text: String, min_size: Vector2, on_close: Callable) -> Dictionary:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.56)
	owner_layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = min_size
	panel.add_theme_stylebox_override("panel", make_panel_style())
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = title_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Close [Esc]"
	style_button(close_btn)
	close_btn.pressed.connect(on_close)
	header.add_child(close_btn)

	return {"vbox": vbox, "title": title, "header": header}

