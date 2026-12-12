class_name ShrineModal
extends CanvasLayer
## Ancient Harvest Shrine restoration modal tracking the 4 Solstice Bundles.

signal closed

var _progress_lbl: Label
var _list: VBoxContainer


func _ready() -> void:
	layer = 15
	visible = false
	var frame := UITheme.create_modal_frame(self, "Ancient Harvest Shrine — Solstice Bundles", Vector2(740, 480), _close)
	var vbox: VBoxContainer = frame["vbox"]

	_progress_lbl = Label.new()
	_progress_lbl.add_theme_font_size_override("font_size", 16)
	_progress_lbl.add_theme_color_override("font_color", Color(0.72, 0.96, 0.72))
	vbox.add_child(_progress_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 12)
	scroll.add_child(_list)


func open() -> void:
	visible = true
	AudioManager.play_sfx("ui_open")
	_populate()


func _populate() -> void:
	for c: Node in _list.get_children():
		c.queue_free()

	var bundles := GameCatalog.get_shrine_bundles()
	_progress_lbl.text = "Restored Bundles: %d / %d  (Complete all 4 to ring the Festival Bell!)" % [GameManager.completed_bundles.size(), bundles.size()]

	for b: Dictionary in bundles:
		var bid := str(b["id"])
		var done := GameManager.completed_bundles.has(bid)
		var reqs: Dictionary = b["requirements"]
		var can_offer := (not done) and GameManager.has_items(reqs)

		var req_parts: Array[String] = []
		for k: String in reqs:
			req_parts.append("%s (%d/%d)" % [GameCatalog.get_item_name(k), GameManager.get_item_count(k), int(reqs[k])])

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = "%s (+%d Prosperity)\n   Offerings: %s" % [b["name"], int(b["reward_prosperity"]), ", ".join(req_parts)]
		if done:
			lbl.add_theme_color_override("font_color", Color(0.65, 1.0, 0.68))
		row.add_child(lbl)

		var btn := Button.new()
		btn.text = "Restored" if done else "Offer Bundle"
		btn.disabled = done or not can_offer
		UITheme.style_button(btn, can_offer)
		btn.pressed.connect(func() -> void:
			GameManager.try_deliver_bundle(bid)
			_populate()
			if GameManager.victory_triggered:
				_close()
		)
		row.add_child(btn)
		_list.add_child(row)


func _close() -> void:
	visible = false
	AudioManager.play_sfx("ui_close")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()
