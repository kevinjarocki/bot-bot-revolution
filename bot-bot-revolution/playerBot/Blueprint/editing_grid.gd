extends SubViewportContainer

const SNAP_SIZE := Vector2(24, 24)
const DraggableSprite := preload("res://playerBot/Blueprint/draggable_sprite.gd")

@onready var blueprint: Node2D = $SubViewport/Blueprint


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data.get("scene") is PackedScene or data.get("texture") is Texture2D)


func _drop_data(at_position: Vector2, data: Variant) -> void:
	var drop_pos := at_position.snapped(SNAP_SIZE)
	var part: Node2D = null

	if data.get("scene") is PackedScene:
		part = data["scene"].instantiate()
	elif data.get("texture") is Texture2D:
		part = DraggableSprite.new()
		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		sprite.texture = data["texture"]
		part.add_child(sprite)

	if part:
		part.position = drop_pos
		blueprint.add_child(part)
