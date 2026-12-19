extends baseLevel
var raceTime := INF #no way to finish race

func _on_race_gates_race_completion(time: float) -> void:
	raceTime = time
	
func _level_complete():
	if raceTime < INF:
		super()
	else:
		get_tree().reload_current_scene.call_deferred()
