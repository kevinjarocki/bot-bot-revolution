extends Node2D
class_name QuickReturn

@onready var arm : RigidBody2D = $Arm

@export var pivotDistance := 60.0 # gear center to arm pivot
@export var armRatio := 3.4
@export var armSnap := 100.0 # do NOT exceed 150, can explode

var armLength := 0.0
var dragging = false

var lastTarget := 0.0
var hasLast := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	applyCrank()
	var bodyArea = $Gear/bodyArea
	bodyArea.input_event.disconnect($Gear._on_gear_area_input_event)
	bodyArea.input_event.connect(onClicked)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _physics_process(delta: float) -> void:
	queue_redraw()
	if dragging:
		var targetSpot = get_global_mouse_position().snapped(Settings.SNAP_SIZE)
		if $Gear.spotIsFree(targetSpot):
			global_position = targetSpot
		
	var target = armAngleFor($Gear.rotation)
	if arm.freeze:
		arm.rotation = target # blueprint preview
		return
	var targetSpin = 0.0
	if hasLast:
		targetSpin = wrapf(target - lastTarget, -PI, PI) / delta
	lastTarget = target
	hasLast = true
	twistArm(target + global_rotation, targetSpin)
	
func armAngleFor(gearAngle: float) -> float:
	var pin = $Gear.position + $Gear/crankArt.position.rotated(gearAngle)
	return (pin - $ArmPin.position).angle() + PI / 2 # arm points up so add 90

func twistArm(target: float, targetSpin: float) -> void:
	# torsion spring at the pivot. push the arm and push the chassis back
	var chassis = $ArmPin.get_node_or_null($ArmPin.node_a)
	var spinError = targetSpin - arm.angular_velocity
	if chassis is RigidBody2D:
		spinError += chassis.angular_velocity
	# arm and chassis twist against each other so use their shared inertia
	var invSum = PhysicsServer2D.body_get_direct_state(arm.get_rid()).inverse_inertia
	if chassis is RigidBody2D:
		invSum += PhysicsServer2D.body_get_direct_state(chassis.get_rid()).inverse_inertia
	var armInertia = 0.0
	if invSum > 0.0:
		armInertia = 1.0 / invSum
	var angleError = wrapf(target - arm.global_rotation, -PI, PI)
	# spring and damper scaled by inertia so arm mass and length cant make it explode
	var twist = (angleError * armSnap * armSnap + spinError * 2.0 * armSnap) * armInertia
	arm.apply_torque(twist)
	if chassis is RigidBody2D:
		chassis.apply_torque(-twist)
	
func _draw() -> void:
	draw_line($ArmPin.position, to_local($Arm/AxlePin.global_position), Color.WHITE, 10, true)

func applyCrank():
	var crank = $Gear.data.crankDistance
	pivotDistance = maxf(pivotDistance, crank + 10.0) # pivot stays outside the crank circle
	armLength = pivotDistance * armRatio
	
	if arm.freeze:
		$ArmPin.position = Vector2(0, pivotDistance)
		arm.position = $ArmPin.position # makes blueprint body stay still so joints build in the right spot
		$Arm/CollisionShape2D.shape.size = Vector2(12, armLength)
		$Arm/CollisionShape2D.position = Vector2(0, -armLength / 2)
		$Arm/AxlePin.position = Vector2(0, -armLength)

func onClicked(viewport, event, shapeIdx) -> void:
	if get_parent().get_meta("delete_mode",false):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true
		$Gear.selected.emit()
		
func _input(event: InputEvent) -> void:
	if dragging and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and !event.is_pressed():
		dragging = false
	
