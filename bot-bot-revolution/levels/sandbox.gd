extends Node2D

var playerBotInst

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	playerBotInst = BotHolder.playerBot.duplicate()
	playerBotInst.position = $SpawnPoint.position
	
	for part in playerBotInst.get_children():
		if part is Gear:
			for child in part.get_children():
				if child is Wheel:
					child.isLive = true
	#BotHolder.playerBot.position = position
	add_child(playerBotInst)
	$Editor.scale = $Editor.scale*3
	$Editor.reparent(playerBotInst)

	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
