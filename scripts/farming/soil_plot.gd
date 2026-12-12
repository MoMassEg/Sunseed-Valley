class_name SoilPlot
extends Node3D
## Single 3D tillable soil tile managing soil state, watering, fertilization, pollination, and multi-stage .glb crop visuals.

const PLOT_SIZE: float = 1.88
const GRASS_TUFT_SCENE: PackedScene = preload("res://assets/models/nature/Grass1.glb")

@export var plot_id: String = ""
@export var zone_id: int = 1

var tilled: bool = false
var watered: bool = false
var fertilized: bool = false
var is_pollinated: bool = false
var crop_id: String = ""
var growth_days: int = 0

var _soil_mesh: MeshInstance3D
var _border_mesh: MeshInstance3D
var _fert_badge: MeshInstance3D
var _weed_node: Node3D
var _crop_root: Node3D
var _soil_mat: StandardMaterial3D
var _crop_scene_cache: Dictionary = {}


func _ready() -> void:
	_build_visuals()
	refresh_visuals()


func _build_visuals() -> void:
	# Outer wooden/stone tile border so plots are clearly readable from top-down camera
	_border_mesh = MeshInstance3D.new()
	var frame := BoxMesh.new()
	frame.size = Vector3(PLOT_SIZE + 0.14, 0.04, PLOT_SIZE + 0.14)
	_border_mesh.mesh = frame
	_border_mesh.position = Vector3(0.0, 0.015, 0.0)
	var border_mat := StandardMaterial3D.new()
	border_mat.albedo_color = Color(0.36, 0.25, 0.14)
	border_mat.roughness = 0.9
	_border_mesh.material_override = border_mat
	add_child(_border_mesh)

	# Soil surface
	_soil_mesh = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(PLOT_SIZE, 0.08, PLOT_SIZE)
	_soil_mesh.mesh = box
	_soil_mesh.position = Vector3(0.0, 0.03, 0.0)
	_soil_mat = StandardMaterial3D.new()
	_soil_mat.roughness = 0.95
	_soil_mesh.material_override = _soil_mat
	add_child(_soil_mesh)

	# Small golden indicator corner when fertilized or pollinated
	_fert_badge = MeshInstance3D.new()
	var badge := SphereMesh.new()
	badge.radius = 0.10
	badge.height = 0.14
	_fert_badge.mesh = badge
	_fert_badge.position = Vector3(0.72, 0.12, -0.72)
	var b_mat := StandardMaterial3D.new()
	b_mat.albedo_color = Color(1.0, 0.85, 0.2)
	b_mat.emission_enabled = true
	b_mat.emission = Color(1.0, 0.78, 0.15)
	b_mat.emission_energy_multiplier = 0.9
	_fert_badge.material_override = b_mat
	_fert_badge.visible = false
	add_child(_fert_badge)

	_crop_root = Node3D.new()
	_crop_root.name = "CropRoot"
	_crop_root.position = Vector3(0.0, 0.06, 0.0)
	add_child(_crop_root)

	# Wild grass tuft shown before tilling
	_weed_node = GRASS_TUFT_SCENE.instantiate()
	_weed_node.scale = Vector3(2.2, 2.0, 2.2)
	_weed_node.position = Vector3(0.0, 0.06, 0.0)
	add_child(_weed_node)


func is_mature() -> bool:
	if crop_id == "":
		return false
	var crop := GameCatalog.get_crop(crop_id)
	if crop == null:
		return false
	return growth_days >= crop.days_to_grow


func get_hover_hint() -> String:
	if is_mature():
		var crop := GameCatalog.get_crop(crop_id)
		return "[E / Click] Harvest %s!" % crop.display_name
	if not tilled:
		return "[Click / E] Till Soil (Hoe [1])"
	if crop_id == "":
		var sname := GameCatalog.get_item_name(GameManager.selected_seed_id)
		var scount := GameManager.get_item_count(GameManager.selected_seed_id)
		if GameManager.selected_tool == GameManager.Tool.SEED:
			return "[Click / E] Plant %s (%d left)" % [sname, scount]
		return "Tilled Soil — Switch to [3] Seeds to plant"
	var c := GameCatalog.get_crop(crop_id)
	var water_str := "Watered" if watered else "Needs Water [2]"
	var pol_str := " | Bee Aura (+1)" if is_pollinated else ""
	return "%s (%d/%d days) — %s%s" % [c.display_name, growth_days, c.days_to_grow, water_str, pol_str]


