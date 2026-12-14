extends Node2D
var playerBotInst

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var inst = preload("res://enemyBots/enemy1.tscn")
	inst = inst.instantiate()
	for x in inst.get_children():
		if x is Camera2D:
			x.queue_free()
	add_child(inst)
	inst.position = $SpawnPoint2.position
	
	playerBotInst = BotHolder.playerBot.duplicate()
	playerBotInst.position = $SpawnPoint.position
	
	
	for part in playerBotInst.get_children():
		if part is Gear:
			for child in part.get_children():
				if child is Wheel:
					child.isLive = true
	#BotHolder.playerBot.position = position
	add_child(playerBotInst)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_complete_body_entered(body: Node2D) -> void:
	print(body)
	if not BotHolder.completedLevels.has(BotHolder.currentLevel):
		BotHolder.completedLevels.append(BotHolder.currentLevel)
		
	get_tree().change_scene_to_file("res://playerBot/Blueprint/EditorSpace.tscn")
	pass # Replace with function body.
