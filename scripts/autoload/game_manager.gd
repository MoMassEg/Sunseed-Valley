extends Node
## Manages player economy, inventory, tools, progression unlocks, orders, lore, and score.

enum Tool {
	HOE = 0,
	WATER = 1,
	SEED = 2,
	HARVEST = 3,
	FERTILIZER = 4
}

signal state_changed
signal notification_pushed(text: String, color: Color)
signal rank_changed(new_rank: String)
signal victory_achieved

var gold: int = 80
var total_gold_earned: int = 0
var orders_completed: int = 0
var prosperity_score: int = 0
var current_rank: String = "Sprout Apprentice"

var stamina: int = 40
var max_stamina: int = 40
var water_charges: int = 12
var water_capacity: int = 12

var selected_tool: int = Tool.HOE
var selected_seed_id: String = "wheat_seed"

var inventory: Dictionary = {}
var discovered_items: Array[String] = []
var purchased_upgrades: Array[String] = []

var zone2_unlocked: bool = false
var zone3_unlocked: bool = false
var windmill_repaired: bool = false
var cow_milked_today: bool = false
var victory_triggered: bool = false

var active_orders: Array[Dictionary] = []
var unlocked_lore_ids: Array[String] = []
var completed_bundles: Array[String] = []


func _ready() -> void:
	_setup_input_map()
	reset_new_game()
	TimeManager.day_advanced.connect(_on_day_advanced)


func _exit_tree() -> void:
	GameCatalog.clear_cache()


func _setup_input_map() -> void:
	_bind_keys("move_left", [KEY_A, KEY_LEFT])
	_bind_keys("move_right", [KEY_D, KEY_RIGHT])
	_bind_keys("move_up", [KEY_W, KEY_UP])
	_bind_keys("move_down", [KEY_S, KEY_DOWN])
	_bind_keys("sprint", [KEY_SHIFT])
	_bind_keys("interact", [KEY_E, KEY_SPACE])
	_bind_keys("hotbar_1", [KEY_1])
	_bind_keys("hotbar_2", [KEY_2])
	_bind_keys("hotbar_3", [KEY_3])
	_bind_keys("hotbar_4", [KEY_4])
	_bind_keys("hotbar_5", [KEY_5])
	_bind_keys("cycle_seed", [KEY_Q])
	_bind_keys("eat_snack", [KEY_F])
	_bind_keys("toggle_journal", [KEY_TAB])
	_bind_keys("pause", [KEY_ESCAPE])


