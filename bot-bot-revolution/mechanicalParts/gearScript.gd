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
var motorGear : Gear = null #the daddy gear

#stuff for when im the daddy motor
var forcePool := 0.0 #how much torque the chain has to offer
var totalLoad := 0.0 #how much torque is being asked
var lastTotalLoad := 0.0 #last frames load for the iterative calculations
var speedFactor := 1.0 #a "bog down" factor applied to the whole pool/chain of gears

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
signal selected

var dragging = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#this makes gears physics happen first so wheels can always read from gears
	process_physics_priority = -1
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
		if drivenFrame == Engine.get_physics_frames():
			pass #someone else took lead already as defined by drivenFrame
		else:
			#i got first dibs on driving the chain
			updateSpeedFactor()
			lastTotalLoad = totalLoad
			totalLoad = 0.0
			forcePool = 0.0
			driveGear(data.teeth * data.motorSpeed / 60 * speedFactor , null, self)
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
		
		
func updateSpeedFactor():
	var strain = 0.0
	if forcePool > 0:
		strain = totalLoad / forcePool #basically determing if we have enough power to fit the needs
	var targetFactor = clamp(1.0 -strain, -1.0, 1.0)
	speedFactor = lerp(speedFactor, targetFactor, 0.2) #just to prevent jitter from the quick iterative loops always moving the goalposts

func driveGear(rate: float, driver: Gear, lead:Gear):
	var frame = Engine.get_physics_frames()
	if stalledFrame == frame:
		print("no drivin we stall")
	#if someone else is trying to power me but im already powered. Check if we agree
	elif drivenFrame == frame:
		if is_equal_approx(toothRate, rate):
			pass
		else:
			stallGear()
	#if someone else tried to drive the gear this frame and our speed doesnt match
	elif data.isMotorized and !is_equal_approx(data.teeth * data.motorSpeed / 60 * lead.speedFactor, rate):
		stallGear()
	else:
		if data.isMotorized:
			#if we have power, and we are in sync, then add our torque / by our teeth to the pool (more teeth faster but less torque. Real world physics)
			lead.forcePool += data.motorTorque / data.teeth
		toothRate = rate
		drivenFrame = frame
		motorGear = lead
		#pass pwer to neighbors
		for otherGears in meshList:
			if otherGears != driver: #dont pass power tot he guy that passes pwoer to you. Recursion
				otherGears.driveGear(-rate,self,lead)
			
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
		selected.emit()
		dragging = true
	pass # Replace with function body.


func _on_mesh_area_area_entered(area: Area2D) -> void:
	var otherGear = area.get_parent()
	if otherGear is Gear and otherGear != self and !meshList.has(otherGear):
		meshList.append(otherGear)


func _on_mesh_area_area_exited(area: Area2D) -> void:
	var otherGear = area.get_parent()
	meshList.erase(otherGear)
