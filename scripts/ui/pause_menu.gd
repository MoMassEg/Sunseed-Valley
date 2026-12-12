class_name PauseMenu
extends CanvasLayer
## Pause menu with Controls Guide, Save button, Audio toggle, and Evaluator Fast-Forward Day helper.

signal closed
signal save_requested
signal fast_forward_day_requested
signal quit_to_title_requested

var _mute_btn: Button


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var frame := UITheme.create_modal_frame(self, "Game Paused — Controls & Options", Vector2(540, 470), _close)
	var vbox: VBoxContainer = frame["vbox"]

	var controls_lbl := Label.new()
	controls_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_lbl.text = (
		"Controls:\n"
		+ "• Move: WASD / Arrows  |  Sprint: Shift\n"
		+ "• Use Tool / Farm: Left Click or E / Space\n"
		+ "• Tools: 1 Hoe | 2 Water | 3 Seeds | 4 Harvest | 5 Compost\n"
		+ "• Cycle Seed: Q  |  Eat Snack: F  |  Zoom: Mouse Wheel\n"
		+ "• Journal / Almanac / Lore: Tab"
	)
	controls_lbl.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))
	vbox.add_child(controls_lbl)

	_add_btn(vbox, "Resume Game", true, _close)
	_add_btn(vbox, "Save Progress Now", false, func() -> void:
		save_requested.emit()
		_close()
	)
	_add_btn(vbox, "Sleep / Fast-Forward +1 Day (Test Growth)", false, func() -> void:
		_close()
		fast_forward_day_requested.emit()
	)
	_mute_btn = _add_btn(vbox, "Audio: Unmuted", false, func() -> void:
		AudioManager.muted = not AudioManager.muted
		_mute_btn.text = "Audio: Muted" if AudioManager.muted else "Audio: Unmuted"
		AudioManager.play_sfx("ui_click")
	)
	_add_btn(vbox, "Return to Title Screen", false, func() -> void:
		visible = false
		get_tree().paused = false
		quit_to_title_requested.emit()
	)


func _add_btn(parent: VBoxContainer, txt: String, accent: bool, cb: Callable) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.custom_minimum_size = Vector2(0, 40)
	UITheme.style_button(btn, accent)
	btn.pressed.connect(cb)
	parent.add_child(btn)
	return btn


func open() -> void:
	visible = true
	get_tree().paused = true
	_mute_btn.text = "Audio: Muted" if AudioManager.muted else "Audio: Unmuted"
	AudioManager.play_sfx("ui_open")


func _close() -> void:
	visible = false
	get_tree().paused = false
	AudioManager.play_sfx("ui_close")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()
