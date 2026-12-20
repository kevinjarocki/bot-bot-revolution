extends Node2D
class_name baseLevel
var playerBotInst

var timer: float = 0.00:
	set(value):
		timer = value
		$CanvasLayer/VBoxContainer/Time.text = ("Time: %.2f" % timer)
		
var revolutionCounter: int = 0
	
var complete = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	playerBotInst = BotHolder.playerBot.duplicate()
	playerBotInst.position = $SpawnPoint.position
	playerBotInst.killed.connect(_on_player_bot_killed)
	
	for x in playerBotInst.get_children():
		if x is Gear:
			x.revCounter.connect(_revIncrease)
	
	for part in playerBotInst.find_children("*", "LivePart", true, false):
		part.isLive = true
	#BotHolder.playerBot.position = position
	add_child(playerBotInst)
	pass # Replace with function body.

func _process(delta):
	if !complete:
		timer += delta

func _revIncrease():
	if !complete:
		revolutionCounter += 1
		$CanvasLayer/VBoxContainer/Revolutions.text = ("Total Revs.: " + str(revolutionCounter))
	pass

func _on_complete_body_entered(body: Node2D) -> void:
	if body is Line2D:
		return
	print(body)
	_level_complete()
	pass # Replace with function body.

func _on_player_bot_killed():
	get_tree().change_scene_to_file.call_deferred("res://playerBot/Blueprint/EditorSpace.tscn")

func _level_complete():
	complete = true
	$CanvasLayer/GameComplete.visible = true
	$CanvasLayer/GameComplete/VBoxContainer/Timer.text = "Time to complete: %.2f" % timer
	$CanvasLayer/GameComplete/VBoxContainer/Revolutions.text = "Completed with a total of " + str(revolutionCounter) + " revolutions"
	$CanvasLayer/GameComplete/VBoxContainer/ExtraInfo.text = "You landed at a distance of %.2f m" % ((playerBotInst.position.x - 11630) / 100)
	$CanvasLayer/GameComplete/VBoxContainer/ExtraInfo2.text = "That's pretty good! Over 10 m is good, over 20 m is great, over 50 m is a perfectly tuned machine"
	if not BotHolder.completedLevels.has(BotHolder.currentLevel):
		BotHolder.completedLevels.append(BotHolder.currentLevel)
	
	BotHolder.playerBot = null
	
	if !$AudioStreamPlayer.playing:
		$AudioStreamPlayer.play()	
	
func _on_audio_stream_player_finished() -> void:
	#get_tree().change_scene_to_file.call_deferred("res://levelSelect/LevelSelect.tscn")
	pass

func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred("res://levelSelect/LevelSelect.tscn")
	pass # Replace with function body.
