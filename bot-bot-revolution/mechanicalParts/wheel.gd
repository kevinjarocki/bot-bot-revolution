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
	var pinFound : AxlePin = null
	for area in $gearFinder.get_overlapping_areas():
		var areaParent = area.get_parent()
		if areaParent is Gear:
			gearFound = areaParent
		elif areaParent is AxlePin and not is_ancestor_of(areaParent):
			pinFound = areaParent
	
	if gearFound != null:
		#make me a child of gearfound
		reparent(gearFound)
		position = Vector2.ZERO
		$Audio/AudioStreamPlayer2D.play()
	elif pinFound != null:
		# axle pins (like the piston head) hold me on their body, so the build step pins me to it
		reparent(pinFound.get_parent())
		global_position = pinFound.global_position
		$Audio/AudioStreamPlayer2D.play()
		#if there was nothing found, and I was already bolted onto something, I've just been moved off it so break the parent child relationship
	else:
		var blueprint = get_tree().get_first_node_in_group("blueprint")
		if blueprint != null and get_parent() != blueprint:
			reparent(blueprint)
func boltAfterSpawn():
	#janky 2 frame wait to fix ordering bug
	await get_tree().physics_frame
	await get_tree().physics_frame
	boltToGearUnderMe()
