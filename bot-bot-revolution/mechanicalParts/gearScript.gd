@tool
extends Node2D

@export var data: gearData:
	set(value):
		if data and data.changed.is_connected(apply_data):
			data.changed.disconnect(apply_data)
		data = value
		if data:
			data.changed.connect(apply_data)
		if is_node_ready():
			apply_data()

signal dropped


var dragging = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	apply_data()



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if dragging:
		global_position = get_global_mouse_position().snapped(Vector2(50,50))

func _input(event: InputEvent) -> void:
	if dragging:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			dragging = false
			dropped.emit()
			
func apply_data():
	if data == null:
		return
	$gearDrawing.teeth = data.teeth
	$gearArea/CollisionShape2D.shape.radius = $gearDrawing.radius + $gearDrawing.tooth_size.y / 2
	$crankArt.visible = data.hasCrank
	$crankArt.position = Vector2(data.crankDistance, 0)

func _on_gear_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true
	pass # Replace with function body.