func apply_tool(tool: int, actor: Node) -> bool:
	# Convenience: mature crops always harvest smoothly on click/interact
	if is_mature() and (tool == GameManager.Tool.HARVEST or tool == GameManager.Tool.HOE or tool == GameManager.Tool.WATER or tool == GameManager.Tool.SEED):
		return _harvest(actor)

	match tool:
		GameManager.Tool.HOE:
			return _till(actor)
		GameManager.Tool.WATER:
			return _water(actor)
		GameManager.Tool.SEED:
			return _plant(actor)
		GameManager.Tool.HARVEST:
			if crop_id != "":
				GameManager.push_notice("Crop is still growing (%d/%d days)." % [growth_days, GameCatalog.get_crop(crop_id).days_to_grow], Color(0.95, 0.9, 0.6))
			return false
		GameManager.Tool.FERTILIZER:
			return _fertilize(actor)
	return false


func _till(_actor: Node) -> bool:
	if tilled:
		return false
	if not GameManager.use_stamina(1):
		return false
	tilled = true
	if TimeManager.is_rainy:
		watered = true
	AudioManager.play_sfx("till_soil")
	_pulse_node(_soil_mesh, Vector3(1.06, 1.3, 1.06))
	FloatingPopup.spawn(_popup_parent(), global_position, "Tilled!", Color(0.9, 0.78, 0.55))
	refresh_visuals()
	return true


func _plant(_actor: Node) -> bool:
	if not tilled:
		AudioManager.play_sfx("action_error")
		GameManager.push_notice("Till the grass with [1] Hoe before planting!", Color(1.0, 0.65, 0.4))
		return false
	if crop_id != "":
		return false
	GameManager.ensure_valid_selected_seed()
	var seed_id := GameManager.selected_seed_id
	var crop := GameCatalog.get_crop_by_seed(seed_id)
	if crop == null or GameManager.get_item_count(seed_id) <= 0:
		AudioManager.play_sfx("action_error")
		GameManager.push_notice("Out of seeds! Visit Maya's Market Stand or press [Q] to switch seeds.", Color(1.0, 0.6, 0.4))
		return false

	GameManager.remove_item(seed_id, 1)
	GameManager.ensure_valid_selected_seed()
	crop_id = crop.id
	growth_days = 0
	AudioManager.play_sfx("plant_seed")
	refresh_visuals()
	_pulse_node(_crop_root, Vector3(1.25, 0.7, 1.25))
	FloatingPopup.spawn(_popup_parent(), global_position, "Planted %s" % crop.display_name, Color(0.65, 1.0, 0.65))
	return true


func _water(_actor: Node) -> bool:
	if not tilled:
		AudioManager.play_sfx("action_error")
		GameManager.push_notice("Till the plot first before watering!", Color(1.0, 0.65, 0.4))
		return false
	if watered:
		return false
	if GameManager.water_charges <= 0:
		AudioManager.play_sfx("action_error")
		GameManager.push_notice("Watering Can empty! Refill at the Stone Well.", Color(0.55, 0.85, 1.0))
		return false
	if not GameManager.use_stamina(1):
		return false

	GameManager.water_charges -= 1
	watered = true
	AudioManager.play_sfx("water_splash")
	_pulse_node(_soil_mesh, Vector3(1.05, 0.85, 1.05))
	FloatingPopup.spawn(_popup_parent(), global_position, "Watered", Color(0.45, 0.85, 1.0))
	GameManager.state_changed.emit()
	refresh_visuals()
	return true


func _fertilize(_actor: Node) -> bool:
	if not tilled:
		return false
	if GameManager.get_item_count("fertilizer") <= 0:
		AudioManager.play_sfx("action_error")
		GameManager.push_notice("No Rich Compost left! Buy more at Maya's Market Stand.", Color(1.0, 0.65, 0.4))
		return false
	if fertilized and (crop_id == "" or is_mature()):
		return false

	GameManager.remove_item("fertilizer", 1)
	fertilized = true
	if crop_id != "" and not is_mature():
		growth_days += 1
	AudioManager.play_sfx("quest_complete")
	_pulse_node(_crop_root, Vector3(1.2, 1.25, 1.2))
	FloatingPopup.spawn(_popup_parent(), global_position, "Fertilized! +Growth", Color(1.0, 0.9, 0.35))
	refresh_visuals()
	return true


