extends baseLevel


func _level_complete():
	if complete == false:
		$CanvasLayer/GameComplete/VBoxContainer/ExtraInfo.text = "You landed at a distance of %.2f m" % ((playerBotInst.position.x - 11630) / 100)
		$CanvasLayer/GameComplete/VBoxContainer/ExtraInfo2.text = "That's pretty good! Over 10 m is good, over 20 m is great, over 50 m is a perfectly tuned machine"
	super()
