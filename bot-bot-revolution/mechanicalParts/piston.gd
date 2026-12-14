extends Node2D
var pistonHead: RigidBody2D
var dragging := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pistonHead = $GrooveJoint2D/PistonHeadRigid2D
	var crank = $Gear.data.crankDistance
	var groove = $GrooveJoint2D
	var spring = $DampedSpringJoint2D
	# all geometry from crank distance
	groove.length = crank * 2
	groove.initial_offset = crank # head rests mid slot
	spring.length = groove.position.y + crank # gear center to head
	spring.rest_length = spring.length
	if pistonHead.freeze:
		pistonHead.position = Vector2(0, crank) # blueprint body stays put so joints build in the right spot
	var bodyArea = $Gear/bodyArea
	bodyArea.input_event.disconnect($Gear._on_gear_area_input_event)
	bodyArea.input_event.connect(onPistonClicked)
	
func onPistonClicked(viewport, event, shapeIdx) -> void:
	if get_parent().get_meta("delete_mode", false):
		pass
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true

func _input(event: InputEvent) -> void:
	if dragging and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
		dragging = false

func _physics_process(delta: float) -> void:
	
	if dragging:
		global_position = get_global_mouse_position().snapped(Settings.SNAP_SIZE)
	
	var crankY = $Gear/crankArt.position.rotated($Gear.rotation).y # crank height relative to gear
	$DampedSpringJoint2D.rest_length = $GrooveJoint2D.position.y + $GrooveJoint2D.length / 2 + crankY
	if pistonHead.freeze:
		$GrooveJoint2D/PistonHeadRigid2D/Sprite2D.position.y = crankY # editor preview moves art only
	else:
		$GrooveJoint2D/PistonHeadRigid2D/Sprite2D.position.y = 0.0
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
