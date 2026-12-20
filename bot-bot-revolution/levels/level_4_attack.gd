extends baseLevel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	var inst = preload("res://enemyBots/PlowAndShred.tscn")
	inst = inst.instantiate()
	for x in inst.get_children():
		if x is Camera2D:
			x.queue_free()
	add_child(inst)
	inst.global_position = $SpawnPoint2.global_position
	inst.killed.connect(_level_complete)
	
	super()
	pass # Replace with function body.
