extends baseLevel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	var inst = preload("res://enemyBots/enemy1.tscn")
	inst = inst.instantiate()
	
	var inst1 = preload("res://enemyBots/enemy1.tscn")
	inst1 = inst1.instantiate()
	
	var inst2 = preload("res://enemyBots/enemy1.tscn")
	inst2 = inst2.instantiate()
	
	var inst3 = preload("res://enemyBots/enemy1.tscn")
	inst3 = inst3.instantiate()
	
	var inst4 = preload("res://enemyBots/enemy1.tscn")
	inst4 = inst4.instantiate()
	
	
	for x in inst.get_children():
		if x is Camera2D:
			x.queue_free()
	add_child(inst)
	add_child(inst1)
	add_child(inst2)
	add_child(inst3)
	add_child(inst4)
	
	inst.global_position = $SpawnPoint2.global_position
	inst1.global_position = $SpawnPoint3.global_position
	inst2.global_position = $SpawnPoint4.global_position
	inst3.global_position = $SpawnPoint5.global_position
	inst4.global_position = $SpawnPoint6.global_position
	inst.killed.connect(_level_complete)
	
	super()
	pass # Replace with function body.
