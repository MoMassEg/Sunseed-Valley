extends Node
## JSON save/load manager persisting player progress, unlocks, and 3D soil plot states.

const SAVE_PATH := "user://sunseed_save.json"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(farm_grid: Node = null) -> bool:
	var data: Dictionary = {
		"version": 1,
		"day": TimeManager.day,
		"hour": TimeManager.hour,
		"is_rainy": TimeManager.is_rainy,
		"gold": GameManager.gold,
		"total_gold_earned": GameManager.total_gold_earned,
		"orders_completed": GameManager.orders_completed,
		"stamina": GameManager.stamina,
		"max_stamina": GameManager.max_stamina,
		"water_charges": GameManager.water_charges,
		"water_capacity": GameManager.water_capacity,
		"selected_seed_id": GameManager.selected_seed_id,
		"inventory": GameManager.inventory,
		"discovered_items": GameManager.discovered_items,
		"purchased_upgrades": GameManager.purchased_upgrades,
		"zone2_unlocked": GameManager.zone2_unlocked,
		"zone3_unlocked": GameManager.zone3_unlocked,
		"windmill_repaired": GameManager.windmill_repaired,
		"cow_milked_today": GameManager.cow_milked_today,
		"victory_triggered": GameManager.victory_triggered,
		"active_orders": GameManager.active_orders,
		"unlocked_lore_ids": GameManager.unlocked_lore_ids,
		"completed_bundles": GameManager.completed_bundles,
		"plots": farm_grid.serialize_plots() if farm_grid and farm_grid.has_method("serialize_plots") else {}
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return true


func load_game(farm_grid: Node = null) -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed

	TimeManager.day = int(d.get("day", 1))
	TimeManager.hour = float(d.get("hour", TimeManager.START_HOUR))
	TimeManager.is_rainy = bool(d.get("is_rainy", false))

	GameManager.gold = int(d.get("gold", 80))
	GameManager.total_gold_earned = int(d.get("total_gold_earned", 0))
	GameManager.orders_completed = int(d.get("orders_completed", 0))
	GameManager.stamina = int(d.get("stamina", 40))
	GameManager.max_stamina = int(d.get("max_stamina", 40))
	GameManager.water_charges = int(d.get("water_charges", 12))
	GameManager.water_capacity = int(d.get("water_capacity", 12))
	GameManager.selected_seed_id = str(d.get("selected_seed_id", "wheat_seed"))

	GameManager.inventory = d.get("inventory", {}).duplicate()
	GameManager.discovered_items = _to_string_array(d.get("discovered_items", []))
	GameManager.purchased_upgrades = _to_string_array(d.get("purchased_upgrades", []))
	GameManager.zone2_unlocked = bool(d.get("zone2_unlocked", false))
	GameManager.zone3_unlocked = bool(d.get("zone3_unlocked", false))
	GameManager.windmill_repaired = bool(d.get("windmill_repaired", false))
	GameManager.cow_milked_today = bool(d.get("cow_milked_today", false))
	GameManager.victory_triggered = bool(d.get("victory_triggered", false))

	var loaded_orders: Array[Dictionary] = []
	var raw_orders: Variant = d.get("active_orders", [])
	if raw_orders is Array:
		for item: Variant in raw_orders:
			if item is Dictionary:
				loaded_orders.append(item)
	GameManager.active_orders = loaded_orders
	GameManager.unlocked_lore_ids = _to_string_array(d.get("unlocked_lore_ids", []))
	GameManager.completed_bundles = _to_string_array(d.get("completed_bundles", []))

	if farm_grid and farm_grid.has_method("deserialize_plots") and d.has("plots"):
		farm_grid.deserialize_plots(d["plots"])

	GameManager.recalculate_prosperity(false)
	GameManager.state_changed.emit()
	TimeManager.weather_changed.emit(TimeManager.is_rainy)
	TimeManager.time_updated.emit(TimeManager.hour)
	return true


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)


func _to_string_array(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for v: Variant in raw:
			out.append(str(v))
	return out
