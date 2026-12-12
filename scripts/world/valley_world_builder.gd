class_name ValleyWorldBuilder
extends RefCounted
## Constructs the 3-zone 3D Sunseed Valley world, buildings, nature props, bridges, gates, and NPCs.

static func build_valley(world_root: Node3D, farm_grid: FarmGrid, interact_cb: Callable) -> Dictionary:
	var refs: Dictionary = {}

	_build_ground_and_water(world_root)
	_build_perimeter_forest(world_root)

	# --- ZONE 1: Sunseed Homestead ---
	_place_glb(world_root, "res://assets/models/buildings/House_1.glb", Vector3(-16.0, 0.0, -9.0), Vector3(2.2, 2.2, 2.2), 0.3, 2.4)
	var house_trig := _make_interactable(world_root, "sleep_house", "", "Sleep & Save (Next Day)", "Farmhouse (Rest & Save)", Vector3(-14.6, 0.0, -6.2), 0.0, interact_cb)
	refs["house_trig"] = house_trig

	_place_glb(world_root, "res://assets/models/buildings/Well.glb", Vector3(-15.5, 0.42, 4.4), Vector3(1.9, 1.9, 1.9), 0.0, 1.0)
	_make_interactable(world_root, "refill_well", "", "Refill Watering Can", "Stone Well", Vector3(-15.5, 0.0, 4.4), 0.0, interact_cb)

	# Shipping Crate Station
	_place_glb(world_root, "res://assets/models/props/Crate.glb", Vector3(-1.0, 0.0, 7.6), Vector3(4.5, 4.5, 4.5), 0.2, 0.7)
	_place_glb(world_root, "res://assets/models/props/Cart.glb", Vector3(1.2, 0.0, 8.2), Vector3(2.3, 2.3, 2.3), -0.7, 0.9)
	_place_glb(world_root, "res://assets/models/props/Bags.glb", Vector3(-2.3, 0.0, 8.1), Vector3(3.5, 3.5, 3.5), 0.4, 0.0)
	_make_interactable(world_root, "ship_produce", "", "Ship Crops & Artisan Goods", "Shipping Bin", Vector3(-1.0, 0.0, 7.6), 0.0, interact_cb)

	# Elder Renada NPC (stout elder woman with silver hair & walking cane)
	var renada_model := _place_glb(world_root, "res://assets/models/characters/NPC_Elder_Renada.glb", Vector3(-7.8, 0.0, -6.8), Vector3(0.92, 0.92, 0.92), 0.1, 0.65)
	_style_elder_renada_materials(renada_model)
	refs["npc_renada"] = _attach_npc_anim(renada_model, true)
	_make_interactable(world_root, "talk_npc", "renada", "Talk to Elder Renada", "Elder Renada", Vector3(-7.8, 0.0, -6.8), 0.0, interact_cb)

	# Sunny the Farm Dog
	var dog := _spawn_animal("FarmDog", "res://assets/models/characters/FarmDog.glb", Vector3(-11.0, 0.0, 5.8), Vector3(0.28, 0.28, 0.28), AnimalCompanion.Mode.WANDER, 2.8, 1.3)
	world_root.add_child(dog)
	_make_interactable(world_root, "pet_dog", "", "Pet Sunny the Farm Dog", "", Vector3(-11.0, 0.0, 5.8), 0.0, interact_cb)

	# Homestead Decorative Fences & Hay (leaving central walkway open toward Elder Renada & Farmhouse)
	for fx: float in [-12.0, -9.5, -4.5, -2.0, 0.5]:
		_place_glb(world_root, "res://assets/models/props/Fence.glb", Vector3(fx, 0.0, -5.8), Vector3(2.6, 2.6, 2.6), 0.0, 0.0)
	_place_glb(world_root, "res://assets/models/props/Hay.glb", Vector3(-17.8, 0.0, -5.2), Vector3(4.5, 4.5, 4.5), 0.5, 0.5)
	_place_glb(world_root, "res://assets/models/props/Barrel.glb", Vector3(-13.4, 0.0, -10.0), Vector3(4.2, 4.2, 4.2), 0.0, 0.4)

	# Lore Tablet #1
	_spawn_lore_pedestal(world_root, "lore_1", "Lore Tablet I", Vector3(-18.5, 0.0, 9.0), interact_cb)

	# --- BRIDGE (Zone 1 -> Zone 2) ---
	_place_glb(world_root, "res://assets/models/buildings/Bridge_Small.glb", Vector3(14.0, 0.15, 0.0), Vector3(1.15, 1.0, 1.3), 0.0, 0.0)
	_add_wall_box(world_root, Vector3(14.0, -0.05, 0.0), Vector3(8.2, 0.12, 2.8))
	var bridge_gate := _make_interactable(world_root, "unlock_zone2", "", "Repair Riverbend Bridge (150g or 250 Prosperity)", "Locked Bridge", Vector3(10.6, 0.0, 0.0), 1.8, interact_cb)
	_place_glb(bridge_gate, "res://assets/models/props/Fence.glb", Vector3(0.0, 0.0, 0.0), Vector3(3.2, 3.0, 3.0), PI * 0.5, 0.0)
	refs["bridge_gate"] = bridge_gate

	# --- ZONE 2: Riverbend Market & Windmill ---
	# Cobblestone Plaza
	for px: float in [20.0, 22.5, 25.0, 27.5, 30.0]:
		for pz: float in [-3.5, -1.0, 1.5, 4.0]:
			_place_glb(world_root, "res://assets/models/buildings/Path_Square.glb", Vector3(px, 0.02, pz), Vector3(4.8, 1.0, 4.8), 0.0, 0.0)

	# Maya & Market Stand
	_place_glb(world_root, "res://assets/models/buildings/MarketStand_1.glb", Vector3(24.0, 0.0, -7.2), Vector3(2.3, 2.3, 2.3), 0.0, 1.3)
	var maya_model := _place_glb(world_root, "res://assets/models/characters/NPC_Maya.glb", Vector3(22.2, 0.0, -6.5), Vector3(0.95, 0.95, 0.95), 0.15, 0.55)
	refs["npc_maya"] = _attach_npc_anim(maya_model)
	_make_interactable(world_root, "open_shop", "", "Maya's Seed Shop & Upgrades", "Seed & Gear Shop", Vector3(24.0, 0.0, -6.2), 0.0, interact_cb)
	_make_interactable(world_root, "talk_npc", "maya", "Talk to Maya", "Maya", Vector3(22.2, 0.0, -6.5), 0.0, interact_cb)

	# Order Board Stand
	_place_glb(world_root, "res://assets/models/buildings/MarketStand_2.glb", Vector3(28.8, 0.0, -7.2), Vector3(2.3, 2.3, 2.3), -0.1, 1.2)
	_make_interactable(world_root, "open_orders", "", "View Daily Village Orders", "Order Board", Vector3(28.8, 0.0, -6.2), 0.0, interact_cb)

	# Windmill Artisan Station
	_place_glb(world_root, "res://assets/models/buildings/Windmill_FirstAge.glb", Vector3(24.5, 0.0, 10.2), Vector3(3.1, 3.1, 3.1), PI, 2.2)
	var windmill_trig := _make_interactable(world_root, "open_windmill", "", "Repair Windmill (100g or 400 Prosperity)", "Old Windmill", Vector3(24.5, 0.0, 8.2), 0.0, interact_cb)
	refs["windmill_trig"] = windmill_trig

	# Village Buildings & Seating
	_place_glb(world_root, "res://assets/models/buildings/House_4.glb", Vector3(30.5, 0.0, 10.2), Vector3(2.3, 2.3, 2.3), -2.7, 2.1)
	_place_glb(world_root, "res://assets/models/buildings/Gazebo.glb", Vector3(20.0, 0.0, -10.5), Vector3(2.2, 2.2, 2.2), 0.0, 1.3)
	_place_glb(world_root, "res://assets/models/props/Bench_1.glb", Vector3(26.5, 0.0, 0.8), Vector3(2.4, 2.4, 2.4), 0.0, 0.5)
	_place_glb(world_root, "res://assets/models/props/Barrel.glb", Vector3(26.2, 0.0, -7.0), Vector3(4.0, 4.0, 4.0), 0.0, 0.4)

	_spawn_lore_pedestal(world_root, "lore_2", "Lore Tablet II", Vector3(19.8, 0.0, 11.5), interact_cb)
	_spawn_lore_pedestal(world_root, "lore_3", "Lore Tablet III", Vector3(31.5, 0.0, -11.5), interact_cb)

	# --- ORCHARD GATE (Zone 2 -> Zone 3) ---
	var orchard_gate := _make_interactable(world_root, "unlock_zone3", "", "Open Whispering Orchard (200g or 800 Prosperity)", "Locked Orchard Gate", Vector3(34.5, 0.0, 0.0), 1.8, interact_cb)
	_place_glb(orchard_gate, "res://assets/models/props/Fence.glb", Vector3(0.0, 0.0, 0.0), Vector3(3.2, 3.0, 3.0), PI * 0.5, 0.0)
	refs["orchard_gate"] = orchard_gate

	# --- ZONE 3: Whispering Orchard & Meadow ---
	# Pip the Botanist
	var pip_model := _place_glb(world_root, "res://assets/models/characters/NPC_Pip.glb", Vector3(40.0, 0.56, -9.5), Vector3(0.75, 0.75, 0.75), 0.35, 0.55)
	refs["npc_pip"] = _attach_npc_anim(pip_model)
	_make_interactable(world_root, "talk_npc", "pip", "Talk to Pip the Botanist", "Pip", Vector3(40.0, 0.0, -9.5), 0.0, interact_cb)

	# Meadow Pasture & Buttercup the Cow
	for px: float in [39.5, 42.0, 44.5, 47.0]:
		_place_glb(world_root, "res://assets/models/props/Fence.glb", Vector3(px, 0.0, 6.2), Vector3(2.8, 2.8, 2.8), 0.0, 0.4)
		_place_glb(world_root, "res://assets/models/props/Fence.glb", Vector3(px, 0.0, 14.5), Vector3(2.8, 2.8, 2.8), 0.0, 0.4)
	_place_glb(world_root, "res://assets/models/props/Hay.glb", Vector3(40.5, 0.0, 8.2), Vector3(5.0, 5.0, 5.0), 0.4, 0.5)
	var cow := _spawn_animal("ButtercupCow", "res://assets/models/characters/Cow.glb", Vector3(43.5, 0.0, 10.5), Vector3(0.34, 0.34, 0.34), AnimalCompanion.Mode.WANDER, 2.3, 1.0)
	world_root.add_child(cow)
	var cow_trig := _make_interactable(world_root, "milk_cow", "", "Milk Buttercup the Cow (Daily Milk)", "Buttercup (Milk)", Vector3(43.5, 0.0, 10.5), 0.0, interact_cb)
	refs["cow_trig"] = cow_trig

	# Beehive Pollinator Station (Covers Zone 3 Orchard plots!)
	var hive_pos := Vector3(47.2, 0.0, -5.8)
	_place_glb(world_root, "res://assets/models/props/Crate.glb", hive_pos, Vector3(4.2, 4.8, 4.2), 0.2, 0.6)
	_place_glb(world_root, "res://assets/models/crops/Flower_4.glb", hive_pos + Vector3(-1.1, 0.0, 0.6), Vector3(1.5, 1.5, 1.5), 0.0, 0.0)
	_place_glb(world_root, "res://assets/models/crops/Flower_4.glb", hive_pos + Vector3(1.1, 0.0, 0.4), Vector3(1.5, 1.5, 1.5), 1.0, 0.0)
	var bee1 := _spawn_animal("PollinatorBee1", "res://assets/models/characters/Bee.glb", hive_pos, Vector3(0.24, 0.24, 0.24), AnimalCompanion.Mode.ORBIT_BEE, 2.2, 1.8)
	var bee2 := _spawn_animal("PollinatorBee2", "res://assets/models/characters/Bee.glb", hive_pos + Vector3(0.5, 0.2, 0.0), Vector3(0.20, 0.20, 0.20), AnimalCompanion.Mode.ORBIT_BEE, 3.0, -1.5)
	world_root.add_child(bee1)
	world_root.add_child(bee2)
	_add_aura_ring(world_root, Vector3(47.2, 0.04, 0.0), 10.5)
	farm_grid.set_bee_positions([hive_pos, Vector3(47.2, 0.0, 0.0)])

	# Ancient Harvest Shrine & Festival Bell
	var shrine_pos := Vector3(53.2, 0.0, -9.5)
	_place_glb(world_root, "res://assets/models/buildings/Shrine_Temple.glb", shrine_pos, Vector3(2.4, 2.4, 2.4), -0.4, 1.9)
	_place_glb(world_root, "res://assets/models/props/Bell.glb", shrine_pos + Vector3(0.0, 2.6, 0.0), Vector3(1.8, 1.8, 1.8), 0.0, 0.0)
	_make_interactable(world_root, "open_shrine", "", "Ancient Harvest Shrine (Restore Bundles)", "Harvest Shrine", shrine_pos + Vector3(0.0, 0.0, 2.4), 0.0, interact_cb)

	_spawn_lore_pedestal(world_root, "lore_4", "Lore Tablet IV", Vector3(54.8, 0.0, 11.5), interact_cb)

	# Autumn Trees & Orchard Scenery
	var autumn_pts: Array[Vector3] = [
		Vector3(38.5, 0.0, -14.5), Vector3(45.5, 0.0, -14.5), Vector3(55.5, 0.0, -14.0),
		Vector3(56.5, 0.0, -2.0), Vector3(56.5, 0.0, 6.0), Vector3(52.0, 0.0, 14.5)
	]
	for i: int in range(autumn_pts.size()):
		var t_path := "res://assets/models/nature/BirchTree_Autumn_1.glb" if i % 2 == 0 else "res://assets/models/nature/BirchTree_Autumn_2.glb"
		_place_glb(world_root, t_path, autumn_pts[i], Vector3(1.3, 1.3, 1.3), float(i) * 0.9, 0.9)

	return refs


