@tool
extends Node2D
class_name Gear

var meshList: Array[Gear] = []
var toothRate := 0.0:
	set(value):
		toothRate = value
var previousToothRate := 0.0
@export_range(2.1,10) var meshModifier: int = 4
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


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	if dragging:
		global_position = get_global_mouse_position().snapped(Vector2(12,12))
	#moving according to toothRate always. toothRate is a resultant. We set toothrate either by motors or by 
	rotate(toothRate/data.teeth*TAU*delta)
	
	if data.isMotorized:
		if meshList.size() == 0:
			toothRate = data.teeth*data.motorSpeed/60
		else:
			previousToothRate = -meshList[0].toothRate
			for gearIndex in meshList:
				#are they motorized? Actually i dont care, motorized or not i need to mesh
				if is_equal_approx(toothRate, -gearIndex.toothRate):
					print("Add torque later")
				else:
					print("stall")
					toothRate = 0
	#if im not motorized, check if i can inherit
	else:
		if meshList.size()>0:
			previousToothRate = -meshList[0].toothRate
			for gearIndex in meshList:
				if is_equal_approx(-gearIndex.toothRate,previousToothRate):
					toothRate = previousToothRate
					print("sync'd gears")
				else:
					toothRate = 0
					print("Stalled 2")
				
		else:
			toothRate = 0

				
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if dragging:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			dragging = false
			dropped.emit()
			
func apply_data():
	if data == null:
		return
	$gearDrawing.teeth = data.teeth
	$bodyArea/CollisionShape2D.shape.radius = $gearDrawing.radius + $gearDrawing.tooth_size.y/meshModifier
	$meshArea/CollisionShape2D.shape.radius = $gearDrawing.radius + $gearDrawing.tooth_size.y*(1.0-1.0/meshModifier)
	$crankArt.visible = data.hasCrank
	$crankArt.position = Vector2(data.crankDistance, 0)

func _on_gear_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true
	pass # Replace with function body.


func _on_mesh_area_area_entered(area: Area2D) -> void:
	var otherGear = area.get_parent()
	if otherGear is Gear and otherGear != self and !meshList.has(otherGear):
		meshList.append(otherGear)


func _on_mesh_area_area_exited(area: Area2D) -> void:
	var otherGear = area.get_parent()
	meshList.erase(otherGear)
