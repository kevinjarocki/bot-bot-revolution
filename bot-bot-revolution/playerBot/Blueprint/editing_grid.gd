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
@export var gearSearchSteps := 12 # how many grid dots out to look for a free spot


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
			var freeSpot = findFreeSpot(part, part.global_position)
			if freeSpot == null: # nothing free nearby
				$AudioStreamPlayer2D.play()
				part.queue_free()
			else:
				part.global_position = freeSpot
				placement_sound.play()
				part.snapAfterSpawn()
				placement_sound.stream = PLACEMENT_SOUNDS.pick_random()
		elif part is Piston or part is QuickReturn:
			var freeSpot = findFreeSpot(part.get_node("Gear"),part.global_position)
			if freeSpot == null:
				$AudioStreamPlayer2D.play()
				part.queue_free()
			else:
				part.global_position = freeSpot
				placement_sound.play()
				placement_sound.stream = PLACEMENT_SOUNDS.pick_random()
		elif part is Wheel:
			part.boltAfterSpawn()
		
func findFreeSpot(gear: Gear, startSpot: Vector2):
	if gear.spotIsFree(startSpot):
		return startSpot
	var blueprintArea := Rect2(Vector2.ZERO, Vector2(viewport.size))
	var bestSpot = null
	var bestDistance := INF
	for x in range(-gearSearchSteps, gearSearchSteps + 1):
		for y in range(-gearSearchSteps, gearSearchSteps + 1):
			var spot := startSpot + Vector2(x, y) * Settings.SNAP_SIZE
			var distance := startSpot.distance_to(spot)
			if distance >= bestDistance: # already have a closer one skip the physics check
				continue
			if not blueprintArea.has_point(spot): # off the blueprint
				continue
			if gear.spotIsFree(spot):
				bestSpot = spot
				bestDistance = distance
	return bestSpot