static func _build_ground_and_water(root: Node3D) -> void:
	# Main lush valley terrain
	var ground_body := StaticBody3D.new()
	ground_body.name = "ValleyGround"
	ground_body.collision_layer = 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(96.0, 1.0, 42.0)
	col.shape = box
	col.position = Vector3(16.0, -0.5, 0.0)
	ground_body.add_child(col)

	var ground_mesh := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(96.0, 1.0, 42.0)
	ground_mesh.mesh = gm
	ground_mesh.position = Vector3(16.0, -0.5, 0.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.36, 0.62, 0.28)
	gmat.roughness = 0.95
	ground_mesh.material_override = gmat
	ground_body.add_child(ground_mesh)
	root.add_child(ground_body)

	# Sparkling River at X = 14.0
	var river := MeshInstance3D.new()
	river.name = "RiverbendStream"
	var rm := BoxMesh.new()
	rm.size = Vector3(4.6, 0.08, 42.0)
	river.mesh = rm
	river.position = Vector3(14.0, 0.01, 0.0)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.18, 0.56, 0.82, 0.9)
	rmat.roughness = 0.15
	rmat.metallic = 0.2
	river.material_override = rmat
	root.add_child(river)

	# Invisible river colliders North and South of Bridge (leaving Z = -2.2..+2.2 passable)
	_add_wall_box(root, Vector3(14.0, 1.2, -11.8), Vector3(3.6, 2.4, 18.8))
	_add_wall_box(root, Vector3(14.0, 1.2, 11.8), Vector3(3.6, 2.4, 18.8))

	# Stone/Fence Divider between Zone 2 and Zone 3 at X = 35.5 (gap at Z = -2.2..+2.2)
	_add_wall_box(root, Vector3(35.5, 1.2, -11.8), Vector3(1.5, 2.4, 18.8))
	_add_wall_box(root, Vector3(35.5, 1.2, 11.8), Vector3(1.5, 2.4, 18.8))
	for z_off: float in [-16.0, -13.0, -10.0, -7.0, -4.0, 4.0, 7.0, 10.0, 13.0, 16.0]:
		_place_glb(root, "res://assets/models/props/Fence.glb", Vector3(35.5, 0.0, z_off), Vector3(3.4, 3.2, 3.2), PI * 0.5, 0.0)
		if int(absf(z_off)) % 2 == 0:
			_place_glb(root, "res://assets/models/nature/Rock2.glb", Vector3(11.4, 0.0, z_off), Vector3(0.7, 0.7, 0.7), z_off, 0.0)

	# Outer world boundary walls
	_add_wall_box(root, Vector3(16.0, 1.5, -18.5), Vector3(96.0, 3.0, 1.5))
	_add_wall_box(root, Vector3(16.0, 1.5, 18.5), Vector3(96.0, 3.0, 1.5))
	_add_wall_box(root, Vector3(-23.5, 1.5, 0.0), Vector3(1.5, 3.0, 40.0))
	_add_wall_box(root, Vector3(59.0, 1.5, 0.0), Vector3(1.5, 3.0, 40.0))


