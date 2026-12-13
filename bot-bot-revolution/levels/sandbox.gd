extends Node2D

var playerBotInst

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	playerBotInst = BotHolder.playerBot.duplicate()
	
	playerBotInst.position = Vector2(300,-50)
	#BotHolder.playerBot.position = position
	add_child(playerBotInst)
	print(playerBotInst.get_children())

	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
