class_name ProceduralHumanoid
extends Node
## Procedural Skeleton3D animation driver for rigged humanoid GLBs without baked AnimationClips.

enum State {
	IDLE = 0,
	WALK = 1,
	RUN = 2,
	ACTION = 3,
	WAVE = 4
}

@export var look_at_player: bool = false
@export var elder_plump: bool = false

var current_state: State = State.IDLE
var _phase: float = 0.0
var _action_timer: float = 0.0
var _wave_timer: float = 0.0
var _skeleton: Skeleton3D
var _model_root: Node3D
var _model_to_skel: Basis = Basis.IDENTITY
var _bone_cache: Dictionary = {}


func _ready() -> void:
	_phase = randf() * TAU
	call_deferred("_bind_skeleton")


func _bind_skeleton() -> void:
	_model_root = get_parent() as Node3D
	if _model_root == null:
		return
	_skeleton = _find_skeleton(_model_root)
	if _skeleton == null:
		return

	# Compute pure orthonormal rotation from model_root space to Skeleton3D space
	var sk_rel_basis := Basis.IDENTITY
	var cur: Node = _skeleton
	while cur != null and cur != _model_root:
		if cur is Node3D:
			sk_rel_basis = (cur as Node3D).transform.basis * sk_rel_basis
		cur = cur.get_parent()
	_model_to_skel = sk_rel_basis.orthonormalized().inverse()

	for bname: String in [
		"Hips", "Abdomen", "Torso", "Chest", "Neck", "Head",
		"UpperArm.L", "LowerArm.L", "Hand.L", "UpperArm.R", "LowerArm.R", "Hand.R",
		"UpperLeg.L", "LowerLeg.L", "UpperLeg.R", "LowerLeg.R"
	]:
		var idx := _skeleton.find_bone(bname)
		if idx >= 0:
			var p_idx := _skeleton.get_bone_parent(idx)
			var parent_rest_b := _skeleton.get_bone_global_rest(p_idx).basis.orthonormalized() if p_idx >= 0 else Basis.IDENTITY
			_bone_cache[bname] = {
				"idx": idx,
				"rest_q": _skeleton.get_bone_rest(idx).basis.get_rotation_quaternion(),
				"rest_pos": _skeleton.get_bone_rest(idx).origin,
				"parent_inv": parent_rest_b.inverse()
			}

	if elder_plump:
		_apply_elder_proportions()
		_attach_grandma_outfit()
		_attach_grandma_head_props()
		_attach_walking_cane()

	_apply_pose(0.0)


func _apply_elder_proportions() -> void:
	# Plump lower body/tummy + gentle narrow shoulders so Grandma silhouette feels soft & cozy
	_set_bone_scale("Hips", Vector3(1.36, 0.90, 1.42))
	_set_bone_scale("Abdomen", Vector3(1.18, 1.0, 1.26))
	_set_bone_scale("Torso", Vector3(0.95, 0.96, 1.02))
	_set_bone_scale("Chest", Vector3(0.82, 1.0, 0.88))
	_set_bone_scale("Neck", Vector3(0.94, 1.0, 0.94))
	_set_bone_scale("Head", Vector3(0.86, 1.05, 0.82))
	_set_bone_scale("UpperArm.L", Vector3(1.18, 1.0, 1.18))
	_set_bone_scale("UpperArm.R", Vector3(1.18, 1.0, 1.18))
	_set_bone_scale("Hand.L", Vector3(0.85, 0.9, 0.85))
	_set_bone_scale("Hand.R", Vector3(0.85, 0.9, 0.85))


func _set_bone_scale(bone_name: String, sc: Vector3) -> void:
	if not _bone_cache.has(bone_name):
		return
	var idx: int = int(_bone_cache[bone_name]["idx"])
	_skeleton.set_bone_pose_scale(idx, sc)


