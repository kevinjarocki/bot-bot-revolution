extends Control

@onready var level_buttons: GridContainer = $VBoxContainer/LevelButtons


func _ready() -> void:
	Game.clear_level()
	for level in Game.LEVELS:
		var button := Button.new()
		button.text = Game.LEVELS[level]["name"]
		button.custom_minimum_size = Vector2(140, 60)
		if BotHolder.completedLevels.has(level):
			button.modulate = Color.PALE_GREEN
		button.pressed.connect(_on_level_pressed.bind(level))
		level_buttons.add_child(button)


func _on_level_pressed(level: int) -> void:
	Game.select_level(level)
	get_tree().change_scene_to_file("res://playerBot/Blueprint/EditorSpace.tscn")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://mainMenu/main_menu.tscn")
