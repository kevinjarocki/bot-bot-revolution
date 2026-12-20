extends Control

var sound_scene = preload("res://mainMenu/buttonClickAudio.tscn")
var hover_sound = preload("res://audio/sounds/uiHover2.wav")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$InfoPanel.visible = false
	for button in $VBoxContainer.get_children():
		if button is Button:
			button.mouse_entered.connect(_on_ui_button_mouse_entered)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_ui_button_mouse_entered() -> void:
	var sound = AudioStreamPlayer.new()
	sound.stream = hover_sound
	get_tree().root.add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()


func _on_btn_info_pressed() -> void:
	var sound = sound_scene.instantiate()
	get_tree().root.add_child(sound)
	sound.play()
	get_tree().change_scene_to_file("res://Examples/videoExampleScene.tscn")
	pass # Replace with function body.


func _on_btn_play_pressed() -> void:
	var sound = sound_scene.instantiate()
	get_tree().root.add_child(sound)
	sound.play()
	get_tree().change_scene_to_file("res://levelSelect/LevelSelect.tscn")

func _on_btn_quit_pressed() -> void:
	var sound = sound_scene.instantiate()
	get_tree().root.add_child(sound)
	sound.finished.connect(func() -> void:
		get_tree().quit()
	)
	sound.play()

func _on_btnsandbox_pressed() -> void:
	var sound = sound_scene.instantiate()
	get_tree().root.add_child(sound)
	sound.play()
	Game.clear_level()
	get_tree().change_scene_to_file("res://Examples/ExampleScene.tscn")
