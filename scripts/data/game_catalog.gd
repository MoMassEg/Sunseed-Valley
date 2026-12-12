class_name GameCatalog
extends RefCounted
## Central read-only catalog for crops, items, artisan recipes, lore, NPCs, upgrades, and shrine bundles.

static var _crops_cache: Dictionary = {}

static func get_crops() -> Dictionary:
	if not _crops_cache.is_empty():
		return _crops_cache

	_add_crop("wheat", "Golden Wheat", 10, 24, 2, false, 0, 1, [
		"res://assets/models/crops/Wheat_1.glb",
		"res://assets/models/crops/Wheat_2.glb",
		"res://assets/models/crops/Wheat_3.glb",
		"res://assets/models/crops/Wheat_4.glb"
	], "res://assets/models/crops/Wheat_Crop.glb", Vector3(1.5, 1.35, 1.5), [0.0, 0.0, 0.0, 0.0], 3, 3,
	"Fast-growing grain. Mill 2 Wheat at the Windmill into Golden Flour.")

	_add_crop("carrot", "Crisp Carrot", 15, 34, 2, false, 0, 1, [
		"res://assets/models/crops/Carrot_1.glb",
		"res://assets/models/crops/Carrot_2.glb",
		"res://assets/models/crops/Carrot_3.glb",
		"res://assets/models/crops/Carrot_4.glb"
	], "res://assets/models/crops/Carrot_Crop.glb", Vector3(1.1, 1.1, 1.1), [0.0, 0.08, 0.16, 0.36], 2, 6,
	"Sweet root vegetable. Restores Stamina or crafts Carrot Soup.")

	_add_crop("berries", "Sun Berries", 28, 30, 3, true, 2, 1, [
		"res://assets/models/crops/BushBerries_1.glb",
		"res://assets/models/crops/BushBerries_2.glb",
		"res://assets/models/crops/BushBerries_3.glb",
		"res://assets/models/crops/BushBerries_4.glb"
	], "res://assets/models/crops/BushBerries_Crop.glb", Vector3(0.95, 0.95, 0.95), [0.0, 0.0, 0.0, 0.0], 1, 8,
	"Perennial berry bush that keeps producing every 2 days after maturity.")

	_add_crop("tomato", "Heirloom Tomato", 35, 38, 3, true, 2, 2, [
		"res://assets/models/crops/Tomato_1.glb",
		"res://assets/models/crops/Tomato_2.glb",
		"res://assets/models/crops/Tomato_3.glb",
		"res://assets/models/crops/Tomato_4.glb"
	], "res://assets/models/crops/Tomato_Crop.glb", Vector3(0.9, 0.9, 0.9), [0.0, 0.0, 0.0, 0.0], 1, 7,
	"Juicy vine tomatoes that regrow continuously once mature.")

	_add_crop("corn", "Sweet Corn", 40, 88, 3, false, 0, 2, [
		"res://assets/models/crops/Corn_1.glb",
		"res://assets/models/crops/Corn_2.glb",
		"res://assets/models/crops/Corn_3.glb",
		"res://assets/models/crops/Corn_4.glb"
	], "res://assets/models/crops/Corn_Crop.glb", Vector3(0.85, 0.85, 0.85), [0.0, 0.0, 0.0, 0.0], 2, 8,
	"Tall golden stalks prized by Riverbend villagers.")

	_add_crop("pumpkin", "Harvest Pumpkin", 60, 155, 4, false, 0, 3, [
		"res://assets/models/crops/Pumpkin_1.glb",
		"res://assets/models/crops/Pumpkin_2.glb",
		"res://assets/models/crops/Pumpkin_3.glb",
		"res://assets/models/crops/Pumpkin_4.glb"
	], "res://assets/models/crops/Pumpkin_Crop.glb", Vector3(0.95, 0.95, 0.95), [0.0, 0.0, 0.02, 0.04], 1, 10,
	"Prized autumn pumpkin. Essential for Harvest Pies and the Shrine.")

	_add_crop("watermelon", "Star Watermelon", 75, 195, 4, false, 0, 3, [
		"res://assets/models/crops/Watermelon_1.glb",
		"res://assets/models/crops/Watermelon_2.glb",
		"res://assets/models/crops/Watermelon_3.glb",
		"res://assets/models/crops/Watermelon_4.glb"
	], "res://assets/models/crops/Watermelon_Crop.glb", Vector3(0.95, 0.95, 0.95), [0.0, 0.0, 0.03, 0.20], 1, 12,
	"Rare orchard melon bursting with sweet nectar.")

	return _crops_cache