func _attach_grandma_outfit() -> void:
	if _skeleton == null or _skeleton.find_bone("Hips") < 0:
		return
	var attach := BoneAttachment3D.new()
	attach.bone_name = "Hips"
	_skeleton.add_child(attach)

	var root := Node3D.new()
	# Undo Hips scale so skirt/apron proportions stay crisp and attach in meter units
	root.scale = Vector3(0.0074, 0.011, 0.0070)
	attach.add_child(root)

	var dress_mat := StandardMaterial3D.new()
	dress_mat.albedo_color = Color(0.47, 0.25, 0.34)
	dress_mat.roughness = 0.88

	var apron_mat := StandardMaterial3D.new()
	apron_mat.albedo_color = Color(0.96, 0.94, 0.88)
	apron_mat.roughness = 0.85

	var shawl_mat := StandardMaterial3D.new()
	shawl_mat.albedo_color = Color(0.84, 0.72, 0.62)
	shawl_mat.roughness = 0.92

	# Long full Grandma skirt covering legs down to ankles
	var skirt := MeshInstance3D.new()
	var sk_mesh := CylinderMesh.new()
	sk_mesh.top_radius = 0.26
	sk_mesh.bottom_radius = 0.42
	sk_mesh.height = 0.76
	skirt.mesh = sk_mesh
	skirt.material_override = dress_mat
	skirt.position = Vector3(0.0, -0.34, 0.0)
	root.add_child(skirt)

	# Plump rounded Grandma belly/cardigan middle
	var belly := MeshInstance3D.new()
	var b_mesh := SphereMesh.new()
	b_mesh.radius = 0.28
	b_mesh.height = 0.48
	belly.mesh = b_mesh
	belly.material_override = dress_mat
	belly.position = Vector3(0.0, 0.14, 0.05)
	belly.scale = Vector3(1.06, 1.0, 1.12)
	root.add_child(belly)

	# Crisp white Grandma apron (front skirt panel + bib + waistband)
	var apron := MeshInstance3D.new()
	var ap_mesh := CylinderMesh.new()
	ap_mesh.top_radius = 0.23
	ap_mesh.bottom_radius = 0.36
	ap_mesh.height = 0.60
	apron.mesh = ap_mesh
	apron.material_override = apron_mat
	apron.position = Vector3(0.0, -0.25, 0.08)
	apron.scale = Vector3(0.88, 1.0, 0.85)
	root.add_child(apron)

	var bib := MeshInstance3D.new()
	var bib_mesh := BoxMesh.new()
	bib_mesh.size = Vector3(0.24, 0.24, 0.08)
	bib.mesh = bib_mesh
	bib.material_override = apron_mat
	bib.position = Vector3(0.0, 0.32, 0.21)
	root.add_child(bib)

	# Cozy knitted shawl wrap draped gently over shoulders
	var shawl := MeshInstance3D.new()
	var sh_mesh := TorusMesh.new()
	sh_mesh.inner_radius = 0.13
	sh_mesh.outer_radius = 0.26
	shawl.mesh = sh_mesh
	shawl.material_override = shawl_mat
	shawl.position = Vector3(0.0, 0.39, 0.01)
	shawl.scale = Vector3(1.18, 0.48, 0.96)
	root.add_child(shawl)


func _attach_grandma_head_props() -> void:
	if _skeleton == null or _skeleton.find_bone("Head") < 0:
		return
	var attach := BoneAttachment3D.new()
	attach.bone_name = "Head"
	_skeleton.add_child(attach)

	var root := Node3D.new()
	root.scale = Vector3(0.01, 0.01, 0.01)
	attach.add_child(root)

	# Silver-white Grandma Hair Bun on back-top of head
	var bun := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.095
	bm.height = 0.17
	bun.mesh = bm
	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color(0.88, 0.89, 0.92)
	hair_mat.roughness = 0.85
	bun.material_override = hair_mat
	bun.position = Vector3(0.0, 0.21, -0.13)
	root.add_child(bun)

	# Cute round gold/dark Grandma reading glasses
	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.22, 0.16, 0.10)
	frame_mat.metallic = 0.6
	frame_mat.roughness = 0.35

	for side: float in [-0.044, 0.044]:
		var rim := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.022
		tm.outer_radius = 0.032
		rim.mesh = tm
		rim.material_override = frame_mat
		rim.position = Vector3(side, 0.115, 0.165)
		rim.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		root.add_child(rim)

	var bridge := MeshInstance3D.new()
	var brm := BoxMesh.new()
	brm.size = Vector3(0.036, 0.009, 0.009)
	bridge.mesh = brm
	bridge.material_override = frame_mat
	bridge.position = Vector3(0.0, 0.120, 0.168)
	root.add_child(bridge)