static func _build_perimeter_forest(root: Node3D) -> void:
	var tree_paths: Array[String] = [
		"res://assets/models/nature/Tree1.glb",
		"res://assets/models/nature/Tree2.glb",
		"res://assets/models/nature/Tree3.glb",
		"res://assets/models/nature/Tree4.glb"
	]
	var spots: Array[Vector3] = [
		Vector3(-21.5, 0.0, -14.5), Vector3(-18.0, 0.0, -15.5), Vector3(-11.0, 0.0, -15.5),
		Vector3(-3.0, 0.0, -15.5), Vector3(5.0, 0.0, -15.5), Vector3(8.5, 0.0, -12.0),
		Vector3(-21.5, 0.0, -4.0), Vector3(-21.5, 0.0, 4.0), Vector3(-21.5, 0.0, 13.5),
		Vector3(-12.0, 0.0, 15.5), Vector3(-3.0, 0.0, 15.5), Vector3(6.5, 0.0, 15.5),
		Vector3(20.0, 0.0, -15.5), Vector3(28.0, 0.0, -15.5), Vector3(19.0, 0.0, 15.5)
	]
	for i: int in range(spots.size()):
		_place_glb(root, tree_paths[i % tree_paths.size()], spots[i], Vector3(1.05, 1.05, 1.05), float(i) * 0.7, 0.8)
	var bushes: Array[Vector3] = [
		Vector3(-19.5, 0.0, 0.0), Vector3(-6.0, 0.0, 12.0), Vector3(6.0, 0.0, -8.5),
		Vector3(18.5, 0.0, -6.0), Vector3(31.5, 0.0, 3.5), Vector3(39.0, 0.0, 3.5)
	]
	for i: int in range(bushes.size()):
		var b_path := "res://assets/models/nature/Bush1.glb" if i % 2 == 0 else "res://assets/models/nature/Bush2.glb"
		_place_glb(root, b_path, bushes[i], Vector3(1.1, 1.1, 1.1), float(i), 0.5)


