class_name MainWorld
extends Node3D
## Root gameplay scene coordinating 3D valley zones, lighting/weather, player, UI modals, and save/load.

const TITLE_SCENE := "res://scenes/main/title_screen.tscn"

var _farm_grid: FarmGrid
var _player: Player3D
var _world_refs: Dictionary = {}

var _sun: DirectionalLight3D
var _env: WorldEnvironment
var _sky_mat: ProceduralSkyMaterial
var _rain_particles: GPUParticles3D
var _fade_rect: ColorRect

var _hud: GameHUD
var _dialogue: DialogueBox
var _shop: ShopModal
var _windmill: WindmillModal
var _shrine: ShrineModal
var _journal: JournalModal
var _pause: PauseMenu
var _victory: VictoryScreen

var _sleeping: bool = false


func _ready() -> void:
	get_tree().paused = false
	_setup_environment()
	_setup_world()
	_setup_ui()

	if get_tree().root.get_meta("load_saved_game", false):
		get_tree().root.set_meta("load_saved_game", false)
		SaveManager.load_game(_farm_grid)

	_sync_world_gates()
	TimeManager.time_updated.connect(_on_time_updated)
	TimeManager.weather_changed.connect(_on_weather_changed)
	GameManager.victory_achieved.connect(_on_victory_achieved)
	_on_time_updated(TimeManager.hour)
	_on_weather_changed(TimeManager.is_rainy)


func _process(_delta: float) -> void:
	if _rain_particles and _player:
		_rain_particles.global_position = _player.global_position + Vector3(0.0, 11.0, 0.0)


func _setup_environment() -> void:
	_env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky_mat = ProceduralSkyMaterial.new()
	_sky_mat.sky_top_color = Color(0.32, 0.62, 0.92)
	_sky_mat.sky_horizon_color = Color(0.80, 0.88, 0.96)
	_sky_mat.ground_bottom_color = Color(0.28, 0.50, 0.24)
	_sky_mat.ground_horizon_color = Color(0.68, 0.82, 0.78)
	sky.sky_material = _sky_mat
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.65
	_env.environment = e
	add_child(_env)

	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 75.0
	_sun.light_energy = 1.25
	add_child(_sun)

	# Rain Particle Curtain
	_rain_particles = GPUParticles3D.new()
	_rain_particles.amount = 380
	_rain_particles.lifetime = 0.85
	_rain_particles.emitting = false
	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(16.0, 0.5, 14.0)
	pmat.direction = Vector3(-0.15, -1.0, 0.0)
	pmat.spread = 4.0
	pmat.initial_velocity_min = 16.0
	pmat.initial_velocity_max = 20.0
	pmat.gravity = Vector3.ZERO
	_rain_particles.process_material = pmat
	var drop := BoxMesh.new()
	drop.size = Vector3(0.04, 0.55, 0.04)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.68, 0.85, 1.0, 0.55)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.material = dmat
	_rain_particles.draw_pass_1 = drop
	add_child(_rain_particles)


func _setup_world() -> void:
	_farm_grid = FarmGrid.new()
	add_child(_farm_grid)
	_farm_grid.generate_plots()

	_world_refs = ValleyWorldBuilder.build_valley(self, _farm_grid, _on_world_interactable)

	_player = Player3D.new()
	_player.position = Vector3(-5.5, 0.0, 6.2)
	add_child(_player)
	_player.set_farm_grid(_farm_grid)


func _setup_ui() -> void:
	_hud = GameHUD.new()
	add_child(_hud)
	_player.prompt_updated.connect(_hud.set_prompt)
	_hud.journal_requested.connect(_open_journal)
	_hud.pause_requested.connect(_open_pause)

	_dialogue = DialogueBox.new()
	add_child(_dialogue)
	_dialogue.closed.connect(_on_modal_closed)

	_shop = ShopModal.new()
	add_child(_shop)
	_shop.closed.connect(_on_modal_closed)

	_windmill = WindmillModal.new()
	add_child(_windmill)
	_windmill.closed.connect(_on_modal_closed)

	_shrine = ShrineModal.new()
	add_child(_shrine)
	_shrine.closed.connect(_on_modal_closed)

	_journal = JournalModal.new()
	add_child(_journal)
	_journal.closed.connect(_on_modal_closed)

	_pause = PauseMenu.new()
	add_child(_pause)
	_pause.closed.connect(_on_modal_closed)
	_pause.save_requested.connect(func() -> void:
		if SaveManager.save_game(_farm_grid):
			AudioManager.play_sfx("quest_complete")
			GameManager.push_notice("Game saved successfully!", Color(0.6, 1.0, 0.65))
	)
	_pause.fast_forward_day_requested.connect(_perform_sleep_advance_day)
	_pause.quit_to_title_requested.connect(func() -> void: get_tree().change_scene_to_file(TITLE_SCENE))

	_victory = VictoryScreen.new()
	add_child(_victory)
	_victory.continue_playing.connect(_on_modal_closed)
	_victory.return_to_title.connect(func() -> void: get_tree().change_scene_to_file(TITLE_SCENE))

	# Smooth fade overlay for sleeping overnight
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 30
	add_child(fade_layer)
	_fade_rect = ColorRect.new()
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.color = Color(0.03, 0.03, 0.06, 0.0)
	fade_layer.add_child(_fade_rect)


