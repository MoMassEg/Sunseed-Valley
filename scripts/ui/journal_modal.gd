class_name JournalModal
extends CanvasLayer
## Tabbed player journal showing Inventory, Crop Almanac, Daily Orders, and Lore Tablets.

signal closed

var _tabs: TabContainer
var _inv_list: VBoxContainer
var _almanac_list: VBoxContainer
var _orders_list: VBoxContainer
var _lore_list: VBoxContainer


func _ready() -> void:
	layer = 15
	visible = false
	var frame := UITheme.create_modal_frame(self, "Lengweny's Journal", Vector2(760, 520), _close)
	var vbox: VBoxContainer = frame["vbox"]

	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_tabs)

	_inv_list = _make_tab("Inventory & Backpack")
	_almanac_list = _make_tab("Crop Almanac")
	_orders_list = _make_tab("Active Orders")
	_lore_list = _make_tab("Valley Lore")


func _make_tab(tab_name: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = tab_name
	_tabs.add_child(scroll)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	scroll.add_child(vb)
	return vb


func open(tab_idx: int = 0) -> void:
	visible = true
	_tabs.current_tab = clampi(tab_idx, 0, 3)
	AudioManager.play_sfx("ui_open")
	_populate()


func _populate() -> void:
	_clear(_inv_list)
	_clear(_almanac_list)
	_clear(_orders_list)
	_clear(_lore_list)

	# 1. Inventory
	var items := GameCatalog.get_items()
	if GameManager.inventory.is_empty():
		_add_info(_inv_list, "Your backpack is empty.")
	else:
		for item_id: String in GameManager.inventory:
			var count := GameManager.get_item_count(item_id)
			if count <= 0:
				continue
			var meta: Dictionary = items.get(item_id, {"name": item_id.capitalize(), "sell": 5, "stamina": 0, "category": "misc"})
			var row := HBoxContainer.new()
			var lbl := Label.new()
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.text = "%s x%d  (Value: %dg each)" % [meta["name"], count, int(meta["sell"])]
			row.add_child(lbl)

			var stam := int(meta.get("stamina", 0))
			if stam > 0 and str(meta.get("category", "")) in ["crop", "artisan", "animal"]:
				var eat_btn := Button.new()
				eat_btn.text = "Eat (+%d Stamina)" % stam
				UITheme.style_button(eat_btn, true)
				var iid := item_id
				eat_btn.pressed.connect(func() -> void:
					GameManager.remove_item(iid, 1)
					GameManager.restore_stamina(stam)
					AudioManager.play_sfx("forage_pop")
					_populate()
				)
				row.add_child(eat_btn)
			_inv_list.add_child(row)

	# 2. Almanac
	_add_info(_almanac_list, "Discovered Produce & Artisan Goods: %d / 16 (+200 Prosperity each)" % GameManager.discovered_items.size())
	for item_id: String in items:
		var cat: String = str(items[item_id]["category"])
		if not (cat in ["crop", "artisan", "animal"]):
			continue
		var found := GameManager.discovered_items.has(item_id)
		var txt := "✓ %s (%s) — Value %dg" % [items[item_id]["name"], cat.capitalize(), int(items[item_id]["sell"])] if found else "??? (Undiscovered %s)" % cat.capitalize()
		var lbl := _add_info(_almanac_list, txt)
		lbl.add_theme_color_override("font_color", Color(0.65, 1.0, 0.72) if found else Color(0.6, 0.56, 0.5))

	# 3. Orders
	_add_info(_orders_list, "Deliver Orders at Maya's Market Stand or Order Board in Zone 2:")
	for o: Dictionary in GameManager.active_orders:
		var req_item := str(o["item"])
		var req_qty := int(o["qty"])
		var have := GameManager.get_item_count(req_item)
		var status := "[COMPLETED]" if bool(o["completed"]) else "[Have %d/%d]" % [have, req_qty]
		_add_info(_orders_list, "• %s: %dx %s -> %dg + 150 Prosperity %s" % [o["title"], req_qty, GameCatalog.get_item_name(req_item), int(o["bonus_gold"]), status])

	# 4. Lore Tablets
	var all_lore := GameCatalog.get_lore_tablets()
	_add_info(_lore_list, "Valley Lore Tablets Found: %d / %d" % [GameManager.unlocked_lore_ids.size(), all_lore.size()])
	for lid: String in all_lore:
		var entry: Dictionary = all_lore[lid]
		if GameManager.unlocked_lore_ids.has(lid):
			_add_info(_lore_list, "\n[%s] (%s)\n%s" % [entry["title"], entry["zone"], entry["text"]])
		else:
			var l := _add_info(_lore_list, "• Undiscovered Tablet in %s" % entry["zone"])
			l.add_theme_color_override("font_color", Color(0.6, 0.56, 0.5))


func _add_info(container: Node, txt: String) -> Label:
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.text = txt
	container.add_child(lbl)
	return lbl


func _clear(container: Node) -> void:
	for c: Node in container.get_children():
		c.queue_free()


func _close() -> void:
	visible = false
	AudioManager.play_sfx("ui_close")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause") or event.is_action_pressed("toggle_journal")):
		get_viewport().set_input_as_handled()
		_close()
