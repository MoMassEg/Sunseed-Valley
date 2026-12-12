class_name Player3D
extends CharacterBody3D
## Top-down 3D farmer controller with smooth SpringArm camera, dual tile targeting, and animations.

signal prompt_updated(prompt_text: String)

const BASE_SPEED: float = 7.4
const SPRINT_MULT: float = 1.42
const ROTATE_SPEED: float = 13.0
const TARGET_REACH: float = 3.8
const INTERACT_REACH: float = 3.2

@export var player_model_scene: PackedScene = preload("res://assets/models/characters/Player_Farmer.glb")

var modal_locked: bool = false
var _action_lock_timer: float = 0.0
var _target_zoom: float = 14.5
var _current_anim: String = ""

var _visual_pivot: Node3D
var _anim_player: AnimationPlayer
var _proc_anim: ProceduralHumanoid
var _spring_arm: SpringArm3D
var _camera: Camera3D
var _target_ring: MeshInstance3D

var _focused_plot: Node = null
var _focused_interactable: Node = null
var _farm_grid: Node = null


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1

	_build_rig()
	_farm_grid = get_tree().get_first_node_in_group("farm_grid")


func _build_rig() -> void:
	if get_node_or_null("CollisionShape3D") == null:
		var col := CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var cap := CapsuleShape3D.new()
		cap.radius = 0.42
		cap.height = 1.55
		col.shape = cap
		col.position = Vector3(0.0, 0.85, 0.0)
		add_child(col)

	_visual_pivot = get_node_or_null("VisualPivot")
	if _visual_pivot == null:
		_visual_pivot = Node3D.new()
		_visual_pivot.name = "VisualPivot"
		add_child(_visual_pivot)

	if _visual_pivot.get_child_count() == 0 and player_model_scene:
		var model := player_model_scene.instantiate()
		model.scale = Vector3(0.96, 0.96, 0.96)
		_visual_pivot.add_child(model)
		_proc_anim = ProceduralHumanoid.new()
		model.add_child(_proc_anim)

	_anim_player = _find_anim_player(_visual_pivot)
	_play_anim("CharacterArmature|Idle")

	var cam_pivot := get_node_or_null("CameraPivot")
	if cam_pivot == null:
		cam_pivot = Node3D.new()
		cam_pivot.name = "CameraPivot"
		cam_pivot.position = Vector3(0.0, 1.2, 0.0)
		add_child(cam_pivot)

	_spring_arm = cam_pivot.get_node_or_null("SpringArm3D")
	if _spring_arm == null:
		_spring_arm = SpringArm3D.new()
		_spring_arm.name = "SpringArm3D"
		_spring_arm.collision_mask = 0
		_spring_arm.spring_length = _target_zoom
		_spring_arm.rotation_degrees = Vector3(-52.0, 0.0, 0.0)
		cam_pivot.add_child(_spring_arm)

	_camera = _spring_arm.get_node_or_null("Camera3D")
	if _camera == null:
		_camera = Camera3D.new()
		_camera.name = "Camera3D"
		_camera.fov = 46.0
		_camera.current = true
		_spring_arm.add_child(_camera)

	# World-space glowing selection ring for targeted soil plot
	_target_ring = MeshInstance3D.new()
	_target_ring.name = "TargetRing"
	var ring_mesh := BoxMesh.new()
	ring_mesh.size = Vector3(1.98, 0.05, 1.98)
	_target_ring.mesh = ring_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.9, 0.3, 0.38)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.25)
	mat.emission_energy_multiplier = 0.8
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_target_ring.material_override = mat
	_target_ring.top_level = true
	_target_ring.visible = false
	add_child(_target_ring)


func set_farm_grid(grid: Node) -> void:
	_farm_grid = grid


func _physics_process(delta: float) -> void:
	if _spring_arm:
		_spring_arm.spring_length = lerpf(_spring_arm.spring_length, _target_zoom, delta * 8.0)

	if modal_locked or get_tree().paused:
		velocity = Vector3.ZERO
		_play_anim("CharacterArmature|Idle")
		_target_ring.visible = false
		prompt_updated.emit("")
		return

	if _action_lock_timer > 0.0:
		_action_lock_timer -= delta

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_dir := Vector3(input_vec.x, 0.0, input_vec.y)
	if move_dir.length() > 1.0:
		move_dir = move_dir.normalized()

	var speed := BASE_SPEED * GameManager.get_speed_multiplier()
	if Input.is_action_pressed("sprint"):
		speed *= SPRINT_MULT

	if _action_lock_timer > 0.05:
		move_dir *= 0.25

	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = 0.0

	move_and_slide()

	if move_dir.length() > 0.08:
		var target_yaw := atan2(move_dir.x, move_dir.z)
		_visual_pivot.rotation.y = lerp_angle(_visual_pivot.rotation.y, target_yaw, delta * ROTATE_SPEED)
		if _action_lock_timer <= 0.0:
			var run_anim := "CharacterArmature|Run" if Input.is_action_pressed("sprint") else "CharacterArmature|Walk"
			_play_anim(run_anim)
	else:
		if _action_lock_timer <= 0.0:
			_play_anim("CharacterArmature|Idle")

	_update_focus_targets()


