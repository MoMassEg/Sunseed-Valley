extends Node
## Tracks in-game calendar day, time-of-day progression, and dynamic weather.

signal time_updated(hour: float)
signal day_advanced(new_day: int, is_rainy: bool)
signal weather_changed(is_rainy: bool)

const START_HOUR: float = 6.0
const END_HOUR: float = 22.0
const HOURS_PER_SECOND: float = 0.10 # ~2.6 real minutes per full day

var day: int = 1
var hour: float = START_HOUR
var is_rainy: bool = false
var paused: bool = false


func _process(delta: float) -> void:
	if paused or get_tree().paused:
		return
	if hour < END_HOUR:
		hour = minf(END_HOUR, hour + delta * HOURS_PER_SECOND)
		time_updated.emit(hour)


func reset_time() -> void:
	day = 1
	hour = START_HOUR
	is_rainy = false
	paused = false
	time_updated.emit(hour)
	weather_changed.emit(is_rainy)


func advance_day() -> void:
	day += 1
	hour = START_HOUR
	# 25% chance of rain on new days (Day 2 always sunny so starter flow feels bright)
	is_rainy = (day >= 3) and (randf() < 0.25)
	weather_changed.emit(is_rainy)
	day_advanced.emit(day, is_rainy)
	time_updated.emit(hour)


func get_formatted_time() -> String:
	var total_minutes := int(round(hour * 60.0))
	var h24: int = (total_minutes / 60) % 24
	var mins: int = total_minutes % 60
	var ampm: String = "AM" if h24 < 12 else "PM"
	var h12: int = h24 % 12
	if h12 == 0:
		h12 = 12
	return "%d:%02d %s" % [h12, mins, ampm]


func get_day_progress() -> float:
	return clampf((hour - START_HOUR) / (END_HOUR - START_HOUR), 0.0, 1.0)
