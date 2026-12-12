class_name WorldInteractable
extends Node3D
## Reusable 3D station, NPC, lore tablet, or gate trigger that responds to player interaction.

signal triggered(action_id: String, payload: String, actor: Node)

@export var action_id: String = ""
@export var payload: String = ""
@export var prompt_text: String = "Interact"
@export var badge_text: String = ""
@export var solid_radius: float = 0.0

var interact_enabled: bool = true
var _badge_label: Label3D
var _body: StaticBody3D


func _ready() -> void:
	add_to_group("interactable")
	if solid_radius > 0.0:
		_add_solid_collider(solid_radius)
	if badge_text != "":
		_create_badge(badge_text)


func _add_solid_collider(radius: float) -> void:
	_body = StaticBody3D.new()
	_body.collision_layer = 1
	_body.collision_mask = 0
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = 2.4
	col.shape = cyl
	col.position = Vector3(0.0, 1.2, 0.0)
	_body.add_child(col)
	add_child(_body)


func _create_badge(txt: String) -> void:
	_badge_label = Label3D.new()
	_badge_label.text = txt
	_badge_label.position = Vector3(0.0, 2.75, 0.0)
	_badge_label.font_size = 28
	_badge_label.outline_size = 8
	_badge_label.modulate = Color(1.0, 0.96, 0.82)
	_badge_label.outline_modulate = Color(0.1, 0.08, 0.05, 0.92)
	_badge_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_badge_label.pixel_size = 0.011
	add_child(_badge_label)


func set_badge(txt: String) -> void:
	badge_text = txt
	if _badge_label == null and txt != "":
		_create_badge(txt)
	elif _badge_label != null:
		_badge_label.text = txt
		_badge_label.visible = (txt != "")


func set_solid_enabled(active: bool) -> void:
	if _body:
		for c: Node in _body.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = not active


func can_interact() -> bool:
	return interact_enabled and visible


func get_prompt() -> String:
	return prompt_text


func interact(actor: Node) -> void:
	if not can_interact():
		return
	triggered.emit(action_id, payload, actor)
