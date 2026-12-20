extends Control

# delete mode overlay for blueprint editor - shows red x buttons on parts so you can delete them
const GearDrawing := preload("res://mechanicalParts/gear_drawing.gd")
const MARKER_SIZE := Vector2(28, 28)

var delete_mode := false
# maps each part in blueprint to its marker button
var markers: Dictionary[Node2D, Button] = {}

@onready var container: SubViewportContainer = $"../EditingGrid/SubViewportContainer"
@onready var viewport: SubViewport = $"../EditingGrid/SubViewportContainer/SubViewport"
@onready var blueprint: Node2D = $"../EditingGrid/SubViewportContainer/SubViewport/Blueprint"
@onready var delete_audio_player: AudioStreamPlayer = $"DeleteAudioSound"

# ui sounds for delete mode - random one plays when clicking a marker
var ui_sounds := [
	preload("res://audio/sounds/uiSelect1.wav"),
	preload("res://audio/sounds/uiSelect2.wav"),
	preload("res://audio/sounds/uiSelect3.wav"),
]

# initialize audio player with default sound on first frame
func _ready() -> void:
	if delete_audio_player and ui_sounds.size() > 0:
		delete_audio_player.stream = ui_sounds[0]


# toggle delete mode on/off - shows red x markers when enabled, removes them when disabled
func set_delete_mode(enabled: bool) -> void:
	delete_mode = enabled
	blueprint.set_meta("delete_mode", enabled)
	visible = enabled
	
	if enabled:
		for part in blueprint.get_children():
			if "dragging" in part:
				part.dragging = false
		_update_markers()
	else:
		for marker in markers.values():
			marker.queue_free()
		markers.clear()


# update markers every frame if delete mode is on so they follow moved parts
func _process(_delta: float) -> void:
	if delete_mode:
		_update_markers()


# sync markers with blueprint children - create new ones, remove old ones, position them all
func _update_markers() -> void:
	position = get_parent().get_global_transform().affine_inverse() * container.get_global_rect().position
	size = container.size
	for part in markers.keys():
		if not is_instance_valid(part) or part.get_parent() != blueprint or part.is_queued_for_deletion():
			markers[part].queue_free()
			markers.erase(part)
	for child in blueprint.get_children():
		if not child is Node2D or child is Line2D or child.is_queued_for_deletion():
			continue
		var part: Node2D = child
		if not markers.has(part):
			var marker := Button.new()
			marker.text = "X"
			marker.tooltip_text = "Delete this part"
			marker.add_theme_color_override("font_color", Color.RED)
			marker.add_theme_color_override("font_hover_color", Color.RED)
			marker.add_theme_color_override("font_pressed_color", Color.RED)
			marker.add_theme_font_size_override("font_size", 20)
			marker.custom_minimum_size = MARKER_SIZE
			marker.pressed.connect(_delete_part.bind(part))
			add_child(marker)
			markers[part] = marker
		var bounds := _part_bounds(part, part)
		var center_point := Vector2(bounds.position.x + bounds.size.x / 2, bounds.position.y + bounds.size.y / 2)
		var marker_position := (viewport.canvas_transform * (part.global_transform * center_point)) * size / Vector2(viewport.size)
		markers[part].position = marker_position.clamp(Vector2.ZERO, (size - MARKER_SIZE).max(Vector2.ZERO))


# get bounding rect for a part - handles sprites, collision shapes, and gear drawings
func _part_bounds(node: Node2D, part: Node2D) -> Rect2:
	var bounds := Rect2()
	if node is Sprite2D and node.texture != null and node.is_visible_in_tree():
		bounds = node.get_rect()
	elif node is CollisionShape2D and node.shape != null and not node.disabled:
		bounds = node.shape.get_rect()
	elif node is GearDrawing:
		var radius: float = node.radius + node.tooth_size.length()
		bounds = Rect2(Vector2(-radius, -radius), Vector2.ONE * radius * 2.0)
	var transform_to_part := part.global_transform.affine_inverse() * node.global_transform
	bounds = transform_to_part * bounds
	for child in node.get_children():
		if child is Node2D:
			bounds = bounds.merge(_part_bounds(child, part))
	return bounds


# handle mouse clicks - only works in delete mode with left click
func _gui_input(event: InputEvent) -> void:
	if not delete_mode or not event is InputEventMouseButton:
		return
	#if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
	#	return
	accept_event()
	var viewport_position: Vector2 = event.position * Vector2(viewport.size) / size
	var blueprint_position: Vector2 = viewport.canvas_transform.affine_inverse() * viewport_position
	var parts := blueprint.get_children()
	parts.reverse()
	for part in parts:
		if part is Node2D and not part is Line2D and not part.is_queued_for_deletion():
			if _hit_part(part, blueprint_position):
				_delete_part(part)
				return


# check if a point hits any part - checks sprite rects, collision shapes, and gear drawings
func _hit_part(node: Node2D, point: Vector2) -> bool:
	var local_point := node.to_local(point)
	if node is Sprite2D and node.texture != null and node.is_visible_in_tree():
		if node.get_rect().has_point(local_point):
			return true
	elif node is CollisionShape2D and node.shape != null and not node.disabled:
		if node.shape is CircleShape2D:
			if local_point.length() <= node.shape.radius:
				return true
		elif node.shape.get_rect().has_point(local_point):
			return true
	elif node is GearDrawing:
		if local_point.length() <= node.radius + node.tooth_size.y:
			return true
	for child in node.get_children():
		if child is Node2D and _hit_part(child, point):
			return true
	return false


# delete a part - removes it from blueprint and frees both the part and its marker
func _delete_part(part: Node2D) -> void:
	if not delete_mode or not is_instance_valid(part) or part.get_parent() != blueprint:
		return
	if markers.has(part):
		var marker := markers[part]
		remove_child(marker)
		marker.queue_free()
		markers.erase(part)
	blueprint.remove_child(part)
	part.queue_free()
	
	# play random ui sound from the list
	if delete_audio_player and ui_sounds.size() > 0:
		var random_index := randi() % ui_sounds.size()
		delete_audio_player.stream = ui_sounds[random_index]
		delete_audio_player.play()
