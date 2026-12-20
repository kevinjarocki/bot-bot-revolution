extends Control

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
	drop_pos = drop_pos.snapped(Settings.SNAP_SIZE)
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
	elif data.get("texture") is Texture2D:
		part = DraggableSprite.new()
		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		sprite.texture = data["texture"]
		part.add_child(sprite)

	if part:
		part.position = drop_pos
		if data.get("part_name", "") != "":
			part.set_meta(Game.PART_META, data["part_name"])
		blueprint.add_child(part, true)
		if part is Gear:
			if part.spotIsFree(part.global_position):
				placement_sound.play()
				part.snapAfterSpawn()
				placement_sound.stream = PLACEMENT_SOUNDS.pick_random()
			else:
				$AudioStreamPlayer2D.play()
				part.queue_free()
		elif part is Wheel:
			part.boltAfterSpawn()
		
		