static func _spawn_lore_pedestal(root: Node3D, lore_id: String, badge: String, pos: Vector3, interact_cb: Callable) -> void:
	_place_glb(root, "res://assets/models/props/Chest.glb", pos, Vector3(0.55, 0.55, 0.55), 0.3, 0.55)
	_make_interactable(root, "read_lore", lore_id, "Read " + badge, badge, pos, 0.0, interact_cb)


static func _spawn_animal(node_name: String, path: String, pos: Vector3, scale_vec: Vector3, mode: AnimalCompanion.Mode, radius: float, spd: float) -> AnimalCompanion:
	var companion := AnimalCompanion.new()
	companion.name = node_name
	companion.position = pos
	companion.mode = mode
	companion.wander_radius = radius
	companion.orbit_radius = radius
	companion.move_speed = spd
	companion.orbit_speed = spd
	if mode == AnimalCompanion.Mode.ORBIT_BEE:
		companion.idle_anim = "MonsterArmature|Flying"
	var ps := load(path) as PackedScene
	if ps:
		var inst := ps.instantiate()
		if inst is Node3D:
			(inst as Node3D).scale = scale_vec
		companion.add_child(inst)
	return companion


static func _add_aura_ring(root: Node3D, pos: Vector3, radius: float) -> void:
	var ring := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = 0.02
	ring.mesh = cyl
	ring.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.25, 0.14)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.82, 0.2)
	mat.emission_energy_multiplier = 0.45
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = mat
	root.add_child(ring)


