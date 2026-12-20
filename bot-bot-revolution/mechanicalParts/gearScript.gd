@tool
extends Node2D
class_name Gear

#Revolution Counter stuff
signal revCounter()

var previousRevolution := 0.000
var revolutionCounter := 0.0:
	set(value):
		if value >= 1:
			revCounter.emit()
			revolutionCounter = 0
		else:
			revolutionCounter = value

var meshList: Array[Gear] = []
var toothRate := 0.0:
	set(value):
		toothRate = value

var drivenFrame := -1
#i dont THINK i need this since two guys both stalling the same geasr isnt really a problem its still stalled. but keeping just to avoid weird behavior from 2 commands at the same time
var stalledFrame := -1
var motorGear : Gear = null #the daddy gear

var direction := 1 #compared to my rotation vs lead motor
var chainSpeed := 0.0 #the full chains speed. They all get the same
var chainMomentum := 0.0
var chainInertia := 0.0
var chainPush := 0.0
var chainDrag := 0.0
var chainWheels: Array[Wheel] = []

var motorPitch := 40.0
#stuff to visualize strain
var strain := -2.0
@export var maxShake := 3.0 #units in pixels of shaking
@export var strainCurve := 3.0 # higher only shows near stall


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
	apply_data()

#PHYSICS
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
		#print("joseph stalin")
		pass
	else:
		rotate(toothRate/data.teeth*TAU*delta)
	#start of the chain, motors drive themselves
	if data.isMotorized:
		if drivenFrame == Engine.get_physics_frames():
			pass #someone else took lead already as defined by drivenFrame
		else:
			#i got first dibs on driving the chain
			chainPush = 0.0
			chainDrag = 0.0
			chainWheels.clear()
			driveGear(1, null, self)
			if stalledFrame == Engine.get_physics_frames():
				chainSpeed = 0.0  # jammed
			else:
				updateChain()
	#if noone pushed me this frame or last frame i do nothing im unpowered
	if drivenFrame < Engine.get_physics_frames() - 1:
		toothRate = 0
	if data.isMotorized:
		updateStrain()
	if abs(toothRate) > 0 and data.isMotorized:
		if $AudioStreamPlayer.playing:
			pass
		else:
			$AudioStreamPlayer.play()
		motorPitch = (1.6)/80 * abs(toothRate) + 0.20
		$AudioStreamPlayer.pitch_scale = motorPitch
	else:
		$AudioStreamPlayer.playing = false
	
	revolutionCounter += absf(rotation/TAU - previousRevolution)
	previousRevolution = rotation/TAU

				
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if dragging:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			dragging = false
			dropped.emit()
			
func updateStrain():
	var freeSpeed = data.teeth * data.motorSpeed / 60.0 # teeth per sec no load
	var speedFraction = toothRate / freeSpeed # neg means backdriven
	var targetStrain = clampf(1.0 - speedFraction, 0.0, 1.0)
	strain = lerpf(strain, targetStrain, 0.1) # smooth no flicker
	var visualStrain = pow(strain, strainCurve)
	$gearDrawing.modulate = Color.WHITE.lerp(Color.RED, visualStrain)
	$gearDrawing.position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * maxShake * visualStrain

func setMotorized(on: bool) -> void:
	data.isMotorized = on
	if not on:
		# strain only updates while motorized, so clear the leftover red/shake
		strain = -2.0
		$gearDrawing.modulate = Color.WHITE
		$gearDrawing.position = Vector2.ZERO
	
	
#gears ride on the chassis, so wheel spin counts relative to it
func chassisSpin() -> float:
	if get_parent() is RigidBody2D:
		return get_parent().angular_velocity
	else:
		return 0.0  # blueprint no chassis body
		

