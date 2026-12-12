extends Node2D

@export var data : gearData

signal dropped


var dragging = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if data.hasCrank:
		$crankArt.visible = true
	else:
		$crankArt.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if dragging:
		global_position = get_global_mouse_position().snapped(Vector2(50,50))

func _input(event: InputEvent) -> void:
	if dragging:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			dragging = false
			dropped.emit()

func _on_gear_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true
	pass # Replace with function body.
