class_name DialogueBox
extends CanvasLayer
## Modal NPC and Lore Tablet dialogue reader with multi-page advancement.

signal closed

var _speaker_label: Label
var _body_label: RichTextLabel
var _next_btn: Button
var _pages: Array[String] = []
var _page_idx: int = 0


func _ready() -> void:
	layer = 15
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.35)
	add_child(dim)

	var anchor := Control.new()
	anchor.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	anchor.offset_top = -245
	anchor.offset_bottom = -28
	dim.add_child(anchor)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	anchor.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 190)
	panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.14, 0.10, 0.07, 0.96), Color(0.90, 0.72, 0.38), 14, 20))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	_speaker_label = Label.new()
	_speaker_label.add_theme_font_size_override("font_size", 21)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.38))
	vbox.add_child(_speaker_label)

	_body_label = RichTextLabel.new()
	_body_label.custom_minimum_size = Vector2(730, 88)
	_body_label.fit_content = false
	_body_label.add_theme_font_size_override("normal_font_size", 17)
	_body_label.add_theme_color_override("default_color", Color(0.96, 0.93, 0.86))
	vbox.add_child(_body_label)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(foot)

	_next_btn = Button.new()
	_next_btn.text = "Next [Space / E]"
	UITheme.style_button(_next_btn, true)
	_next_btn.pressed.connect(_advance)
	foot.add_child(_next_btn)


func open_dialogue(speaker: String, pages: Array[String]) -> void:
	_speaker_label.text = speaker
	_pages = pages
	_page_idx = 0
	visible = true
	AudioManager.play_sfx("ui_open")
	_show_page()


func _show_page() -> void:
	if _page_idx >= _pages.size():
		_close()
		return
	_body_label.text = _pages[_page_idx]
	_next_btn.text = "Close [E]" if _page_idx == _pages.size() - 1 else "Next (%d/%d) [E]" % [_page_idx + 1, _pages.size()]
	AudioManager.play_sfx("dialogue_blip", 0.08, -8.0)


func _advance() -> void:
	_page_idx += 1
	_show_page()


func _close() -> void:
	visible = false
	AudioManager.play_sfx("ui_close")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if event.is_action_pressed("pause"):
			_close()
		else:
			_advance()
