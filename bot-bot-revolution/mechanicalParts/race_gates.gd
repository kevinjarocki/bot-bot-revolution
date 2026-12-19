extends Node2D

@export var time := 100.0
@export var timeLimit := 100.0
signal raceCompletion(time : float)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.wait_time = timeLimit
	var levelScene = get_parent()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !$Timer.is_stopped():
		time = timeLimit - $Timer.time_left
		$Gate2/Label.text = str(round($Timer.time_left))


func _on_area_2d_body_enteredSTART(body: Node2D) -> void:
	if body is BotBody and body.team == 1 and $Timer.is_stopped():
		$Timer.start()
		$Gate1/Label.visible = true
		$Gate1/Timer.start()
func _on_area_2d_bodyFINISH(body: Node2D) -> void:
	if !$Timer.is_stopped():
		time = timeLimit - $Timer.time_left
		$Timer.stop()
		raceCompletion.emit(time)


func _on_timer_timeout() -> void:
	$Gate1/Label.visible = false
