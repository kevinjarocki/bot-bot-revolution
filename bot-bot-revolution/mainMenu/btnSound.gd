extends Button

var sound_scene = preload("res://mainMenu/buttonClickAudio.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(_on_pressed)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_pressed():
	var sound = sound_scene.instantiate()
	get_tree().current_scene.add_child(sound)
	sound.play()
	
