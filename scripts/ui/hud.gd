class_name GameHUD
extends CanvasLayer
## Persistent gameplay HUD displaying calendar, gold, rank, stamina, water, hotbar, and prompts.

signal journal_requested
signal pause_requested

var _day_label: Label
var _gold_label: Label
var _score_label: Label
var _goal_label: Label
var _stamina_bar: ProgressBar
var _stamina_text: Label
var _water_bar: ProgressBar
var _water_text: Label
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _notice_label: Label
var _notice_tween: Tween
var _hotbar_buttons: Array[Button] = []
var _seed_label: Label


func _ready() -> void:
	layer = 5
	_build_ui()
	GameManager.state_changed.connect(_refresh)
	GameManager.notification_pushed.connect(_on_notice)
	TimeManager.time_updated.connect(_on_time_updated)
	TimeManager.weather_changed.connect(_on_weather_changed)
	_refresh()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- TOP-LEFT STATUS PANEL ---
	var tl_panel := PanelContainer.new()
	tl_panel.position = Vector2(18, 16)
	tl_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.13, 0.09, 0.06, 0.88), Color(0.80, 0.62, 0.32), 10, 12))
	root.add_child(tl_panel)

	var tl_vbox := VBoxContainer.new()
	tl_vbox.add_theme_constant_override("separation", 6)
	tl_panel.add_child(tl_vbox)

	_day_label = Label.new()
	_day_label.add_theme_font_size_override("font_size", 17)
	_day_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.68))
	tl_vbox.add_child(_day_label)

	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 16)
	tl_vbox.add_child(stats_row)

	_gold_label = Label.new()
	_gold_label.add_theme_font_size_override("font_size", 16)
	_gold_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.25))
	stats_row.add_child(_gold_label)

	_score_label = Label.new()
	_score_label.add_theme_font_size_override("font_size", 15)
	_score_label.add_theme_color_override("font_color", Color(0.68, 0.96, 0.72))
	stats_row.add_child(_score_label)

	# Stamina Row
	var stam_row := HBoxContainer.new()
	stam_row.add_theme_constant_override("separation", 8)
	tl_vbox.add_child(stam_row)

	_stamina_text = Label.new()
	_stamina_text.custom_minimum_size = Vector2(115, 0)
	_stamina_text.add_theme_font_size_override("font_size", 13)
	stam_row.add_child(_stamina_text)

	_stamina_bar = _make_bar(Color(0.32, 0.80, 0.36))
	stam_row.add_child(_stamina_bar)

	var eat_btn := Button.new()
	eat_btn.text = "Eat [F]"
	eat_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_button(eat_btn)
	eat_btn.pressed.connect(func() -> void: GameManager.eat_best_edible())
	stam_row.add_child(eat_btn)

	# Water Row
	var wat_row := HBoxContainer.new()
	wat_row.add_theme_constant_override("separation", 8)
	tl_vbox.add_child(wat_row)

	_water_text = Label.new()
	_water_text.custom_minimum_size = Vector2(115, 0)
	_water_text.add_theme_font_size_override("font_size", 13)
	wat_row.add_child(_water_text)

	_water_bar = _make_bar(Color(0.28, 0.68, 0.96))
	wat_row.add_child(_water_bar)

	# --- TOP-RIGHT GOAL & MENU BUTTONS ---
	var tr_vbox := VBoxContainer.new()
	tr_vbox.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr_vbox.offset_left = -380
	tr_vbox.offset_top = 16
	tr_vbox.offset_right = -18
	tr_vbox.add_theme_constant_override("separation", 8)
	root.add_child(tr_vbox)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.add_theme_constant_override("separation", 8)
	tr_vbox.add_child(btn_row)

	var j_btn := Button.new()
	j_btn.text = "Journal [Tab]"
	j_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_button(j_btn)
	j_btn.pressed.connect(func() -> void: journal_requested.emit())
	btn_row.add_child(j_btn)

	var p_btn := Button.new()
	p_btn.text = "Menu [Esc]"
	p_btn.focus_mode = Control.FOCUS_NONE
	UITheme.style_button(p_btn)
	p_btn.pressed.connect(func() -> void: pause_requested.emit())
	btn_row.add_child(p_btn)

	var goal_panel := PanelContainer.new()
	goal_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.13, 0.09, 0.06, 0.85), Color(0.76, 0.58, 0.30), 10, 10))
	tr_vbox.add_child(goal_panel)

	_goal_label = Label.new()
	_goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_goal_label.add_theme_font_size_override("font_size", 13)
	_goal_label.add_theme_color_override("font_color", Color(0.96, 0.90, 0.78))
	goal_panel.add_child(_goal_label)

	# --- TOP-CENTER TOAST NOTIFICATION ---
	_notice_label = Label.new()
	_notice_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_notice_label.offset_top = 20
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.add_theme_font_size_override("font_size", 20)
	_notice_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.02))
	_notice_label.add_theme_constant_override("outline_size", 6)
	_notice_label.modulate.a = 0.0
	root.add_child(_notice_label)

	# --- BOTTOM CONTEXT PROMPT & HOTBAR ---
	var bot_vbox := VBoxContainer.new()
	bot_vbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_vbox.offset_top = -150
	bot_vbox.offset_bottom = -14
	bot_vbox.alignment = BoxContainer.ALIGNMENT_END
	bot_vbox.add_theme_constant_override("separation", 8)
	bot_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bot_vbox)

	var prompt_center := CenterContainer.new()
	prompt_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_vbox.add_child(prompt_center)

	_prompt_panel = PanelContainer.new()
	_prompt_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.10, 0.08, 0.06, 0.88), Color(0.95, 0.80, 0.35), 8, 8))
	_prompt_panel.visible = false
	prompt_center.add_child(_prompt_panel)

	_prompt_label = Label.new()
	_prompt_label.add_theme_font_size_override("font_size", 15)
	_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.78))
	_prompt_panel.add_child(_prompt_label)

	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_vbox.add_child(bar_center)

	var bar_panel := PanelContainer.new()
	bar_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.13, 0.09, 0.06, 0.92), Color(0.80, 0.62, 0.32), 10, 10))
	bar_center.add_child(bar_panel)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	bar_panel.add_child(hb)

	var tool_names: Array[String] = ["[1] Hoe", "[2] Water", "[3] Seeds", "[4] Harvest", "[5] Compost"]
	for i: int in range(tool_names.size()):
		var btn := Button.new()
		btn.text = tool_names[i]
		btn.custom_minimum_size = Vector2(118, 42)
		btn.focus_mode = Control.FOCUS_NONE
		var idx := i
		btn.pressed.connect(func() -> void:
			GameManager.selected_tool = idx
			AudioManager.play_sfx("hotbar_switch", 0.03, -8.0)
			_refresh()
		)
		hb.add_child(btn)
		_hotbar_buttons.append(btn)

	var seed_btn := Button.new()
	seed_btn.focus_mode = Control.FOCUS_NONE
	seed_btn.custom_minimum_size = Vector2(215, 42)
	UITheme.style_button(seed_btn)
	seed_btn.pressed.connect(func() -> void: GameManager.cycle_seed())
	hb.add_child(seed_btn)
	_seed_label = Label.new()
	_seed_label.visible = false
	# Reuse seed_btn text directly via reference
	seed_btn.name = "SeedCycleBtn"
	_seed_label = Label.new()


