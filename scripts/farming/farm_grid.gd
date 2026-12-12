class_name FarmGrid
extends Node3D
## Spawns and manages all SoilPlot tiles across Homestead (Zone 1) and Orchard (Zone 3).

var _plots: Array[SoilPlot] = []
var _plot_by_id: Dictionary = {}
var _bee_positions: Array[Vector3] = []


func _ready() -> void:
	add_to_group("farm_grid")
	TimeManager.day_advanced.connect(_on_day_advanced)
	TimeManager.weather_changed.connect(_on_weather_changed)


func generate_plots() -> void:
	for p: SoilPlot in _plots:
		p.queue_free()
	_plots.clear()
	_plot_by_id.clear()

	# Zone 1: 24 Sunseed Homestead plots (6 columns x 4 rows)
	_spawn_patch("z1", 1, Vector3(-11.0, 0.0, -3.5), 6, 4, 2.25)

	# Zone 3: 18 Whispering Orchard plots (6 columns x 3 rows)
	_spawn_patch("z3", 3, Vector3(41.5, 0.0, -2.5), 6, 3, 2.25)

	refresh_pollination()


func _spawn_patch(prefix: String, zone_id: int, origin: Vector3, cols: int, rows: int, spacing: float) -> void:
	for r: int in range(rows):
		for c: int in range(cols):
			var plot := SoilPlot.new()
			plot.plot_id = "%s_%d_%d" % [prefix, c, r]
			plot.zone_id = zone_id
			plot.position = origin + Vector3(c * spacing, 0.0, r * spacing)
			add_child(plot)
			_plots.append(plot)
			_plot_by_id[plot.plot_id] = plot


func set_bee_positions(positions: Array[Vector3]) -> void:
	_bee_positions = positions
	refresh_pollination()


func refresh_pollination() -> void:
	for p: SoilPlot in _plots:
		var pol := false
		for bp: Vector3 in _bee_positions:
			if p.global_position.distance_to(bp) <= 10.5:
				pol = true
				break
		p.is_pollinated = pol
		p.refresh_visuals()


func get_plot_near(world_pos: Vector3, max_dist: float = 1.4) -> SoilPlot:
	var best: SoilPlot = null
	var best_d := max_dist
	for p: SoilPlot in _plots:
		var d := Vector2(world_pos.x - p.global_position.x, world_pos.z - p.global_position.z).length()
		if d < best_d:
			best_d = d
			best = p
	return best


func get_all_plots() -> Array[SoilPlot]:
	return _plots


func _on_day_advanced(_new_day: int, is_rainy: bool) -> void:
	for p: SoilPlot in _plots:
		p.advance_day(is_rainy)


func _on_weather_changed(is_rainy: bool) -> void:
	if is_rainy:
		for p: SoilPlot in _plots:
			if p.tilled:
				p.watered = true
				p.refresh_visuals()


func serialize_plots() -> Dictionary:
	var out: Dictionary = {}
	for p: SoilPlot in _plots:
		if p.tilled or p.crop_id != "":
			out[p.plot_id] = p.serialize()
	return out


func deserialize_plots(raw: Dictionary) -> void:
	for p: SoilPlot in _plots:
		if raw.has(p.plot_id) and raw[p.plot_id] is Dictionary:
			p.deserialize(raw[p.plot_id])
		else:
			p.tilled = false
			p.watered = false
			p.fertilized = false
			p.crop_id = ""
			p.growth_days = 0
			p.refresh_visuals()
	refresh_pollination()