func _attach_walking_cane() -> void:
	if _model_root == null:
		return
	var cane_root := Node3D.new()
	cane_root.name = "ElderCane"
	cane_root.position = Vector3(0.46, 0.0, 0.20)
	_model_root.add_child(cane_root)

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.36, 0.20, 0.09)
	wood_mat.roughness = 0.82

	var shaft := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.026
	cm.bottom_radius = 0.020
	cm.height = 0.86
	shaft.mesh = cm
	shaft.material_override = wood_mat
	shaft.position = Vector3(0.0, 0.43, 0.0)
	cane_root.add_child(shaft)

	var knob := MeshInstance3D.new()
	var handle := BoxMesh.new()
	handle.size = Vector3(0.05, 0.045, 0.13)
	knob.mesh = handle
	knob.material_override = wood_mat
	knob.position = Vector3(0.0, 0.87, 0.03)
	cane_root.add_child(knob)


func set_state(new_state: State) -> void:
	if new_state == State.ACTION:
		_action_timer = 0.30
		current_state = State.ACTION
		return
	if new_state == State.WAVE:
		_wave_timer = 1.6
		current_state = State.WAVE
		return
	if _action_timer > 0.0 or _wave_timer > 0.0:
		return
	current_state = new_state


func play_action() -> void:
	set_state(State.ACTION)


func play_wave() -> void:
	set_state(State.WAVE)


func _process(delta: float) -> void:
	if _skeleton == null or get_tree().paused:
		return

	if _action_timer > 0.0:
		_action_timer -= delta
		if _action_timer <= 0.0:
			current_state = State.IDLE
	elif _wave_timer > 0.0:
		_wave_timer -= delta
		if _wave_timer <= 0.0:
			current_state = State.IDLE

	var speed := 2.2
	match current_state:
		State.WALK:
			speed = 9.0
		State.RUN:
			speed = 13.5
		State.ACTION:
			speed = 14.0
		State.WAVE:
			speed = 7.5
	_phase += delta * speed
	_apply_pose(delta)


