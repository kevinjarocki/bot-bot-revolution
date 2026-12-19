extends Node2D
class_name AxlePin
@export var axleRadius = 5.0
@export var axleColour = Color.WHITE


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _draw():
	draw_arc(Vector2.ZERO, axleRadius, 0, TAU, 64, axleColour, 2.0, true)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