func _harvest(_actor: Node) -> bool:
	var crop := GameCatalog.get_crop(crop_id)
	if crop == null or not is_mature():
		return false

	var qty := 1 + GameManager.get_harvest_bonus()
	if is_pollinated:
		qty += 1
	GameManager.add_item(crop.id, qty)
	AudioManager.play_sfx("harvest_pop")

	var bonus_tag := " (Bee +1!)" if is_pollinated else ""
	FloatingPopup.spawn(_popup_parent(), global_position, "+%d %s%s" % [qty, crop.display_name, bonus_tag], Color(1.0, 0.92, 0.35))

	if crop.regrows:
		growth_days = maxi(1, crop.days_to_grow - crop.regrow_days)
	else:
		crop_id = ""
		growth_days = 0
		fertilized = false

	refresh_visuals()
	_pulse_node(_crop_root, Vector3(1.2, 0.8, 1.2))
	return true


func advance_day(is_rainy: bool) -> void:
	if not tilled:
		return
	if is_rainy:
		watered = true
	if crop_id != "" and watered:
		var crop := GameCatalog.get_crop(crop_id)
		if crop:
			var step := 1 + (1 if fertilized else 0)
			growth_days = mini(crop.days_to_grow, growth_days + step)
	watered = is_rainy
	refresh_visuals()


func refresh_visuals() -> void:
	if _soil_mat == null:
		return
	_weed_node.visible = not tilled

	if not tilled:
		_soil_mat.albedo_color = Color(0.32, 0.54, 0.23)
		_soil_mat.roughness = 0.95
		_soil_mesh.position.y = 0.025
	elif watered:
		_soil_mat.albedo_color = Color(0.20, 0.12, 0.06)
		_soil_mat.roughness = 0.55
		_soil_mesh.position.y = 0.038
	else:
		_soil_mat.albedo_color = Color(0.47, 0.31, 0.17)
		_soil_mat.roughness = 0.92
		_soil_mesh.position.y = 0.038

	_fert_badge.visible = tilled and (fertilized or is_pollinated)
	_rebuild_crop_mesh()


func _rebuild_crop_mesh() -> void:
	for c: Node in _crop_root.get_children():
		c.queue_free()

	if crop_id == "":
		return
	var crop := GameCatalog.get_crop(crop_id)
	if crop == null or crop.stage_paths.is_empty():
		return

	var stage_idx := 0
	if crop.days_to_grow > 0:
		var ratio := float(growth_days) / float(crop.days_to_grow)
		if ratio >= 1.0:
			stage_idx = crop.stage_paths.size() - 1
		elif ratio >= 0.6:
			stage_idx = mini(2, crop.stage_paths.size() - 1)
		elif ratio >= 0.3:
			stage_idx = mini(1, crop.stage_paths.size() - 1)
		else:
			stage_idx = 0

	var path: String = crop.stage_paths[stage_idx]
	var ps: PackedScene = _crop_scene_cache.get(path, null)
	if ps == null:
		ps = load(path) as PackedScene
		_crop_scene_cache[path] = ps
	if ps == null:
		return

	var y_off: float = crop.stage_y_offsets[stage_idx] if stage_idx < crop.stage_y_offsets.size() else 0.0
	var offsets: Array[Vector3] = [Vector3.ZERO]
	if crop.cluster_count == 2:
		offsets = [Vector3(-0.32, 0.0, -0.18), Vector3(0.32, 0.0, 0.18)]
	elif crop.cluster_count >= 3:
		offsets = [Vector3(-0.36, 0.0, -0.28), Vector3(0.36, 0.0, -0.22), Vector3(0.0, 0.0, 0.34)]

	for i: int in range(offsets.size()):
		var inst := ps.instantiate()
		if inst is Node3D:
			var n3 := inst as Node3D
			n3.scale = crop.crop_scale
			n3.position = offsets[i] + Vector3(0.0, y_off, 0.0)
			n3.rotation.y = float(i) * 1.1
		_crop_root.add_child(inst)


func _pulse_node(target: Node3D, peak_scale: Vector3) -> void:
	if target == null:
		return
	var tw := target.create_tween()
	tw.tween_property(target, "scale", peak_scale, 0.11).set_trans(Tween.TRANS_BACK)
	tw.tween_property(target, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC)


func _popup_parent() -> Node:
	var cs := get_tree().current_scene
	return cs if cs != null else get_parent()


func serialize() -> Dictionary:
	return {
		"tilled": tilled,
		"watered": watered,
		"fertilized": fertilized,
		"crop_id": crop_id,
		"growth_days": growth_days
	}


func deserialize(d: Dictionary) -> void:
	tilled = bool(d.get("tilled", false))
	watered = bool(d.get("watered", false))
	fertilized = bool(d.get("fertilized", false))
	crop_id = str(d.get("crop_id", ""))
	growth_days = int(d.get("growth_days", 0))
	refresh_visuals()