func _unhandled_input(event: InputEvent) -> void:
	if _is_any_modal_open() or _sleeping:
		return
	if event.is_action_pressed("toggle_journal"):
		get_viewport().set_input_as_handled()
		_open_journal()
	elif event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_open_pause()


func _is_any_modal_open() -> bool:
	return _dialogue.visible or _shop.visible or _windmill.visible or _shrine.visible or _journal.visible or _pause.visible or _victory.visible


func _on_modal_closed() -> void:
	_player.modal_locked = _is_any_modal_open()


func _open_journal() -> void:
	if _is_any_modal_open():
		return
	_player.modal_locked = true
	_journal.open(0)


func _open_pause() -> void:
	if _is_any_modal_open():
		return
	_player.modal_locked = true
	_pause.open()


func _on_world_interactable(action_id: String, payload: String, _actor: Node) -> void:
	if _is_any_modal_open() or _sleeping:
		return

	match action_id:
		"sleep_house":
			_perform_sleep_advance_day()
		"refill_well":
			GameManager.refill_water()
			FloatingPopup.spawn(self, _player.global_position, "Water Full!", Color(0.45, 0.85, 1.0))
		"ship_produce":
			var earned := GameManager.sell_all_produce()
			if earned > 0:
				FloatingPopup.spawn(self, _player.global_position, "+%dg Shipped!" % earned, Color(1.0, 0.88, 0.3))
		"pet_dog":
			AudioManager.play_sfx("forage_pop")
			FloatingPopup.spawn(self, _player.global_position, "Sunny wags happily! ♥", Color(1.0, 0.72, 0.78))
		"talk_npc":
			_player.modal_locked = true
			var npc_anim: ProceduralHumanoid = _world_refs.get("npc_" + payload, null)
			if npc_anim:
				npc_anim.play_wave()
			var speaker_map := {"renada": "Elder Renada", "maya": "Maya the Merchant", "pip": "Pip the Botanist"}
			var speaker: String = str(speaker_map.get(payload, "Villager"))
			var lines := GameCatalog.get_npc_dialogue(payload, GameManager.prosperity_score, GameManager.zone2_unlocked, GameManager.zone3_unlocked, GameManager.orders_completed)
			_dialogue.open_dialogue(speaker, lines)
		"read_lore":
			GameManager.unlock_lore(payload)
			var entry: Dictionary = GameCatalog.get_lore_tablets().get(payload, {})
			if not entry.is_empty():
				_player.modal_locked = true
				_dialogue.open_dialogue(str(entry["title"]), [str(entry["text"])])
		"open_shop":
			_player.modal_locked = true
			_shop.open(0)
		"open_orders":
			_player.modal_locked = true
			_shop.open(2)
		"open_windmill":
			if not GameManager.windmill_repaired:
				if GameManager.prosperity_score >= 400 or GameManager.spend_gold(100):
					GameManager.windmill_repaired = true
					AudioManager.play_sfx("quest_complete")
					GameManager.push_notice("Old Windmill Repaired! Artisan Crafting unlocked!", Color(0.6, 1.0, 0.65))
					_sync_world_gates()
					_player.modal_locked = true
					_windmill.open()
				else:
					AudioManager.play_sfx("action_error")
					GameManager.push_notice("Need 100 Gold or 400 Prosperity to repair the Windmill!", Color(1.0, 0.6, 0.4))
			else:
				_player.modal_locked = true
				_windmill.open()
		"unlock_zone2":
			if GameManager.prosperity_score >= 250 or GameManager.spend_gold(150):
				GameManager.zone2_unlocked = true
				AudioManager.play_sfx("quest_complete")
				GameManager.push_notice("Riverbend Bridge repaired! Welcome to Zone 2!", Color(0.6, 1.0, 0.65))
				GameManager.generate_daily_orders()
				_sync_world_gates()
			else:
				AudioManager.play_sfx("action_error")
				GameManager.push_notice("Need 150 Gold or 250 Prosperity to repair Riverbend Bridge!", Color(1.0, 0.6, 0.4))
		"unlock_zone3":
			if GameManager.prosperity_score >= 800 or GameManager.spend_gold(200):
				GameManager.zone3_unlocked = true
				AudioManager.play_sfx("quest_complete")
				GameManager.push_notice("Whispering Orchard Gate opened! Welcome to Zone 3!", Color(0.6, 1.0, 0.65))
				GameManager.generate_daily_orders()
				_sync_world_gates()
			else:
				AudioManager.play_sfx("action_error")
				GameManager.push_notice("Need 200 Gold or 800 Prosperity to open Whispering Orchard!", Color(1.0, 0.6, 0.4))
		"milk_cow":
			if GameManager.cow_milked_today:
				AudioManager.play_sfx("action_error")
				GameManager.push_notice("Buttercup has already given milk today. Check back tomorrow!", Color(0.95, 0.85, 0.6))
			else:
				GameManager.cow_milked_today = true
				GameManager.add_item("milk", 1)
				AudioManager.play_sfx("forage_pop")
				FloatingPopup.spawn(self, _player.global_position, "+1 Fresh Milk", Color(1.0, 0.98, 0.88))
				_sync_world_gates()
		"open_shrine":
			_player.modal_locked = true
			_shrine.open()


