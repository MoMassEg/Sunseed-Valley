class_name AnimalCompanion
extends Node3D
## Drives ambient 3D farm animal wandering (Cow, ShibaInu Dog) and orbiting pollinator Bees.

enum Mode {
	WANDER = 0,
	ORBIT_BEE = 1
}

@export var mode: Mode = Mode.WANDER
@export var wander_radius: float = 3.2
@export var move_speed: float = 1.4
@export var orbit_radius: float = 2.4
@export var orbit_speed: float = 1.8
@export var idle_anim: String = "AnimalArmature|Idle"
@export var walk_anim: String = "AnimalArmature|Walk"
@export var alt_anim: String = "AnimalArmature|Eating"

var _home_pos: Vector3
var _target_pos: Vector3
var _wait_timer: float = 1.0
var _angle: float = 0.0
var _anim_player: AnimationPlayer
var _current_anim: String = ""


func _ready() -> void:
	_home_pos = position
	_target_pos = _home_pos
	_angle = randf() * TAU
	_anim_player = _find_anim_player(self)
	if mode == Mode.ORBIT_BEE:
		_play_anim(idle_anim)
	else:
		_pick_next_target()


func _process(delta: float) -> void:
	if get_tree().paused:
		return

	if mode == Mode.ORBIT_BEE:
		_angle += delta * orbit_speed
		var bob := sin(_angle * 2.5) * 0.25
		position = _home_pos + Vector3(cos(_angle) * orbit_radius, 1.35 + bob, sin(_angle) * orbit_radius)
		rotation.y = -_angle
		_play_anim(idle_anim)
		return

	if _wait_timer > 0.0:
		_wait_timer -= delta
		if _wait_timer <= 0.0:
			_pick_next_target()
		return

	var diff := _target_pos - position
	diff.y = 0.0
	if diff.length() < 0.25:
		_wait_timer = randf_range(2.2, 4.5)
		_play_anim(alt_anim if randf() < 0.55 else idle_anim)
		return

	var dir := diff.normalized()
	position += dir * move_speed * delta
	var target_yaw := atan2(dir.x, dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, delta * 6.0)
	_play_anim(walk_anim)


func _pick_next_target() -> void:
	var a := randf() * TAU
	var r := randf_range(0.6, wander_radius)
	_target_pos = _home_pos + Vector3(cos(a) * r, 0.0, sin(a) * r)


func _play_anim(anim_name: String) -> void:
	if _anim_player == null or _current_anim == anim_name:
		return
	if _anim_player.has_animation(anim_name):
		_current_anim = anim_name
		_anim_player.play(anim_name, 0.2)


func _find_anim_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c: Node in root.get_children():
		var found := _find_anim_player(c)
		if found != null:
			return found
	return null
