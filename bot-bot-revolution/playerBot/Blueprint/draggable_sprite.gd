extends Node2D

var dragging := false


func _process(_delta: float) -> void:
	if dragging:
		global_position = get_global_mouse_position().snapped(Settings.SNAP_SIZE)


func _input(event: InputEvent) -> void:
	if get_parent().get_meta("delete_mode", false):
		dragging = false
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _is_mouse_over():
			dragging = true
			get_viewport().set_input_as_handled()
		elif not event.pressed and dragging:
			dragging = false


func _is_mouse_over() -> bool:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null or sprite.texture == null:
		return false
	var half := sprite.texture.get_size() * sprite.scale * 0.5
	return Rect2(-half, half * 2.0).has_point(to_local(get_global_mouse_position()))