static func clear_cache() -> void:
	_crops_cache.clear()


static func _add_crop(
	id: String,
	display_name: String,
	seed_cost: int,
	sell_price: int,
	days_to_grow: int,
	regrows: bool,
	regrow_days: int,
	unlock_zone: int,
	stage_paths: Array[String],
	harvested_mesh_path: String,
	crop_scale: Vector3,
	stage_y_offsets: Array[float],
	cluster_count: int,
	stamina_restore: int,
	description: String
) -> void:
	var c := CropData.new()
	c.id = id
	c.display_name = display_name
	c.seed_id = id + "_seed"
	c.seed_cost = seed_cost
	c.sell_price = sell_price
	c.days_to_grow = days_to_grow
	c.regrows = regrows
	c.regrow_days = regrow_days
	c.unlock_zone = unlock_zone
	c.stage_paths = stage_paths
	c.harvested_mesh_path = harvested_mesh_path
	c.crop_scale = crop_scale
	c.stage_y_offsets = stage_y_offsets
	c.cluster_count = cluster_count
	c.stamina_restore = stamina_restore
	c.description = description
	_crops_cache[id] = c


static func get_crop(crop_id: String) -> CropData:
	var all := get_crops()
	return all.get(crop_id, null)


static func get_crop_by_seed(seed_id: String) -> CropData:
	for crop: CropData in get_crops().values():
		if crop.seed_id == seed_id:
			return crop
	return null


static func get_items() -> Dictionary:
	var items := {
		"milk": {"name": "Fresh Milk", "sell": 55, "category": "animal", "stamina": 12},
		"flour": {"name": "Golden Flour", "sell": 62, "category": "artisan", "stamina": 0},
		"carrot_soup": {"name": "Carrot Soup", "sell": 85, "category": "artisan", "stamina": 18},
		"berry_jam": {"name": "Berry Jam", "sell": 90, "category": "artisan", "stamina": 16},
		"sun_sauce": {"name": "Sun Tomato Sauce", "sell": 105, "category": "artisan", "stamina": 12},
		"corn_chowder": {"name": "Corn Chowder", "sell": 185, "category": "artisan", "stamina": 24},
		"artisan_cheese": {"name": "Artisan Cheese", "sell": 125, "category": "artisan", "stamina": 20},
		"harvest_pie": {"name": "Harvest Pie", "sell": 290, "category": "artisan", "stamina": 35},
		"melon_sorbet": {"name": "Melon Sorbet", "sell": 310, "category": "artisan", "stamina": 30},
		"fertilizer": {"name": "Rich Compost", "sell": 8, "category": "supply", "stamina": 0}
	}
	for crop: CropData in get_crops().values():
		items[crop.id] = {
			"name": crop.display_name,
			"sell": crop.sell_price,
			"category": "crop",
			"stamina": crop.stamina_restore
		}
		items[crop.seed_id] = {
			"name": crop.display_name + " Seeds",
			"sell": maxi(2, int(crop.seed_cost * 0.5)),
			"category": "seed",
			"stamina": 0
		}
	return items


static func get_item_name(item_id: String) -> String:
	var items := get_items()
	if items.has(item_id):
		return str(items[item_id]["name"])
	return item_id.capitalize()


static func get_item_sell_price(item_id: String) -> int:
	var items := get_items()
	if items.has(item_id):
		return int(items[item_id]["sell"])
	return 5