static func _make_interactable(root: Node3D, action_id: String, payload: String, prompt: String, badge: String, pos: Vector3, solid_radius: float, cb: Callable) -> WorldInteractable:
	var wi := WorldInteractable.new()
	wi.action_id = action_id
	wi.payload = payload
	wi.prompt_text = prompt
	wi.badge_text = badge
	wi.solid_radius = solid_radius
	wi.position = pos
	wi.triggered.connect(cb)
	root.add_child(wi)
	return wi


static func _place_glb(root: Node3D, path: String, pos: Vector3, scale_vec: Vector3, rot_y: float, solid_radius: float) -> Node3D:
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation.y = rot_y
	var ps := load(path) as PackedScene
	if ps:
		var inst := ps.instantiate()
		if inst is Node3D:
			(inst as Node3D).scale = scale_vec
		holder.add_child(inst)
	if solid_radius > 0.0:
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		var col := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = solid_radius
		cyl.height = 3.0
		col.shape = cyl
		col.position = Vector3(0.0, 1.5, 0.0)
		sb.add_child(col)
		holder.add_child(sb)
	root.add_child(holder)
	return holder


static func _attach_npc_anim(holder: Node3D, is_elder_plump: bool = false) -> ProceduralHumanoid:
	var target: Node3D = holder.get_child(0) as Node3D if holder.get_child_count() > 0 else holder
	var anim := ProceduralHumanoid.new()
	anim.look_at_player = true
	anim.elder_plump = is_elder_plump
	target.add_child(anim)
	return anim


