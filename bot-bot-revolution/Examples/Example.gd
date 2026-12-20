extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_btn_back_pressed() -> void:
	get_tree().change_scene_to_file("res://mainMenu/main_menu.tscn")
	pass # Replace with function body.

func _enter_tree() -> void:
	for part in find_children("*","LivePart",true,false):
		part.isLive = true