func _bind_keys(action: String, keys: Array[int]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k: int in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k as Key
		if not InputMap.action_has_event(action, ev):
			InputMap.action_add_event(action, ev)


func reset_new_game() -> void:
	gold = 80
	total_gold_earned = 0
	orders_completed = 0
	prosperity_score = 0
	current_rank = "Sprout Apprentice"
	stamina = 40
	max_stamina = 40
	water_charges = 12
	water_capacity = 12
	selected_tool = Tool.HOE
	selected_seed_id = "wheat_seed"
	inventory = {
		"wheat_seed": 6,
		"carrot_seed": 3,
		"berries_seed": 1,
		"fertilizer": 2
	}
	discovered_items = []
	purchased_upgrades = []
	zone2_unlocked = false
	zone3_unlocked = false
	windmill_repaired = false
	cow_milked_today = false
	victory_triggered = false
	active_orders = []
	unlocked_lore_ids = []
	completed_bundles = []
	TimeManager.reset_time()
	generate_daily_orders()
	recalculate_prosperity(false)
	state_changed.emit()


func _on_day_advanced(_new_day: int, is_rainy: bool) -> void:
	stamina = max_stamina
	cow_milked_today = false
	generate_daily_orders()
	if is_rainy:
		push_notice("Rainy morning! Outdoor crops were automatically watered.", Color(0.45, 0.78, 1.0))
	else:
		push_notice("Day %d begins! Stamina restored." % TimeManager.day, Color(1.0, 0.9, 0.5))
	state_changed.emit()


func push_notice(text: String, color: Color = Color.WHITE) -> void:
	notification_pushed.emit(text, color)


func get_item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


func add_item(item_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	inventory[item_id] = get_item_count(item_id) + amount
	var items := GameCatalog.get_items()
	if items.has(item_id):
		var cat: String = str(items[item_id]["category"])
		if cat in ["crop", "artisan", "animal"] and not discovered_items.has(item_id):
			discovered_items.append(item_id)
			push_notice("Almanac Discovery: %s (+200 Prosperity!)" % GameCatalog.get_item_name(item_id), Color(0.55, 1.0, 0.65))
	recalculate_prosperity()
	state_changed.emit()


func remove_item(item_id: String, amount: int = 1) -> bool:
	var cur := get_item_count(item_id)
	if cur < amount:
		return false
	var rem := cur - amount
	if rem <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = rem
	state_changed.emit()
	return true


func has_items(reqs: Dictionary) -> bool:
	for k: String in reqs:
		if get_item_count(k) < int(reqs[k]):
			return false
	return true


func earn_gold(amount: int) -> void:
	if amount <= 0:
		return
	gold += amount
	total_gold_earned += amount
	recalculate_prosperity()
	state_changed.emit()


func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	state_changed.emit()
	return true


func use_stamina(cost: int = 1) -> bool:
	if stamina < cost:
		AudioManager.play_sfx("action_error")
		push_notice("Low Stamina! Eat a crop or sleep at the Farmhouse.", Color(1.0, 0.45, 0.4))
		return false
	stamina -= cost
	state_changed.emit()
	return true


func restore_stamina(amount: int) -> void:
	stamina = mini(max_stamina, stamina + amount)
	state_changed.emit()


func refill_water() -> void:
	water_charges = water_capacity
	AudioManager.play_sfx("water_splash")
	push_notice("Watering Can refilled (%d/%d)." % [water_charges, water_capacity], Color(0.45, 0.85, 1.0))
	state_changed.emit()


func get_speed_multiplier() -> float:
	return 1.25 if purchased_upgrades.has("swift_boots") else 1.0


func get_harvest_bonus() -> int:
	return 1 if purchased_upgrades.has("golden_scythe") else 0


func buy_upgrade(upgrade_id: String) -> bool:
	if purchased_upgrades.has(upgrade_id):
		return false
	for upg: Dictionary in GameCatalog.get_upgrades():
		if upg["id"] == upgrade_id:
			var cost := int(upg["cost"])
			if not spend_gold(cost):
				AudioManager.play_sfx("action_error")
				push_notice("Need %d Gold for %s!" % [cost, upg["name"]], Color(1.0, 0.5, 0.4))
				return false
			purchased_upgrades.append(upgrade_id)
			if upgrade_id == "copper_can":
				water_capacity = 24
				water_charges = 24
			AudioManager.play_sfx("rank_up")
			push_notice("Purchased %s!" % upg["name"], Color(1.0, 0.85, 0.3))
			state_changed.emit()
			return true
	return false


func get_available_seeds() -> Array[String]:
	var seeds: Array[String] = []
	for crop: CropData in GameCatalog.get_crops().values():
		var count := get_item_count(crop.seed_id)
		if count > 0:
			seeds.append(crop.seed_id)
	return seeds


func cycle_seed() -> void:
	var seeds := get_available_seeds()
	if seeds.is_empty():
		return
	var idx := seeds.find(selected_seed_id)
	selected_seed_id = seeds[(idx + 1) % seeds.size()]
	AudioManager.play_sfx("ui_click")
	state_changed.emit()


func ensure_valid_selected_seed() -> void:
	if get_item_count(selected_seed_id) > 0:
		return
	var seeds := get_available_seeds()
	if not seeds.is_empty():
		selected_seed_id = seeds[0]


func sell_all_produce() -> int:
	var total_val := 0
	var sold_count := 0
	var items := GameCatalog.get_items()
	var keys := inventory.keys()
	for item_id: String in keys:
		if not items.has(item_id):
			continue
		var cat: String = str(items[item_id]["category"])
		if cat in ["crop", "artisan", "animal"]:
			var qty := get_item_count(item_id)
			if qty > 0:
				var price := int(items[item_id]["sell"])
				total_val += qty * price
				sold_count += qty
				inventory.erase(item_id)
	if sold_count > 0:
		earn_gold(total_val)
		AudioManager.play_sfx("coin_sell")
		push_notice("Shipped %d items for +%d Gold!" % [sold_count, total_val], Color(1.0, 0.88, 0.35))
	else:
		AudioManager.play_sfx("action_error")
		push_notice("No harvested crops or artisan goods to ship yet!", Color(1.0, 0.65, 0.4))
	return total_val


func eat_best_edible() -> bool:
	if stamina >= max_stamina:
		push_notice("Stamina is already full!", Color(0.8, 0.9, 1.0))
		return false
	var items := GameCatalog.get_items()
	for item_id: String in inventory.keys():
		if not items.has(item_id):
			continue
		var stam := int(items[item_id]["stamina"])
		var cat: String = str(items[item_id]["category"])
		if stam > 0 and cat in ["crop", "artisan", "animal"]:
			remove_item(item_id, 1)
			restore_stamina(stam)
			AudioManager.play_sfx("forage_pop")
			push_notice("Ate %s (+%d Stamina)" % [items[item_id]["name"], stam], Color(0.55, 1.0, 0.6))
			return true
	AudioManager.play_sfx("action_error")
	push_notice("No edible crops in inventory. Sleep at the Farmhouse to rest!", Color(1.0, 0.65, 0.4))
	return false


func generate_daily_orders() -> void:
	active_orders.clear()
	var pool: Array[Dictionary] = [
		{"title": "Morning Loaves", "item": "wheat", "qty": 3, "bonus_gold": 110},
		{"title": "Stew Pot Prep", "item": "carrot", "qty": 3, "bonus_gold": 150},
		{"title": "Sweet Jam Basket", "item": "berries", "qty": 2, "bonus_gold": 100}
	]
	if zone2_unlocked:
		pool.append({"title": "Baker's Flour Sack", "item": "flour", "qty": 1, "bonus_gold": 120})
		pool.append({"title": "Village Sauce Order", "item": "tomato", "qty": 2, "bonus_gold": 125})
		pool.append({"title": "Roasted Corn Feast", "item": "corn", "qty": 2, "bonus_gold": 250})
	if zone3_unlocked:
		pool.append({"title": "Autumn Pie Craving", "item": "harvest_pie", "qty": 1, "bonus_gold": 440})
		pool.append({"title": "Solstice Melon Gift", "item": "watermelon", "qty": 1, "bonus_gold": 290})
		pool.append({"title": "Dairy Guild Request", "item": "artisan_cheese", "qty": 1, "bonus_gold": 200})

	pool.shuffle()
	var take := mini(2, pool.size())
	for i: int in range(take):
		var o: Dictionary = pool[i].duplicate()
		o["id"] = "order_%d_%d" % [TimeManager.day, i]
		o["completed"] = false
		active_orders.append(o)


func try_complete_order(order_idx: int) -> bool:
	if order_idx < 0 or order_idx >= active_orders.size():
		return false
	var o: Dictionary = active_orders[order_idx]
	if bool(o["completed"]):
		return false
	var req_item: String = str(o["item"])
	var req_qty: int = int(o["qty"])
	if get_item_count(req_item) < req_qty:
		AudioManager.play_sfx("action_error")
		push_notice("Need %dx %s for this order!" % [req_qty, GameCatalog.get_item_name(req_item)], Color(1.0, 0.55, 0.4))
		return false
	remove_item(req_item, req_qty)
	o["completed"] = true
	orders_completed += 1
	var reward := int(o["bonus_gold"])
	earn_gold(reward)
	AudioManager.play_sfx("quest_complete")
	push_notice("Order '%s' Complete! +%d Gold & +150 Prosperity!" % [o["title"], reward], Color(0.55, 1.0, 0.65))
	recalculate_prosperity()
	state_changed.emit()
	return true


func try_craft_recipe(recipe_id: String) -> bool:
	if not windmill_repaired:
		return false
	for rec: Dictionary in GameCatalog.get_recipes():
		if rec["id"] == recipe_id:
			var inputs: Dictionary = rec["inputs"]
			if not has_items(inputs):
				AudioManager.play_sfx("action_error")
				push_notice("Missing ingredients for %s!" % rec["name"], Color(1.0, 0.5, 0.4))
				return false
			for k: String in inputs:
				remove_item(k, int(inputs[k]))
			add_item(str(rec["output"]), int(rec["amount"]))
			AudioManager.play_sfx("quest_complete")
			push_notice("Crafted %s at the Windmill!" % rec["name"], Color(1.0, 0.9, 0.4))
			return true
	return false


func try_deliver_bundle(bundle_id: String) -> bool:
	if completed_bundles.has(bundle_id):
		return false
	for b: Dictionary in GameCatalog.get_shrine_bundles():
		if b["id"] == bundle_id:
			var reqs: Dictionary = b["requirements"]
			if not has_items(reqs):
				AudioManager.play_sfx("action_error")
				push_notice("You don't have all offerings for %s yet." % b["name"], Color(1.0, 0.55, 0.4))
				return false
			for k: String in reqs:
				remove_item(k, int(reqs[k]))
			completed_bundles.append(bundle_id)
			AudioManager.play_sfx("shrine_bell")
			push_notice("Shrine Restored: %s (+%d Prosperity!)" % [b["name"], int(b["reward_prosperity"])], Color(1.0, 0.85, 0.3))
			recalculate_prosperity()
			if completed_bundles.size() >= GameCatalog.get_shrine_bundles().size() and not victory_triggered:
				victory_triggered = true
				AudioManager.play_sfx("rank_up")
				victory_achieved.emit()
			state_changed.emit()
			return true
	return false


func unlock_lore(lore_id: String) -> bool:
	var all_lore := GameCatalog.get_lore_tablets()
	if not all_lore.has(lore_id):
		return false
	var first_time := not unlocked_lore_ids.has(lore_id)
	if first_time:
		unlocked_lore_ids.append(lore_id)
		AudioManager.play_sfx("quest_complete")
		push_notice("Lore Discovered: %s (+100 Prosperity)" % all_lore[lore_id]["title"], Color(0.75, 0.85, 1.0))
		recalculate_prosperity()
		state_changed.emit()
	return first_time


func recalculate_prosperity(emit_rank_notice: bool = true) -> void:
	var bundle_pts := 0
	for b: Dictionary in GameCatalog.get_shrine_bundles():
		if completed_bundles.has(str(b["id"])):
			bundle_pts += int(b["reward_prosperity"])
	prosperity_score = total_gold_earned + (orders_completed * 150) + (discovered_items.size() * 200) + (unlocked_lore_ids.size() * 100) + bundle_pts
	var new_rank := get_rank_for_score(prosperity_score)
	if new_rank != current_rank:
		current_rank = new_rank
		if emit_rank_notice:
			AudioManager.play_sfx("rank_up")
			push_notice("Rank Up! You are now: %s" % current_rank, Color(1.0, 0.88, 0.3))
		rank_changed.emit(current_rank)


func get_rank_for_score(score: int) -> String:
	if victory_triggered or score >= 3000:
		return "S-Rank Valley Steward"
	elif score >= 1500:
		return "Master Cultivator"
	elif score >= 500:
		return "Valley Homesteader"
	return "Sprout Apprentice"
