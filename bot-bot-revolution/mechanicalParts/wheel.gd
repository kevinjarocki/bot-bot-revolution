extends RigidBody2D

class_name Wheel

@export var isLive := false #a bool to test if real world of blueprint mode
@export var torqueGain := 200.0
@export_range(20.0, 150.0, 1.0) var radius := 50.0:
	set(value):
		radius = clampf(value, 20.0, 150.0)
		if is_node_ready():
			apply_radius()
var dragging := false
signal selected

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	apply_radius()
	if isLive:
		freeze = false
		var axlePosition  = global_position
		top_level = true
		global_position = axlePosition	
	else:
		freeze = true

func apply_radius() -> void:
	var collision_shape := $CollisionShape2D.shape as CircleShape2D
	if collision_shape != null:
		collision_shape.radius = radius
	var sprite := $Sprite2D as Sprite2D
	if sprite != null and sprite.texture != null:
		var texture_radius := minf(sprite.texture.get_width(), sprite.texture.get_height()) / 2.0
		if not is_zero_approx(texture_radius):
			sprite.scale = Vector2.ONE * radius / texture_radius


func _physics_process(delta: float) -> void:
	if isLive:
		driveFromGear()
	elif dragging:
		#should PROOOBABLY update the 12,12 to be like a global snap grid size singleton - DONE
		global_position = get_global_mouse_position().snapped(Settings.SNAP_SIZE)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func driveFromGear() -> void:
	var gear = get_parent()
	if gear is Gear and gear.drivenFrame == Engine.get_physics_frames():
		var lead = gear.motorGear
		var targetSpeed = gear.toothRate / gear.data.teeth * TAU
		var speedError = targetSpeed - angular_velocity
		var wantedTorque = speedError * torqueGain #trying to close the gap with the power we have available
		#report the load in the direction im meant to spin
		var forward = sign(gear.toothRate) * sign(lead.speedFactor)
		lead.totalLoad += wantedTorque * forward/ gear.data.teeth
		#if all wheels wanted more than the available torque divide it up
		var share = 1.0
		if lead.lastTotalLoad > lead.forcePool:
			share = lead.forcePool / lead.lastTotalLoad
		var poolMaxTorque = lead.forcePool * gear.data.teeth
		apply_torque(clamp(wantedTorque * share, -poolMaxTorque, poolMaxTorque))
	else:
		pass #just free wheeling
		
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
