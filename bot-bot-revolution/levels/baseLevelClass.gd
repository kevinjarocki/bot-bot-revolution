extends Node2D
class_name baseLevel
var playerBotInst

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	playerBotInst = BotHolder.playerBot.duplicate()
	playerBotInst.position = $SpawnPoint.position
	playerBotInst.killed.connect(_on_player_bot_killed)
	
	for part in playerBotInst.find_children("*", "LivePart", true, false):
		part.isLive = true
	#BotHolder.playerBot.position = position
	add_child(playerBotInst)
	pass # Replace with function body.

func _on_complete_body_entered(body: Node2D) -> void:
	if body is Line2D:
		return
	print(body)
	_level_complete()
	pass # Replace with function body.

func _on_player_bot_killed():
	get_tree().change_scene_to_file.call_deferred("res://playerBot/Blueprint/EditorSpace.tscn")

func _level_complete():
	
	if not BotHolder.completedLevels.has(BotHolder.currentLevel):
		BotHolder.completedLevels.append(BotHolder.currentLevel)
	
	BotHolder.playerBot = null
	
	if !$AudioStreamPlayer.playing:
		$AudioStreamPlayer.play()	
	
func _on_audio_stream_player_finished() -> void:
	get_tree().change_scene_to_file.call_deferred("res://levelSelect/LevelSelect.tscn")
