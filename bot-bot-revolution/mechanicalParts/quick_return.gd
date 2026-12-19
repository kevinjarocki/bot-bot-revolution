extends Node2D
class_name QuickReturn

@onready var tip : RigidBody2D = $ArmTip

@export var pivotRatio := 2.0
@export var armRatio := 3.4

var armLength := 0.0
var dragging = false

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
		global_position = get_global_mouse_position().snapped(Settings.SNAP_SIZE)
		
	var target = tipTarget()
	var armAngle = (target - $ArmPivot.global_position).angle() + PI/2
	if tip.freeze:
		tip.global_position = target
		tip.global_rotation = armAngle
		return
	
func tipTarget() -> Vector2:
	var pivot = $ArmPivot.global_position
	var toCrank = ($Gear/crankArt.global_position - pivot).normalized()
	return pivot + toCrank * armLength
	
func _draw() -> void:
	draw_line($ArmPivot.position, to_local(tip.global_position), Color.WHITE, 10, true)

func applyCrank():
	var crank = $Gear.data.crankDistance
	$ArmPivot.position = Vector2(0,crank*pivotRatio)
	armLength = crank * pivotRatio * armRatio

func onClicked(viewport, event, shapeIdx) -> void:
	if get_parent().get_meta("delete_mode",false):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true
		$Gear.selected.emit()
		
func _input(event: InputEvent) -> void:
	if dragging and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and !event.is_pressed():
		dragging = false
	
