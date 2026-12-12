class_name TitleScreen
extends Node
## Interactive 3D diorama title screen with Continue Save, New Farm, and Controls panel.

const MAIN_WORLD_SCENE := "res://scenes/main/main_world.tscn"

var _cam_pivot: Node3D
var _controls_panel: PanelContainer


func _ready() -> void:
	get_tree().paused = false
	_build_3d_diorama()
	_build_ui()


func _process(delta: float) -> void:
	if _cam_pivot:
		_cam_pivot.rotation.y += delta * 0.18


func _build_3d_diorama() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var smat := ProceduralSkyMaterial.new()
	smat.sky_top_color = Color(0.32, 0.62, 0.92)
	smat.sky_horizon_color = Color(0.82, 0.88, 0.95)
	smat.ground_bottom_color = Color(0.28, 0.50, 0.24)
	smat.ground_horizon_color = Color(0.70, 0.84, 0.78)
	sky.sky_material = smat
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.65
	env.environment = e
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 35.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	var ground := MeshInstance3D.new()
	var gm := CylinderMesh.new()
	gm.top_radius = 12.0
	gm.bottom_radius = 12.5
	gm.height = 0.6
	ground.mesh = gm
	ground.position = Vector3(0.0, -0.3, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.62, 0.27)
	ground.material_override = mat
	add_child(ground)

	_spawn_prop("res://assets/models/buildings/House_1.glb", Vector3(-3.2, 0.0, -2.5), Vector3(1.9, 1.9, 1.9), 0.35)
	_spawn_prop("res://assets/models/buildings/Windmill_FirstAge.glb", Vector3(4.2, 0.0, -2.8), Vector3(2.4, 2.4, 2.4), -0.4)
	_spawn_prop("res://assets/models/crops/Pumpkin_4.glb", Vector3(-1.0, 0.04, 2.2), Vector3.ONE, 0.2)
	_spawn_prop("res://assets/models/crops/Wheat_4.glb", Vector3(1.2, 0.0, 2.4), Vector3(1.5, 1.3, 1.5), 0.0)
	_spawn_prop("res://assets/models/crops/Wheat_4.glb", Vector3(1.8, 0.0, 2.1), Vector3(1.5, 1.3, 1.5), 0.8)
	_spawn_prop("res://assets/models/crops/Corn_4.glb", Vector3(0.2, 0.0, 3.0), Vector3(0.85, 0.85, 0.85), 0.1)
	_spawn_prop("res://assets/models/nature/BirchTree_Autumn_1.glb", Vector3(-6.2, 0.0, 1.8), Vector3(1.2, 1.2, 1.2), 0.0)
	_spawn_prop("res://assets/models/nature/Tree1.glb", Vector3(6.4, 0.0, 2.0), Vector3(1.0, 1.0, 1.0), 0.5)
	_spawn_prop("res://assets/models/characters/Cow.glb", Vector3(3.5, 0.0, 1.8), Vector3(0.32, 0.32, 0.32), -0.8)
	var farmer_inst := _spawn_prop("res://assets/models/characters/Player_Farmer.glb", Vector3(-0.6, 0.0, 0.2), Vector3(0.95, 0.95, 0.95), 0.2)
	if farmer_inst:
		farmer_inst.add_child(ProceduralHumanoid.new())
	_spawn_prop("res://assets/models/buildings/Well.glb", Vector3(-4.2, 0.4, 3.0), Vector3(1.6, 1.6, 1.6), 0.2)
	_spawn_prop("res://assets/models/props/Cart.glb", Vector3(2.8, 0.0, 4.2), Vector3(1.9, 1.9, 1.9), -0.6)
	_spawn_prop("res://assets/models/crops/Flower_4.glb", Vector3(-2.1, 0.0, 3.8), Vector3(1.6, 1.6, 1.6), 0.4)
	_spawn_prop("res://assets/models/crops/Watermelon_4.glb", Vector3(1.2, 0.18, 4.3), Vector3(0.95, 0.95, 0.95), 0.5)

	_cam_pivot = Node3D.new()
	add_child(_cam_pivot)
	var cam := Camera3D.new()
	cam.position = Vector3(0.0, 7.5, 11.5)
	cam.rotation_degrees = Vector3(-32.0, 0.0, 0.0)
	cam.current = true
	_cam_pivot.add_child(cam)


func _spawn_prop(path: String, pos: Vector3, scale_v: Vector3, rot_y: float) -> Node:
	var ps := load(path) as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate()
	if inst is Node3D:
		var n3 := inst as Node3D
		n3.position = pos
		n3.scale = scale_v
		n3.rotation.y = rot_y
	add_child(inst)
	return inst


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_top", 48)
	ui.add_child(margin)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	panel.custom_minimum_size = Vector2(420, 0)
	panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.12, 0.09, 0.06, 0.90), Color(0.92, 0.74, 0.36), 14, 24))
	margin.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "SUNSEED VALLEY"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.38))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Join Lengweny in a 3D Top-Down Farming & Valley Restoration Adventure"
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	vbox.add_child(sub)

	if SaveManager.has_save():
		var cont_btn := Button.new()
		cont_btn.text = "Continue Saved Farm"
		cont_btn.custom_minimum_size = Vector2(0, 44)
		UITheme.style_button(cont_btn, true)
		cont_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			get_tree().root.set_meta("load_saved_game", true)
			get_tree().change_scene_to_file(MAIN_WORLD_SCENE)
		)
		vbox.add_child(cont_btn)

	var new_btn := Button.new()
	new_btn.text = "Start New Homestead"
	new_btn.custom_minimum_size = Vector2(0, 44)
	UITheme.style_button(new_btn, not SaveManager.has_save())
	new_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameManager.reset_new_game()
		get_tree().root.set_meta("load_saved_game", false)
		get_tree().change_scene_to_file(MAIN_WORLD_SCENE)
	)
	vbox.add_child(new_btn)

	var ctrl_btn := Button.new()
	ctrl_btn.text = "Controls & Overview"
	ctrl_btn.custom_minimum_size = Vector2(0, 40)
	UITheme.style_button(ctrl_btn)
	ctrl_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_controls_panel.visible = not _controls_panel.visible
	)
	vbox.add_child(ctrl_btn)

	var quit_btn := Button.new()
	quit_btn.text = "Quit"
	quit_btn.custom_minimum_size = Vector2(0, 40)
	UITheme.style_button(quit_btn)
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	vbox.add_child(quit_btn)

	_controls_panel = PanelContainer.new()
	_controls_panel.visible = false
	_controls_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.10, 0.08, 0.05, 0.92), Color(0.75, 0.60, 0.34), 10, 14))
	vbox.add_child(_controls_panel)

	var clbl := Label.new()
	clbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clbl.text = (
		"• WASD / Arrows to move  |  Shift to sprint\n"
		+ "• 1-5 to switch tools  |  Q to switch seed\n"
		+ "• Left Click or E to till, plant, water, harvest & talk\n"
		+ "• Restore the Windmill, unlock all 3 zones, and complete the 4 Shrine Bundles!"
	)
	_controls_panel.add_child(clbl)
