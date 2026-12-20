extends Node2D
class_name Piston
var pistonHead: RigidBody2D
var dragging := false
@export var springStiffness := 2000.0



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pistonHead = $GrooveJoint2D/PistonHeadRigid2D
	applyCrank()
	var bodyArea = $Gear/bodyArea
	bodyArea.input_event.disconnect($Gear._on_gear_area_input_event)
	bodyArea.input_event.connect(onPistonClicked)
	
func applyCrank():
	var crank = $Gear.data.crankDistance
	var groove = $GrooveJoint2D
	var spring = $DampedSpringJoint2D
	spring.stiffness = springStiffness
	# all geometry from crank distance
	groove.length = crank * 2
	groove.position.y = crank * 1.5 + 100
	groove.initial_offset = crank # head rests mid slot
	spring.length = groove.position.y + crank # gear center to head
	spring.rest_length = spring.length
	if pistonHead.freeze:
		pistonHead.position = Vector2(0, crank) # blueprint body stays put so joints build in the right spot
func onPistonClicked(viewport, event, shapeIdx) -> void:
	if get_parent().get_meta("delete_mode", false):
		pass
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true
		$Gear.selected.emit() # editor opens gear controls for my gear
func _input(event: InputEvent) -> void:
	if dragging and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
		dragging = false
func _draw() -> void:
	draw_line(to_local($GrooveJoint2D/PistonHeadRigid2D.global_position), to_local($Gear/crankArt.global_position), Color.WHITE, 10, true)

func _physics_process(delta: float) -> void:
	queue_redraw()
	if dragging:
		var targetSpot = get_global_mouse_position().snapped(Settings.SNAP_SIZE)
		if $Gear.spotIsFree(targetSpot):
			global_position = targetSpot
	
	var crankY = $Gear/crankArt.position.rotated($Gear.rotation).y # crank height relative to gear
	$DampedSpringJoint2D.rest_length = $GrooveJoint2D.position.y + $GrooveJoint2D.length / 2 + crankY
	if pistonHead.freeze:
		$GrooveJoint2D/PistonHeadRigid2D/Sprite2D.position.y = crankY # editor preview moves art only
	else:
		$GrooveJoint2D/PistonHeadRigid2D/Sprite2D.position.y = 0.0
		keepHeadSquare()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func keepHeadSquare() -> void:
	# twist head to match groove angle and push the opposite twist into the chassis
	var groove = $GrooveJoint2D
	var mount = groove.get_node_or_null(groove.node_a)
	var headState = PhysicsServer2D.body_get_direct_state(pistonHead.get_rid())
	var headInertia = 0.0
	if headState.inverse_inertia > 0.0:
		headInertia = 1.0 / headState.inverse_inertia
	var angleError = wrapf(groove.global_rotation - pistonHead.global_rotation, -PI, PI)
	var spinError = -pistonHead.angular_velocity
	if mount is RigidBody2D:
		spinError += mount.angular_velocity
	var twist = (angleError * 400.0 + spinError * 40.0) * headInertia
	pistonHead.apply_torque(twist)
	if mount is RigidBody2D:
		mount.apply_torque(-twist)