static func get_recipes() -> Array[Dictionary]:
	return [
		{
			"id": "flour",
			"name": "Golden Flour",
			"inputs": {"wheat": 2},
			"output": "flour",
			"amount": 1,
			"sell": 62,
			"desc": "Stone-ground flour from 2 Golden Wheat."
		},
		{
			"id": "carrot_soup",
			"name": "Carrot Soup",
			"inputs": {"carrot": 2},
			"output": "carrot_soup",
			"amount": 1,
			"sell": 85,
			"desc": "Warming harvest soup from 2 Crisp Carrots."
		},
		{
			"id": "berry_jam",
			"name": "Berry Jam",
			"inputs": {"berries": 2},
			"output": "berry_jam",
			"amount": 1,
			"sell": 90,
			"desc": "Sweet preserve made from 2 Sun Berries."
		},
		{
			"id": "sun_sauce",
			"name": "Sun Tomato Sauce",
			"inputs": {"tomato": 2},
			"output": "sun_sauce",
			"amount": 1,
			"sell": 105,
			"desc": "Savory village sauce from 2 Heirloom Tomatoes."
		},
		{
			"id": "artisan_cheese",
			"name": "Artisan Cheese",
			"inputs": {"milk": 1},
			"output": "artisan_cheese",
			"amount": 1,
			"sell": 125,
			"desc": "Aged meadow cheese pressed from 1 Fresh Milk."
		},
		{
			"id": "corn_chowder",
			"name": "Corn Chowder",
			"inputs": {"corn": 1, "milk": 1},
			"output": "corn_chowder",
			"amount": 1,
			"sell": 185,
			"desc": "Creamy village specialty using Sweet Corn and Fresh Milk."
		},
		{
			"id": "harvest_pie",
			"name": "Harvest Pie",
			"inputs": {"pumpkin": 1, "wheat": 1},
			"output": "harvest_pie",
			"amount": 1,
			"sell": 290,
			"desc": "Festival-grade spiced pie from Harvest Pumpkin and Wheat."
		},
		{
			"id": "melon_sorbet",
			"name": "Melon Sorbet",
			"inputs": {"watermelon": 1, "berries": 1},
			"output": "melon_sorbet",
			"amount": 1,
			"sell": 310,
			"desc": "Chilled orchard delicacy using Star Watermelon and Sun Berries."
		}
	]


static func get_upgrades() -> Array[Dictionary]:
	return [
		{
			"id": "copper_can",
			"name": "Copper Watering Can",
			"cost": 120,
			"desc": "Doubles watering can capacity from 12 to 24 charges."
		},
		{
			"id": "swift_boots",
			"name": "Swift Meadow Boots",
			"cost": 160,
			"desc": "Increases movement speed by 25% across the valley."
		},
		{
			"id": "golden_scythe",
			"name": "Blessed Harvest Basket",
			"cost": 240,
			"desc": "Grants +1 bonus crop on every harvest!"
		}
	]


static func get_shrine_bundles() -> Array[Dictionary]:
	return [
		{
			"id": "grain_bundle",
			"name": "Bundle of Hearth & Grain",
			"requirements": {"wheat": 3, "flour": 1},
			"reward_prosperity": 500,
			"desc": "Offer 3 Golden Wheat and 1 Golden Flour to rekindle the valley hearth."
		},
		{
			"id": "garden_bundle",
			"name": "Bundle of Roots & Vines",
			"requirements": {"carrot": 3, "tomato": 2, "corn": 2},
			"reward_prosperity": 500,
			"desc": "Offer 3 Crisp Carrots, 2 Heirloom Tomatoes, and 2 Sweet Corn."
		},
		{
			"id": "orchard_bundle",
			"name": "Bundle of Meadow Bounty",
			"requirements": {"berries": 3, "pumpkin": 1, "watermelon": 1},
			"reward_prosperity": 500,
			"desc": "Offer 3 Sun Berries, 1 Harvest Pumpkin, and 1 Star Watermelon."
		},
		{
			"id": "feast_bundle",
			"name": "Bundle of the Solstice Feast",
			"requirements": {"harvest_pie": 1, "artisan_cheese": 1, "berry_jam": 1},
			"reward_prosperity": 750,
			"desc": "Offer 1 Harvest Pie, 1 Artisan Cheese, and 1 Berry Jam to ring the Festival Bell."
		}
	]