func _apply_pose(_delta: float) -> void:
	var breath := sin(_phase)

	# Base relaxed standing arm drop from T-pose (model +Z forward, +X left, +Y up)
	var arm_l_drop := Quaternion(Vector3.BACK, -1.36)
	var arm_r_drop := Quaternion(Vector3.BACK, 1.36)
	var elbow_l_q := Quaternion(Vector3.RIGHT, -0.24)
	var elbow_r_q := Quaternion(Vector3.RIGHT, -0.24)

	var arm_l_swing := Quaternion.IDENTITY
	var arm_r_swing := Quaternion.IDENTITY
	var leg_l_q := Quaternion.IDENTITY
	var leg_r_q := Quaternion.IDENTITY
	var knee_l_q := Quaternion.IDENTITY
	var knee_r_q := Quaternion.IDENTITY
	var torso_q := Quaternion(Vector3.RIGHT, (-0.18 if elder_plump else 0.0) + breath * 0.025)
	var chest_q := Quaternion(Vector3.RIGHT, (-0.10 if elder_plump else 0.0) + breath * 0.03)
	var head_q := Quaternion(Vector3.RIGHT, (0.20 if elder_plump else 0.0) - breath * 0.025)
	var hip_bob := 0.0

	match current_state:
		State.IDLE:
			if elder_plump:
				# Left hand rests cleanly forward on top of the cane; right arm rests naturally by hip
				arm_l_drop = Quaternion(Vector3.BACK, -1.26)
				arm_r_drop = Quaternion(Vector3.BACK, 1.24)
				arm_l_swing = Quaternion(Vector3.RIGHT, -0.35)
				arm_r_swing = Quaternion(Vector3.BACK, -breath * 0.03) * Quaternion(Vector3.RIGHT, -0.08)
				elbow_l_q = Quaternion(Vector3.RIGHT, -0.52)
			else:
				arm_l_swing = Quaternion(Vector3.BACK, breath * 0.035) * Quaternion(Vector3.RIGHT, -0.05)
				arm_r_swing = Quaternion(Vector3.BACK, -breath * 0.035) * Quaternion(Vector3.RIGHT, -0.05)
			if look_at_player:
				head_q = _compute_npc_head_look() * head_q

		State.WALK, State.RUN:
			var is_run := (current_state == State.RUN)
			var leg_amp := 0.72 if is_run else 0.48
			var arm_amp := 0.62 if is_run else 0.40
			var s := sin(_phase)
			hip_bob = absf(cos(_phase)) * (0.0005 if is_run else 0.0003)

			leg_l_q = Quaternion(Vector3.RIGHT, -s * leg_amp)
			leg_r_q = Quaternion(Vector3.RIGHT, s * leg_amp)
			knee_l_q = Quaternion(Vector3.RIGHT, maxf(0.0, s) * (0.75 if is_run else 0.45))
			knee_r_q = Quaternion(Vector3.RIGHT, maxf(0.0, -s) * (0.75 if is_run else 0.45))

			arm_l_swing = Quaternion(Vector3.RIGHT, s * arm_amp)
			arm_r_swing = Quaternion(Vector3.RIGHT, -s * arm_amp)
			elbow_l_q = Quaternion(Vector3.RIGHT, -0.45 if is_run else -0.30)
			elbow_r_q = Quaternion(Vector3.RIGHT, -0.45 if is_run else -0.30)

			torso_q = Quaternion(Vector3.RIGHT, -0.16 if is_run else -0.06) * Quaternion(Vector3.UP, s * 0.08)
			chest_q = Quaternion(Vector3.UP, -s * 0.06)

		State.ACTION:
			var t := 1.0 - clampf(_action_timer / 0.30, 0.0, 1.0)
			var swing := sin(t * PI)
			torso_q = Quaternion(Vector3.RIGHT, -swing * 0.32)
			arm_l_swing = Quaternion(Vector3.RIGHT, -0.3 - swing * 1.15)
			arm_r_swing = Quaternion(Vector3.RIGHT, -0.3 - swing * 1.15)
			elbow_l_q = Quaternion(Vector3.RIGHT, -0.55)
			elbow_r_q = Quaternion(Vector3.RIGHT, -0.55)

		State.WAVE:
			var w := sin(_phase)
			arm_r_drop = Quaternion(Vector3.BACK, -0.85 + w * 0.35)
			arm_r_swing = Quaternion(Vector3.RIGHT, -0.35)
			elbow_r_q = Quaternion(Vector3.RIGHT, -0.65)
			head_q = Quaternion(Vector3.RIGHT, -0.06 + w * 0.04)

	_set_bone_model_q("Torso", torso_q)
	_set_bone_model_q("Chest", chest_q)
	_set_bone_model_q("Head", head_q)
	_set_bone_model_q("UpperArm.L", arm_l_swing * arm_l_drop)
	_set_bone_model_q("UpperArm.R", arm_r_swing * arm_r_drop)
	_set_bone_model_q("LowerArm.L", elbow_l_q)
	_set_bone_model_q("LowerArm.R", elbow_r_q)
	_set_bone_model_q("UpperLeg.L", leg_l_q)
	_set_bone_model_q("UpperLeg.R", leg_r_q)
	_set_bone_model_q("LowerLeg.L", knee_l_q)
	_set_bone_model_q("LowerLeg.R", knee_r_q)

	if _bone_cache.has("Hips"):
		var h: Dictionary = _bone_cache["Hips"]
		_skeleton.set_bone_pose_position(int(h["idx"]), (h["rest_pos"] as Vector3) + Vector3(0.0, 0.0, hip_bob))


func _compute_npc_head_look() -> Quaternion:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or _model_root == null:
		return Quaternion.IDENTITY
	var dist := _model_root.global_position.distance_to(player.global_position)
	if dist > 8.0:
		return Quaternion.IDENTITY
	var local_target := _model_root.to_local(player.global_position)
	var yaw := clampf(atan2(local_target.x, local_target.z), -0.65, 0.65)
	return Quaternion(Vector3.UP, yaw)


func _set_bone_model_q(bone_name: String, q_model: Quaternion) -> void:
	if not _bone_cache.has(bone_name):
		return
	var info: Dictionary = _bone_cache[bone_name]
	var idx: int = int(info["idx"])
	var rest_q: Quaternion = info["rest_q"]
	var parent_inv: Basis = info["parent_inv"]

	var angle := q_model.get_angle()
	if absf(angle) < 0.0001:
		_skeleton.set_bone_pose_rotation(idx, rest_q)
		return
	var axis_model := q_model.get_axis().normalized()
	var axis_skel := (_model_to_skel * axis_model).normalized()
	var axis_parent := (parent_inv * axis_skel).normalized()
	var q_parent := Quaternion(axis_parent, angle)
	_skeleton.set_bone_pose_rotation(idx, q_parent * rest_q)


func _find_skeleton(root: Node) -> Skeleton3D:
	if root is Skeleton3D:
		return root as Skeleton3D
	for c: Node in root.get_children():
		var found := _find_skeleton(c)
		if found != null:
			return found
	return null