func updateChain():
	var spin = chassisSpin()
	# the motors' spinning rotors: 0.05 = seconds a motor takes to spin up
	var rotorInertia = chainDrag * 0.05
	var baseTotal = 0.0
	for wheel in chainWheels:
		baseTotal += wheel.baseInertia * wheel.chainRatio * wheel.chainRatio
	if baseTotal > 0:
		# rotors are geared to the wheels, so each wheel carries a share of them
		chainMomentum = 0.0
		chainInertia = 0.0
		for wheel in chainWheels:
			var ratioSquared = wheel.chainRatio * wheel.chainRatio
			var share = wheel.baseInertia * ratioSquared / baseTotal
			wheel.inertia = wheel.baseInertia + rotorInertia * share / ratioSquared
			chainMomentum += wheel.inertia * wheel.chainRatio * (wheel.angular_velocity - spin)
			chainInertia += wheel.inertia * ratioSquared
		# rigid mesh: everything shares one speed
		chainSpeed = chainMomentum / chainInertia
		# DC motor curve at the REAL speed: full torque when stalled
		var chainForce = chainPush - chainDrag * chainSpeed
		for wheel in chainWheels:
			wheel.angular_velocity = spin + wheel.chainRatio * chainSpeed
			wheel.apply_torque(chainForce * wheel.chainRatio * wheel.inertia / chainInertia)
	else:
		chainSpeed = chainPush / chainDrag  # no wheels: free speed

func stallGear():
	var frame = Engine.get_physics_frames()
	if stalledFrame == frame:
		#already stalled do nothing
		pass
	else:
		toothRate = 0
		stalledFrame = frame
		for child in get_children():
			if child is Wheel and child.isLive:
				child.angular_velocity = chassisSpin() 
		for otherGear in meshList:
			otherGear.stallGear()
	

func driveGear(dir: int, driver: Gear, lead: Gear):
	var frame = Engine.get_physics_frames()
	if stalledFrame == frame:
		#print("no drivin we stall")
		pass
	#already reached this frame: a loop of gears must agree on direction or it jams
	elif drivenFrame == frame:
		if direction == dir:
			pass
		else:
			stallGear()
	else:
		direction = dir
		drivenFrame = frame
		motorGear = lead
		toothRate = dir * lead.chainSpeed  # what you see
		if data.isMotorized:
			var strength = data.motorTorque * TAU / data.teeth  # force at the teeth
			var freeSpeed = data.teeth * data.motorSpeed / 60
			lead.chainPush += strength * dir * sign(freeSpeed)
			lead.chainDrag += strength / abs(freeSpeed)
		for child in get_children():
			if child is Wheel and child.isLive:
				child.chainRatio = dir * TAU / data.teeth  # radians per tooth: bigger gear = slower, stronger
				lead.chainWheels.append(child)
		#pass power to neighbours, flipping direction each mesh
		for otherGears in meshList:
			if otherGears != driver:
				otherGears.driveGear(-dir, self, lead)
			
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
	var blueprint = getBlueprint()
	if blueprint == null or blueprint.get_meta("delete_mode", false):
		return #if there is no blueprint in means youre in a level already so dont let you drag and just return out of the function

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


func _on_dropped() -> void:
	var pin = findPinUnderMe()
	if pin != null:
		snapToPin(pin)
	elif get_parent() != getBlueprint(): #check that it isnt already sitting on the blueprint
		unSnap() #reparent it to the blueprint
		
func findPinUnderMe():
	for area in $pinFinder.get_overlapping_areas():
		if area.get_parent() is AxlePin:
			return area.get_parent()
	return null
func snapAfterSpawn():
	await get_tree().physics_frame
	await get_tree().physics_frame
	_on_dropped()

func snapToPin(pin):
	if spotIsFree(pin.global_position):
		reparent(pin.get_parent()) #need parent to find the cloests rigid body up the chain to transfer force into. the pin itself is just a node 2D so attach to the pitons head rigidbody
		global_position = pin.global_position #just moving the gear to the snap point. but its still a child of the head so itll still follow it
		
func getBlueprint() -> Node:
	return get_tree().get_first_node_in_group("blueprint")
func unSnap():
	reparent(getBlueprint())