func _make_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(130, 18)
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.06, 0.04)
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_color
	fg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	return bar


func set_prompt(txt: String) -> void:
	if txt == "":
		_prompt_panel.visible = false
	else:
		_prompt_label.text = txt
		_prompt_panel.visible = true


func _on_time_updated(_h: float) -> void:
	_update_day_clock()


func _on_weather_changed(_r: bool) -> void:
	_update_day_clock()


func _update_day_clock() -> void:
	if _day_label:
		var weather := "Rainy (Auto-Water)" if TimeManager.is_rainy else "Sunny"
		_day_label.text = "Lengweny  |  Day %d  |  %s  |  %s" % [TimeManager.day, TimeManager.get_formatted_time(), weather]


func _refresh() -> void:
	_update_day_clock()
	_gold_label.text = "Gold: %dg" % GameManager.gold
	_score_label.text = "Prosperity: %d (%s)" % [GameManager.prosperity_score, GameManager.current_rank]

	_stamina_bar.max_value = GameManager.max_stamina
	_stamina_bar.value = GameManager.stamina
	_stamina_text.text = "Stamina: %d/%d" % [GameManager.stamina, GameManager.max_stamina]

	_water_bar.max_value = GameManager.water_capacity
	_water_bar.value = GameManager.water_charges
	_water_text.text = "Water: %d/%d" % [GameManager.water_charges, GameManager.water_capacity]

	for i: int in range(_hotbar_buttons.size()):
		var btn: Button = _hotbar_buttons[i]
		UITheme.style_button(btn, i == GameManager.selected_tool)
		if i == GameManager.Tool.FERTILIZER:
			btn.text = "[5] Compost (%d)" % GameManager.get_item_count("fertilizer")

	var seed_btn := find_child("SeedCycleBtn", true, false) as Button
	if seed_btn:
		GameManager.ensure_valid_selected_seed()
		var s_name := GameCatalog.get_item_name(GameManager.selected_seed_id).replace(" Seeds", "")
		var s_cnt := GameManager.get_item_count(GameManager.selected_seed_id)
		seed_btn.text = "Seed [Q]: %s (%d)" % [s_name, s_cnt]

	_goal_label.text = _get_current_goal_text()


func _get_current_goal_text() -> String:
	if not GameManager.zone2_unlocked:
		return "Goal: Grow & sell crops, then repair the eastern Riverbend Bridge (150g or 250 Prosperity)."
	elif not GameManager.windmill_repaired:
		return "Goal: Visit Maya's Market & repair the Old Windmill (100g or 400 Prosperity)."
	elif not GameManager.zone3_unlocked:
		return "Goal: Fulfill Orders & craft Artisan Goods to unlock Whispering Orchard (200g or 800 Prosperity)."
	elif GameManager.completed_bundles.size() < 4:
		return "Goal: Restore the Ancient Harvest Shrine (%d/4 Bundles complete)." % GameManager.completed_bundles.size()
	return "S-Rank Valley Steward! Enjoy endless farming across Sunseed Valley."


func _on_notice(text: String, color: Color) -> void:
	_notice_label.text = text
	_notice_label.modulate = color
	_notice_label.modulate.a = 1.0
	if _notice_tween:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(2.0)
	_notice_tween.tween_property(_notice_label, "modulate:a", 0.0, 0.9)
