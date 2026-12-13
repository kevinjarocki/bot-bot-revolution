@tool
extends Node2D
class_name Gear

var meshList: Array[Gear] = []
var toothRate := 0.0:
	set(value):
		toothRate = value

var drivenFrame := -1
#i dont THINK i need this since two guys both stalling the same geasr isnt really a problem its still stalled. but keeping just to avoid weird behavior from 2 commands at the same time
var stalledFrame := -1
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
		var targetSpot = get_global_mouse_position().snapped(Settings.SNAP_SIZE)
		if spotIsFree(targetSpot):
			global_position = targetSpot
		else:
			pass  # blocked, gear stays on its last good dot
	#moving according to toothRate always. toothRate is a resultant. We set toothrate either by motors or by 
	if stalledFrame >= Engine.get_physics_frames() -1:
		print("joseph stalin")
	else:
		rotate(toothRate/data.teeth*TAU*delta)
	#start of the chain, motors drive themselves
	if data.isMotorized:
		driveGear(data.teeth*data.motorSpeed/60, null)
	#if noone pushed me this frame or last frame i do nothing im unpowered
	if drivenFrame < Engine.get_physics_frames() - 1:
		toothRate = 0


				
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if dragging:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			dragging = false
			dropped.emit()
			

func stallGear():
	var frame = Engine.get_physics_frames()
	if stalledFrame == frame:
		#already stalled do nothing
		pass
	else:
		toothRate = 0
		stalledFrame = frame
		for otherGear in meshList:
			otherGear.stallGear()
		
		

func driveGear(rate: float, driver: Gear):
	var frame = Engine.get_physics_frames()
	if stalledFrame == frame:
		print("no drivin we stall")
	#if someone else is trying to power me but im already powered
	elif data.isMotorized and driver != null:
		if is_equal_approx(data.teeth*data.motorSpeed/60, rate):
			print("Add torque")
		else:
			stallGear()
	#if someone else tried to drive the gear this frame
	elif drivenFrame == frame:
		#check if they are syncd
		if is_equal_approx(rate,toothRate):
			print("Add torque")
		else:
			stallGear()
	else:
		toothRate = rate
		drivenFrame = frame
		#once ive recieved power, propopagate it out to everyone im touching (except the guy who gave ME the power)
		for otherGears in meshList:
			if otherGears != driver:
				otherGears.driveGear(-rate,self)
			
func spotIsFree(targetSpot: Vector2) -> bool:
	var spaceState = get_world_2d().direct_space_state

	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = $bodyArea/CollisionShape2D.shape
	query.transform = Transform2D(0, targetSpot)
	query.collision_mask = 2            # layer 2 = gearMesh
	query.collide_with_areas = true     # teeth are Areas, off by default
	query.collide_with_bodies = false   # we only care about teeth
	query.exclude = [$meshArea.get_rid()]  # don't hit my own teeth

	var hits = spaceState.intersect_shape(query)
	if hits.is_empty():
		return true
	else:
		return false

func apply_data():
	if data == null:
		return
	$gearDrawing.teeth = data.teeth
	$bodyArea/CollisionShape2D.shape.radius = $gearDrawing.radius + $gearDrawing.tooth_size.y/meshModifier
	$meshArea/CollisionShape2D.shape.radius = $gearDrawing.radius + $gearDrawing.tooth_size.y*(1.0-1.0/meshModifier)
	$crankArt.visible = data.hasCrank
	$crankArt.position = Vector2(data.crankDistance, 0)

func _on_gear_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if get_parent().get_meta("delete_mode", false):
		return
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
