extends RigidBody2D

class_name Wheel

@export var isLive := false #a bool to test if real world of blueprint mode
var chainRatio := 0.0 #this gets set by the gear
var baseInertia := 0.0 # the wheel's own inertia, before motor rotors are added
var dragging := false
signal selected

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	baseInertia = inertia
	if isLive:
		freeze = false
		var axlePosition  = global_position
		top_level = true
		global_position = axlePosition	
	else:
		freeze = true


func _physics_process(delta: float) -> void:
	if isLive:
		pass
	elif dragging:
		#should PROOOBABLY update the 12,12 to be like a global snap grid size singleton - DONE
		global_position = get_global_mouse_position().snapped(Settings.SNAP_SIZE)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
		
func onWheelClicked(viewport,event,shapeIdx) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		selected.emit()
		dragging = true
	
func _input(event: InputEvent) -> void:
	if dragging:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			dragging = false
			boltToGearUnderMe()
func boltToGearUnderMe():
	var gearFound : Gear = null
	for area in $gearFinder.get_overlapping_areas():
		var areaParent = area.get_parent()
		if areaParent is Gear:
			gearFound = areaParent
	
	if gearFound != null:
		#make me a child of gearfound
		reparent(gearFound)
		position = Vector2.ZERO
		$Audio/AudioStreamPlayer2D.play()
		#if there was no gear found, and if my parent is a gear. We want from i was already parented to a gear, abut now ive just been moved off one, so we should break the parent child relationship
	elif get_parent() is Gear:
		reparent(get_parent().get_parent())
	else:
		pass
func boltAfterSpawn():
	#janky 2 frame wait to fix ordering bug
	await get_tree().physics_frame
	await get_tree().physics_frame
	boltToGearUnderMe()