func _unhandled_input(event: InputEvent) -> void:
	if modal_locked or get_tree().paused:
		return

	if event.is_action_pressed("hotbar_1"):
		_select_tool(GameManager.Tool.HOE)
	elif event.is_action_pressed("hotbar_2"):
		_select_tool(GameManager.Tool.WATER)
	elif event.is_action_pressed("hotbar_3"):
		_select_tool(GameManager.Tool.SEED)
	elif event.is_action_pressed("hotbar_4"):
		_select_tool(GameManager.Tool.HARVEST)
	elif event.is_action_pressed("hotbar_5"):
		_select_tool(GameManager.Tool.FERTILIZER)
	elif event.is_action_pressed("cycle_seed"):
		GameManager.cycle_seed()
	elif event.is_action_pressed("eat_snack"):
		GameManager.eat_best_edible()
	elif event.is_action_pressed("interact"):
		_handle_primary_action(true)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_handle_primary_action(false)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_target_zoom = clampf(_target_zoom - 1.2, 9.0, 20.0)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_target_zoom = clampf(_target_zoom + 1.2, 9.0, 20.0)


func _select_tool(tool_idx: int) -> void:
	GameManager.selected_tool = tool_idx
	AudioManager.play_sfx("hotbar_switch", 0.03, -8.0)
	GameManager.state_changed.emit()


func _update_focus_targets() -> void:
	_focused_interactable = _find_nearest_interactable()
	_focused_plot = _find_target_plot()

	if _focused_plot != null:
		_target_ring.visible = true
		_target_ring.global_position = _focused_plot.global_position + Vector3(0.0, 0.06, 0.0)
	else:
		_target_ring.visible = false

	if _focused_interactable != null and _focused_interactable.has_method("get_prompt"):
		prompt_updated.emit("[E] " + str(_focused_interactable.get_prompt()))
	elif _focused_plot != null and _focused_plot.has_method("get_hover_hint"):
		prompt_updated.emit(str(_focused_plot.get_hover_hint()))
	else:
		prompt_updated.emit("")


func _find_nearest_interactable() -> Node:
	var best: Node = null
	var best_dist := INTERACT_REACH
	for node: Node in get_tree().get_nodes_in_group("interactable"):
		if not (node is Node3D) or not (node as Node3D).visible:
			continue
		if node.has_method("can_interact") and not node.can_interact():
			continue
		var d := global_position.distance_to((node as Node3D).global_position)
		if d < best_dist:
			best_dist = d
			best = node
	return best


func _find_target_plot() -> Node:
	if _farm_grid == null:
		_farm_grid = get_tree().get_first_node_in_group("farm_grid")
	if _farm_grid == null:
		return null

	# 1. Try mouse raycast onto y = 0 ground plane
	var mouse_pos := get_viewport().get_mouse_position()
	if _camera:
		var ray_origin := _camera.project_ray_origin(mouse_pos)
		var ray_dir := _camera.project_ray_normal(mouse_pos)
		if absf(ray_dir.y) > 0.001:
			var t := -ray_origin.y / ray_dir.y
			if t > 0.0:
				var hit_pos := ray_origin + ray_dir * t
				if global_position.distance_to(hit_pos) <= TARGET_REACH:
					var mouse_plot: Node = _farm_grid.get_plot_near(hit_pos, 1.25)
					if mouse_plot != null:
						return mouse_plot

	# 2. Fallback: nearest plot in front of player
	var forward := Vector3(sin(_visual_pivot.rotation.y), 0.0, cos(_visual_pivot.rotation.y))
	var probe_pos := global_position + forward * 1.4
	var front_plot: Node = _farm_grid.get_plot_near(probe_pos, 1.85)
	if front_plot != null and global_position.distance_to(front_plot.global_position) <= TARGET_REACH:
		return front_plot
	return null


func _handle_primary_action(prefer_interactable: bool) -> void:
	if prefer_interactable and _focused_interactable != null:
		_face_point((_focused_interactable as Node3D).global_position)
		_focused_interactable.interact(self)
		return

	if not prefer_interactable and _focused_interactable != null and _focused_plot == null:
		_face_point((_focused_interactable as Node3D).global_position)
		_focused_interactable.interact(self)
		return

	if _focused_plot != null and _focused_plot.has_method("apply_tool"):
		_face_point(_focused_plot.global_position)
		var ok: bool = _focused_plot.apply_tool(GameManager.selected_tool, self)
		if ok:
			_action_lock_timer = 0.28
			_play_anim("CharacterArmature|Punch")
		return

	if _focused_interactable != null:
		_face_point((_focused_interactable as Node3D).global_position)
		_focused_interactable.interact(self)


func _face_point(target_pos: Vector3) -> void:
	var diff := target_pos - global_position
	diff.y = 0.0
	if diff.length() > 0.05:
		_visual_pivot.rotation.y = atan2(diff.x, diff.z)


func _play_anim(anim_name: String) -> void:
	if _proc_anim != null:
		if anim_name == "CharacterArmature|Punch":
			_proc_anim.play_action()
		elif anim_name == "CharacterArmature|Run":
			_proc_anim.set_state(ProceduralHumanoid.State.RUN)
		elif anim_name == "CharacterArmature|Walk":
			_proc_anim.set_state(ProceduralHumanoid.State.WALK)
		else:
			_proc_anim.set_state(ProceduralHumanoid.State.IDLE)

	if _anim_player == null or _current_anim == anim_name:
		return
	if _anim_player.has_animation(anim_name):
		_current_anim = anim_name
		_anim_player.play(anim_name, 0.14)


func _find_anim_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c: Node in root.get_children():
		var found := _find_anim_player(c)
		if found != null:
			return found
	return null