static func _style_elder_renada_materials(holder: Node3D) -> void:
	var stack: Array[Node] = [holder]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.mesh == null:
				continue
			if mi.name == "Formal_Head":
				# Silver-white Grandma hair & eyebrows
				_override_surface_color(mi, 1, Color(0.88, 0.89, 0.92))
				_override_surface_color(mi, 2, Color(0.76, 0.77, 0.80))
			elif mi.name == "Formal_Body":
				# Warm plum Grandma sweater dress + pearl brooch trim
				_override_surface_color(mi, 0, Color(0.47, 0.25, 0.34))
				_override_surface_color(mi, 2, Color(0.94, 0.91, 0.84))
			elif mi.name == "Formal_Legs":
				_override_surface_color(mi, 0, Color(0.47, 0.25, 0.34))
			elif mi.name == "Formal_Feet":
				_override_surface_color(mi, 1, Color(0.30, 0.19, 0.12))
		for c: Node in cur.get_children():
			stack.append(c)


static func _override_surface_color(mi: MeshInstance3D, surf_idx: int, col: Color) -> void:
	if surf_idx < 0 or surf_idx >= mi.mesh.get_surface_count():
		return
	var base := mi.mesh.surface_get_material(surf_idx)
	var mat := (base.duplicate() as StandardMaterial3D) if base is StandardMaterial3D else StandardMaterial3D.new()
	mat.albedo_color = col
	mi.set_surface_override_material(surf_idx, mat)


static func _add_wall_box(root: Node3D, center: Vector3, size: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	col.position = center
	sb.add_child(col)
	root.add_child(sb)
