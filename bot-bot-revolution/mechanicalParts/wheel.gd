extends RigidBody2D

class_name Wheel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var axlePosition  = global_position
	top_level = true
	global_position = axlePosition	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