static func get_lore_tablets() -> Dictionary:
	return {
		"lore_1": {
			"title": "Tablet I — Founding of Sunseed Valley",
			"zone": "Sunseed Homestead",
			"text": "Generations ago, the Sunseed Guild chose this river bend for its mineral-rich soil. Every winter solstice, the valley rang the Brass Festival Bell to celebrate shared abundance."
		},
		"lore_2": {
			"title": "Tablet II — The Great Storm",
			"zone": "Riverbend Market",
			"text": "Ten autumns past, a fierce tempest snapped the Windmill axle and flooded the eastern bridge. Without flour or jam for the market, traders drifted away and the fields fell dormant."
		},
		"lore_3": {
			"title": "Tablet III — Secrets of Artisan Craft",
			"zone": "Riverbend Windmill",
			"text": "Raw grain feeds the body, but milled flour, churned meadow cheese, and simmered berry jam bind a village together. Whoever turns the Windmill sails again revives the heart of Riverbend."
		},
		"lore_4": {
			"title": "Tablet IV — The Pollinators' Pact",
			"zone": "Whispering Orchard",
			"text": "In the upper meadow, wild bees bless every blossom within reach, turning humble pumpkins and star melons into golden festival prizes for the Harvest Shrine."
		}
	}


static func get_npc_dialogue(npc_id: String, prosperity: int, zone2_open: bool, zone3_open: bool, orders_done: int) -> Array[String]:
	match npc_id:
		"renada":
			if prosperity < 100:
				return [
					"Welcome to Sunseed Homestead, Lengweny! The soil has waited years for caring hands.",
					"Use [1] Hoe to till a grass plot, [3] Seed Pouch to sow Wheat or Carrots, and [2] Watering Can to hydrate them.",
					"Watered crops grow overnight when you rest at the Farmhouse door. Sell harvests at the Shipping Crate—or cross the eastern bridge once we gather 150 Gold or 250 Prosperity!"
				]
			elif not zone2_open:
				return [
					"Those sprouts are already brightening the valley, Lengweny! Keep tending your plots and refilling your watering can at the Well.",
					"Once you have 150 Gold (or 250 Prosperity), inspect the eastern River Bridge to rebuild our link to Riverbend Market."
				]
			else:
				return [
					"You mended the Riverbend Bridge, Lengweny! Maya at the Market Stand has been eager to buy fresh produce and post village orders.",
					"Don't forget to check the glowing Lore Tablets scattered across the valley—and rest at your Farmhouse whenever you want to advance to a new day."
				]
		"maya":
			if orders_done == 0:
				return [
					"Oh, Lengweny from Sunseed Homestead! Welcome to Riverbend Market!",
					"Browse my Market Stand for new seeds like Heirloom Tomatoes and Sweet Corn, plus gear upgrades. You can also fulfill Daily Village Orders here for huge Prosperity bonuses!",
					"And see the old Windmill to the south? Once repaired, you can craft Flour, Berry Jam, Cheese, and Harvest Pies!"
				]
			elif not zone3_open:
				return [
					"The aroma of fresh flour and baked goods is drawing folks back to Riverbend, Lengweny! You've completed %d order(s) already." % orders_done,
					"Gather 800 Prosperity (or 200 Gold) to unlock the northern Whispering Orchard Gate and meet Pip!"
				]
			else:
				return [
					"With the Orchard open and the Windmill turning, our solstice feast might actually happen this year!",
					"Check the Harvest Shrine in the Orchard when you're ready to restore the four Solstice Bundles."
				]
		"pip":
			return [
				"Aha, Lengweny! Welcome to Whispering Orchard! Look at those autumn birches—and listen to the bees humming around the highland plots.",
				"Any crop grown inside the Beehive's golden aura receives extra pollination, yielding +1 bonus harvest and growing faster!",
				"Be sure to pet Buttercup the Cow in the pasture each day for Fresh Milk, and restore all four bundles at the Harvest Shrine to ring the Solstice Bell!"
			]
	return ["Hello, traveler!"]
