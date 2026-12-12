class_name ShopModal
extends CanvasLayer
## Maya's Seed Shop, Gear Upgrades, and Daily Village Order Board modal.

signal closed

var _tabs: TabContainer
var _gold_lbl: Label
var _seeds_list: VBoxContainer
var _upgrades_list: VBoxContainer
var _orders_list: VBoxContainer


func _ready() -> void:
	layer = 15
	visible = false
	_build_ui()
	GameManager.state_changed.connect(_refresh_if_visible)


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 520)
	panel.add_theme_stylebox_override("panel", UITheme.make_panel_style())
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = "Maya's Riverbend Market & Order Board"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	header.add_child(title)

	_gold_lbl = Label.new()
	_gold_lbl.add_theme_font_size_override("font_size", 18)
	_gold_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	header.add_child(_gold_lbl)

	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_tabs)

	_seeds_list = _make_scroll_tab("Seeds & Supplies")
	_upgrades_list = _make_scroll_tab("Gear Upgrades")
	_orders_list = _make_scroll_tab("Daily Village Orders")

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	vbox.add_child(foot)

	var sell_btn := Button.new()
	sell_btn.text = "Sell All Harvested Produce"
	UITheme.style_button(sell_btn, true)
	sell_btn.pressed.connect(func() -> void:
		GameManager.sell_all_produce()
		_populate()
	)
	foot.add_child(sell_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(spacer)

	var close_btn := Button.new()
	close_btn.text = "Close [Esc]"
	UITheme.style_button(close_btn)
	close_btn.pressed.connect(_close)
	foot.add_child(close_btn)


func _make_scroll_tab(tab_title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = tab_title
	_tabs.add_child(scroll)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	scroll.add_child(vb)
	return vb


func open(initial_tab: int = 0) -> void:
	visible = true
	_tabs.current_tab = clampi(initial_tab, 0, 2)
	AudioManager.play_sfx("ui_open")
	_populate()


func _refresh_if_visible() -> void:
	if visible:
		_populate()


func _populate() -> void:
	_gold_lbl.text = "Gold: %dg   " % GameManager.gold
	_clear(_seeds_list)
	_clear(_upgrades_list)
	_clear(_orders_list)

	# 1. Seeds & Fertilizer
	for crop: CropData in GameCatalog.get_crops().values():
		var unlocked := (crop.unlock_zone == 1) or (crop.unlock_zone == 2 and GameManager.zone2_unlocked) or (crop.unlock_zone == 3 and GameManager.zone3_unlocked)
		var row := _make_row()
		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var regrow_txt := " (Regrows)" if crop.regrows else ""
		var owned := GameManager.get_item_count(crop.seed_id)
		if unlocked:
			info.text = "%s Seeds — %dg | Grows in %dd%s | Sells %dg | Owned: %d" % [crop.display_name, crop.seed_cost, crop.days_to_grow, regrow_txt, crop.sell_price, owned]
		else:
			info.text = "%s Seeds — Unlocks in Zone %d" % [crop.display_name, crop.unlock_zone]
			info.add_theme_color_override("font_color", Color(0.6, 0.55, 0.5))
		row.add_child(info)

		var buy_btn := Button.new()
		buy_btn.text = "Buy 1 (%dg)" % crop.seed_cost
		buy_btn.disabled = (not unlocked) or (GameManager.gold < crop.seed_cost)
		UITheme.style_button(buy_btn, true)
		var sid := crop.seed_id
		var cost := crop.seed_cost
		buy_btn.pressed.connect(func() -> void: _buy_item(sid, cost, 1))
		row.add_child(buy_btn)

		var buy5 := Button.new()
		buy5.text = "x5"
		buy5.disabled = (not unlocked) or (GameManager.gold < crop.seed_cost * 5)
		UITheme.style_button(buy5)
		buy5.pressed.connect(func() -> void: _buy_item(sid, cost * 5, 5))
		row.add_child(buy5)
		_seeds_list.add_child(row)

	# Compost item
	var fert_row := _make_row()
	var fert_lbl := Label.new()
	fert_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fert_lbl.text = "Rich Compost — 18g | Instantly boosts crop +1 growth stage | Owned: %d" % GameManager.get_item_count("fertilizer")
	fert_row.add_child(fert_lbl)
	var fert_btn := Button.new()
	fert_btn.text = "Buy 1 (18g)"
	fert_btn.disabled = GameManager.gold < 18
	UITheme.style_button(fert_btn, true)
	fert_btn.pressed.connect(func() -> void: _buy_item("fertilizer", 18, 1))
	fert_row.add_child(fert_btn)
	_seeds_list.add_child(fert_row)

	# 2. Upgrades
	for upg: Dictionary in GameCatalog.get_upgrades():
		var uid := str(upg["id"])
		var owned := GameManager.purchased_upgrades.has(uid)
		var u_cost := int(upg["cost"])
		var row := _make_row()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = "%s — %s" % [upg["name"], upg["desc"]]
		row.add_child(lbl)
		var btn := Button.new()
		btn.text = "Owned" if owned else "Buy (%dg)" % u_cost
		btn.disabled = owned or (GameManager.gold < u_cost)
		UITheme.style_button(btn, not owned)
		btn.pressed.connect(func() -> void:
			GameManager.buy_upgrade(uid)
			_populate()
		)
		row.add_child(btn)
		_upgrades_list.add_child(row)

	# 3. Daily Orders
	for i: int in range(GameManager.active_orders.size()):
		var o: Dictionary = GameManager.active_orders[i]
		var req_item := str(o["item"])
		var req_qty := int(o["qty"])
		var done := bool(o["completed"])
		var have := GameManager.get_item_count(req_item)
		var row := _make_row()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s — Needs %dx %s (Have %d) | Reward: %dg + 150 Prosperity" % [o["title"], req_qty, GameCatalog.get_item_name(req_item), have, int(o["bonus_gold"])]
		row.add_child(lbl)

		var btn := Button.new()
		btn.text = "Completed" if done else "Deliver"
		btn.disabled = done or (have < req_qty)
		UITheme.style_button(btn, (not done) and (have >= req_qty))
		var idx := i
		btn.pressed.connect(func() -> void:
			GameManager.try_complete_order(idx)
			_populate()
		)
		row.add_child(btn)
		_orders_list.add_child(row)


func _buy_item(item_id: String, cost: int, qty: int) -> void:
	if not GameManager.spend_gold(cost):
		AudioManager.play_sfx("action_error")
		return
	GameManager.add_item(item_id, qty)
	if item_id.ends_with("_seed"):
		GameManager.selected_seed_id = item_id
	AudioManager.play_sfx("coin_sell")
	_populate()


func _make_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	return row


func _clear(container: Node) -> void:
	for c: Node in container.get_children():
		c.queue_free()


func _close() -> void:
	visible = false
	AudioManager.play_sfx("ui_close")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()
