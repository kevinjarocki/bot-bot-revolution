extends Control

const SNAP_SIZE := Vector2(24, 24)
const DraggableSprite := preload("res://playerBot/Blueprint/draggable_sprite.gd")
const PLACEMENT_SOUNDS := [
	preload("res://audio/sounds/mine1.wav"),
	preload("res://audio/sounds/mine2.wav"),
	#preload("res://audio/sounds/mine3.wav"),
	#preload("res://audio/sounds/mine4.wav"),
	preload("res://audio/sounds/hitMetal1.wav"),
	preload("res://audio/sounds/hitMetal2.wav"),
	preload("res://audio/sounds/hitMetal3.wav"),
]

@onready var viewport: SubViewport = $"../SubViewportContainer/SubViewport"
@onready var blueprint: Node2D = $"../SubViewportContainer/SubViewport/Blueprint"
@onready var placement_sound: AudioStreamPlayer = $PlacementSound


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		mouse_filter = Control.MOUSE_FILTER_PASS
	elif what == NOTIFICATION_DRAG_END:
		mouse_filter = Control.MOUSE_FILTER_IGNORE


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if blueprint.get_meta("delete_mode", false):
		return false
	return data is Dictionary and (
		data.get("scene") is PackedScene
		or data.get("texture") is Texture2D
	)


func _drop_data(at_position: Vector2, data: Variant) -> void:
	if blueprint.get_meta("delete_mode", false):
		return
	var drop_pos := at_position
	drop_pos *= Vector2(viewport.size) / size
	drop_pos = drop_pos.snapped(SNAP_SIZE)
	var part: Node2D = null

	if data.get("scene") is PackedScene:
		var instance: Node = data["scene"].instantiate()
		if not instance is Node2D:
			push_error("A dropped part scene must have a Node2D root.")
			instance.queue_free()
			return
		part = instance
		if data.get("gear_data") is gearData and "data" in part:
			part.data = data["gear_data"].duplicate()
		var gear_drawing := part.get_node_or_null("gearDrawing")
		var drawing_data: Variant = data.get("gear_drawing")
		if gear_drawing != null and drawing_data is Dictionary:
			if drawing_data.get("teeth") != null:
				gear_drawing.teeth = drawing_data["teeth"]
			if drawing_data.get("radius_per_tooth") != null:
				gear_drawing.radius_per_tooth = drawing_data["radius_per_tooth"]
			if drawing_data.get("tooth_size") != null:
				gear_drawing.tooth_size = drawing_data["tooth_size"]
			if drawing_data.get("tooth_texture") is Texture2D:
				gear_drawing.tooth_texture = drawing_data["tooth_texture"]
	elif data.get("texture") is Texture2D:
		part = DraggableSprite.new()
		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		sprite.texture = data["texture"]
		part.add_child(sprite)

	if part:
		part.position = drop_pos
		blueprint.add_child(part)
		placement_sound.stream = PLACEMENT_SOUNDS.pick_random()
		placement_sound.play()
