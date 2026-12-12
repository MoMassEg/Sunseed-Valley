class_name FloatingPopup
extends Label3D
## Short-lived 3D floating text popup for harvest yields, gold earned, and tool feedback.


static func spawn(parent: Node, world_pos: Vector3, message: String, color: Color = Color.WHITE) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var lbl := FloatingPopup.new()
	lbl.text = message
	lbl.modulate = color
	lbl.font_size = 34
	lbl.outline_size = 10
	lbl.outline_modulate = Color(0.08, 0.06, 0.04, 0.9)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.pixel_size = 0.012
	parent.add_child(lbl)
	lbl.global_position = world_pos + Vector3(0.0, 1.5, 0.0)

	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y + 1.4, 1.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 1.0).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)
