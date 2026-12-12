extends TextureRect

@export var part_scene: PackedScene


func _get_drag_data(_at_position: Vector2) -> Variant:
	if part_scene == null and texture == null:
		return null

	var preview := TextureRect.new()
	preview.texture = texture
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.size = Vector2(64, 64)
	preview.position = -preview.size / 2.0
	preview.modulate = Color(1, 1, 1, 0.75)

	var holder := Control.new()
	holder.add_child(preview)
	set_drag_preview(holder)

	return {
		"scene": part_scene,
		"texture": texture,
	}