func _sync_world_gates() -> void:
	var bridge_gate: WorldInteractable = _world_refs.get("bridge_gate", null)
	if bridge_gate:
		bridge_gate.visible = not GameManager.zone2_unlocked
		bridge_gate.interact_enabled = not GameManager.zone2_unlocked
		bridge_gate.set_solid_enabled(not GameManager.zone2_unlocked)

	var orchard_gate: WorldInteractable = _world_refs.get("orchard_gate", null)
	if orchard_gate:
		orchard_gate.visible = not GameManager.zone3_unlocked
		orchard_gate.interact_enabled = not GameManager.zone3_unlocked
		orchard_gate.set_solid_enabled(not GameManager.zone3_unlocked)

	var windmill_trig: WorldInteractable = _world_refs.get("windmill_trig", null)
	if windmill_trig:
		if GameManager.windmill_repaired:
			windmill_trig.prompt_text = "Craft Artisan Goods (Windmill)"
			windmill_trig.set_badge("Riverbend Windmill")
		else:
			windmill_trig.prompt_text = "Repair Windmill (100g or 400 Prosperity)"
			windmill_trig.set_badge("Broken Windmill")


func _perform_sleep_advance_day() -> void:
	if _sleeping:
		return
	_sleeping = true
	_player.modal_locked = true
	AudioManager.play_sfx("ui_open")
	var tw := create_tween()
	tw.tween_property(_fade_rect, "color:a", 1.0, 0.35)
	tw.tween_callback(func() -> void:
		TimeManager.advance_day()
		SaveManager.save_game(_farm_grid)
		_sync_world_gates()
	)
	tw.tween_interval(0.25)
	tw.tween_property(_fade_rect, "color:a", 0.0, 0.45)
	tw.tween_callback(func() -> void:
		_sleeping = false
		_player.modal_locked = _is_any_modal_open()
	)


func _on_time_updated(_hour: float) -> void:
	var p := TimeManager.get_day_progress()
	# Sun sweeps cleanly from east morning to west evening
	var pitch := lerpf(-28.0, -72.0, sin(p * PI))
	var yaw := lerpf(-55.0, 65.0, p)
	_sun.rotation_degrees = Vector3(pitch, yaw, 0.0)

	var base_color := Color(1.0, 0.97, 0.90)
	var energy := 1.28
	if p < 0.2:
		base_color = Color(1.0, 0.84, 0.70).lerp(Color(1.0, 0.97, 0.90), p / 0.2)
		energy = lerpf(0.95, 1.28, p / 0.2)
	elif p > 0.72:
		var t := (p - 0.72) / 0.28
		base_color = Color(1.0, 0.95, 0.86).lerp(Color(0.68, 0.62, 0.88), t)
		energy = lerpf(1.25, 0.55, t)

	if TimeManager.is_rainy:
		base_color = base_color.lerp(Color(0.72, 0.78, 0.88), 0.45)
		energy *= 0.75

	_sun.light_color = base_color
	_sun.light_energy = energy


func _on_weather_changed(is_rainy: bool) -> void:
	if _rain_particles:
		_rain_particles.emitting = is_rainy
	if _sky_mat:
		_sky_mat.sky_top_color = Color(0.38, 0.46, 0.56) if is_rainy else Color(0.32, 0.62, 0.92)
		_sky_mat.sky_horizon_color = Color(0.58, 0.64, 0.70) if is_rainy else Color(0.80, 0.88, 0.96)
	_on_time_updated(TimeManager.hour)


func _on_victory_achieved() -> void:
	_player.modal_locked = true
	SaveManager.save_game(_farm_grid)
	_victory.open()
