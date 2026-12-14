extends LivePart
class_name Wheel


var chainRatio := 0.0 #this gets set by the gear
var baseInertia := 0.0 # the wheel's own inertia, before motor rotors are added


@export_range(20.0, 150.0, 1.0) var radius := 50.0:
	set(value):
		radius = clampf(value, 20.0, 150.0)
		if is_node_ready():
			apply_radius()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	baseInertia = inertia
	apply_radius()
	super() # LivePart freeze or go live

func apply_radius() -> void:
	var collision_shape := $CollisionShape2D.shape as CircleShape2D
	if collision_shape != null:
		collision_shape.radius = radius
	var sprite := $Sprite2D as Sprite2D
	if sprite != null and sprite.texture != null:
		var texture_radius := minf(sprite.texture.get_width(), sprite.texture.get_height()) / 2.0
		if not is_zero_approx(texture_radius):
			sprite.scale = Vector2.ONE * radius / texture_radius

func onDropped() -> void:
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
