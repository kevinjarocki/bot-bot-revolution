class_name MenuPartItem
extends Control

signal drag_started(part_name: String)
signal drag_ended(part_name: String)

@export var part_scene: PackedScene
@export var part_gear_data: gearData
@export var part_name: String
@export var name_label: Label

# -1 means unlimited
var remaining := -1
var drag_in_progress := false

func _ready() -> void:
	_update_sample_from_gear_data()
	update_availability(0)

# placed = how many of this part are already in the blueprint
func update_availability(placed: int) -> void:
	var limit := Game.get_part_limit(part_name)
	var over_limit := limit >= 0 and placed > limit
	remaining = -1 if limit < 0 else maxi(limit - placed, 0)
	modulate = Color(1, 1, 1, 0.35) if remaining == 0 else Color.WHITE
	tooltip_text = "No %s left for this level" % part_name if remaining == 0 else ""

	var entry := get_parent() as Control if name_label != null else self
	entry.visible = not (limit == 0 and Game.HIDDEN_WHEN_UNAVAILABLE.has(part_name))

	if name_label == null:
		return
	if limit < 0:
		name_label.text = part_name
	elif over_limit:
		name_label.text = "%s  -%d" % [part_name, placed - limit]
	else:
		name_label.text = "%s  x%d" % [part_name, remaining]
	name_label.modulate = Color(1, 0.4, 0.4) if over_limit else Color.WHITE


func _update_sample_from_gear_data() -> void:
	if part_gear_data == null:
		return
	var sample := get_node_or_null("SubViewport/SampleGear")
	if sample != null:
		sample.teeth = part_gear_data.teeth


func _get_drag_data(_at_position: Vector2) -> Variant:
	if remaining == 0:
		return null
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
	drag_in_progress = true
	drag_started.emit(part_name)

	return {
		"scene": part_scene,
		"gear_data": _get_gear_data(),
		"texture": preview_tex,
		"gear_drawing": _get_gear_drawing_data(),
		"part_name": part_name,
	}


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and drag_in_progress:
		drag_in_progress = false
		drag_ended.emit(part_name)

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
