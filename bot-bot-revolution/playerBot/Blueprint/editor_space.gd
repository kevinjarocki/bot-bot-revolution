extends Control

var wallToggle = false
var line2Dnode: Line2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	line2Dnode = Line2D.new()
	add_child(line2Dnode)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event):	
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		if $EditingGrid.get_global_rect().has_point(get_local_mouse_position()):
			if wallToggle:
				print(get_local_mouse_position())
				print(get_global_mouse_position().snapped(Vector2(24,24)))
				line2Dnode.add_point(Vector2(get_global_mouse_position().snapped(Vector2(24,24))))
				
			print(line2Dnode.points)
			pass

func _on_wall_button_toggled(toggled_on: bool) -> void:
	wallToggle = toggled_on
	pass # Replace with function body.


func _on_clear_walls_pressed() -> void:
	line2Dnode.clear_points()
	pass # Replace with function body.


func _on_launch_pressed() -> void:
	get_tree().change_scene_to_file("res://levels/sandbox.tscn")
	pass # Replace with function body.
