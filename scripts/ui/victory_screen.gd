class_name VictoryScreen
extends CanvasLayer
## Solstice Festival celebration overlay shown when all 4 Harvest Shrine Bundles are restored.

signal continue_playing
signal return_to_title

var _stats_lbl: Label


func _ready() -> void:
	layer = 25
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.03, 0.02, 0.72)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 420)
	panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.14, 0.10, 0.06, 0.97), Color(1.0, 0.85, 0.35), 16, 26))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "THE SOLSTICE BELL RINGS!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Congratulations, Lengweny! You restored Sunseed Valley, rebuilt the Windmill, united the village, and completed the Ancient Harvest Shrine!"
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(sub)

	_stats_lbl = Label.new()
	_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_lbl.add_theme_font_size_override("font_size", 18)
	_stats_lbl.add_theme_color_override("font_color", Color(0.75, 1.0, 0.76))
	vbox.add_child(_stats_lbl)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 16)
	vbox.add_child(btns)

	var cont_btn := Button.new()
	cont_btn.text = "Continue Endless Farming"
	UITheme.style_button(cont_btn, true)
	cont_btn.pressed.connect(func() -> void:
		visible = false
		AudioManager.play_sfx("ui_click")
		continue_playing.emit()
	)
	btns.add_child(cont_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Return to Title"
	UITheme.style_button(menu_btn)
	menu_btn.pressed.connect(func() -> void:
		visible = false
		AudioManager.play_sfx("ui_click")
		return_to_title.emit()
	)
	btns.add_child(menu_btn)


func open() -> void:
	visible = true
	_stats_lbl.text = (
		"Final Rank: %s\n"
		+ "Prosperity Score: %d\n"
		+ "Days Elapsed: %d  |  Total Gold Earned: %dg\n"
		+ "Village Orders Completed: %d  |  Almanac: %d / 16  |  Lore: %d / 4"
	) % [
		GameManager.current_rank,
		GameManager.prosperity_score,
		TimeManager.day,
		GameManager.total_gold_earned,
		GameManager.orders_completed,
		GameManager.discovered_items.size(),
		GameManager.unlocked_lore_ids.size()
	]
