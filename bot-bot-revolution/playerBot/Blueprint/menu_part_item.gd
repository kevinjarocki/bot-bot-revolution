extends Control

@export var part_scene: PackedScene
@export var part_gear_data: gearData


func _ready() -> void:
	_update_sample_from_gear_data()


func _update_sample_from_gear_data() -> void:
	if part_gear_data == null:
		return
	var sample := get_node_or_null("SubViewport/SampleGear")
	if sample != null:
		sample.teeth = part_gear_data.teeth


func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview_tex := _get_preview_texture()
	if part_scene == null and preview_tex == null:
		return null

	var preview := TextureRect.new()
	preview.texture = preview_tex
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.size = Vector2(96, 96)
	preview.position = -preview.size / 2.0
	preview.modulate = self_modulate * Color(1, 1, 1, 0.75)

	var holder := Control.new()
	holder.add_child(preview)
	set_drag_preview(holder)

	return {
		"scene": part_scene,
		"gear_data": _get_gear_data(),
		"texture": preview_tex,
		"gear_drawing": _get_gear_drawing_data(),
	}


func _get_preview_texture() -> Texture2D:
	if "texture" in self:
		return get("texture") as Texture2D
	var viewport := get_node_or_null("SubViewport") as SubViewport
	if viewport != null:
		return viewport.get_texture()
	return null


func _get_gear_drawing_data() -> Dictionary:
	var sample := get_node_or_null("SubViewport/SampleGear")
	if sample == null:
		return {}
	return {
		"teeth": sample.teeth,
		"radius_per_tooth": sample.radius_per_tooth,
		"tooth_size": sample.tooth_size,
		"tooth_texture": sample.tooth_texture,
	}


func _get_gear_data() -> Variant:
	if part_gear_data == null:
		return null
	return part_gear_data.duplicate()
