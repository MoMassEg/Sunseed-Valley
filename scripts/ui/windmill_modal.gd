class_name WindmillModal
extends CanvasLayer
## Artisan crafting modal converting harvested crops and milk into high-value goods.

signal closed

var _list: VBoxContainer


func _ready() -> void:
	layer = 15
	visible = false
	var frame := UITheme.create_modal_frame(self, "Riverbend Windmill — Artisan Crafting", Vector2(720, 480), _close)
	var vbox: VBoxContainer = frame["vbox"]

	var sub := Label.new()
	sub.text = "Process raw produce into valuable village goods for Orders, Shipping, and the Solstice Shrine."
	sub.add_theme_color_override("font_color", Color(0.9, 0.86, 0.76))
	vbox.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_list)


func open() -> void:
	visible = true
	AudioManager.play_sfx("ui_open")
	_populate()


func _populate() -> void:
	for c: Node in _list.get_children():
		c.queue_free()

	for rec: Dictionary in GameCatalog.get_recipes():
		var inputs: Dictionary = rec["inputs"]
		var can_craft := GameManager.has_items(inputs)
		var req_parts: Array[String] = []
		for k: String in inputs:
			var need := int(inputs[k])
			var have := GameManager.get_item_count(k)
			req_parts.append("%s (%d/%d)" % [GameCatalog.get_item_name(k), have, need])

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = "%s (Sells %dg) — Needs: %s | Owned: %d" % [
			rec["name"], int(rec["sell"]), ", ".join(req_parts), GameManager.get_item_count(str(rec["output"]))
		]
		row.add_child(lbl)

		var btn := Button.new()
		btn.text = "Craft"
		btn.disabled = not can_craft
		UITheme.style_button(btn, can_craft)
		var rid := str(rec["id"])
		btn.pressed.connect(func() -> void:
			GameManager.try_craft_recipe(rid)
			_populate()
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
