extends RigidBody2D
class_name BotBody

signal hp_changed(currentHealth, maxHealth)
signal killed

@export var bot_name: String
#1 is friendly, 2 is enemy
var team: int

@export var maxHealth: int = 10000:
	set (value):
		maxHealth = clampi(value, 1, value)
		if healthBar != null:
			healthBar.max_value = maxHealth
		
var currentHealth: int = 10:
	set(value):
		currentHealth = clampi(value, 0, maxHealth)
		if healthBar != null:
			healthBar.value = currentHealth
		if currentHealth <= 0:
			_on_death()

var healthBar: ProgressBar

var chasisDmgTimer: Timer

#Time when it can take damage from chasis
var chasisDmgTime: float = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#allow pass through of your own parts. Remove this here if we dont like it
	ignoreOwnParts()
	
	healthBar = ProgressBar.new()
	healthBar.size = Vector2(_get_chassis_width(), 30)
	healthBar.max_value = maxHealth
	healthBar.theme = load("res://main_theme.tres") as Theme

	if team==1:
		healthBar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		healthBar.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_get_Canvas().add_child(healthBar)
		
	else:
		add_child(healthBar)
		
	healthBar.position = Vector2(-healthBar.size.x * 0.5, _get_lowest_point().y + 20)
	
	chasisDmgTimer = Timer.new()
	add_child(chasisDmgTimer)
	chasisDmgTimer.one_shot = true
	
	#For collision monitoring
	contact_monitor = true
	max_contacts_reported = 5
	body_entered.connect(_on_body_entered)
	
	currentHealth = maxHealth
	
	pass # Replace with function body.

#gets the lowest point on the Line2D (of the Chassis)
func _get_lowest_point():
	var lowestPoint: Vector2

	for x in get_children():
		if x is Line2D:
			for i in x.get_point_count():
				if i == 0:
					lowestPoint = x.points[i]
				else:
					if lowestPoint.y < x.points[i].y:
						lowestPoint = x.points[i]
			return lowestPoint
			
	return false
	
func _get_chassis_width() -> int:
	var leftPoint: Vector2
	var rightPoint: Vector2
	
	for x in get_children():
		if x is Line2D:
			for i in x.get_point_count():
				if i == 0:
					leftPoint = x.points[i]
					rightPoint = x.points[i]
				else:
					if leftPoint.x > x.points[i].x:
						leftPoint = x.points[i]
					if rightPoint.x < x.points[i].x:
						rightPoint = x.points[i]
						
			return rightPoint.x - leftPoint.x
			
	return false

#If you press "up", you will get data for the cars
func _input(event: InputEvent) -> void:
	if Input.is_action_pressed("ui_up"):
		print("Team: " + str(team))
		print(linear_velocity.length())
		print(angular_velocity)

#currently not much but we can add sound or something to this
func take_damage(dmgTaken):
	chasisDmgTimer.start(chasisDmgTime)
	currentHealth -= dmgTaken
	pass

#If you have some sort of speed, you exert damage on other element
func _on_body_entered(collidingNode):
	if chasisDmgTimer.is_stopped():
		if "currentHealth" in collidingNode:
			if linear_velocity.length() >= 50 or angular_velocity >= 0.2:
				var rel_linear_speed = (collidingNode.linear_velocity - linear_velocity).length()
				var rel_angular_speed = absf(collidingNode.angular_velocity - angular_velocity)

				var effective_speed = rel_linear_speed + rel_angular_speed * .1
				
				collidingNode.take_damage(effective_speed)
			
	#elif "team" in collidingNode.get_parent():
	#	print("Hit Child: " + str(collidingNode.get_parent().team))
	#else:
	#	return
		
	pass

func _on_death():
	killed.emit()
	queue_free()

func _get_Canvas() -> Node:
	
	for x in get_parent().get_children():
		if x is CanvasLayer:
			for i in x.get_children():
				if i is PanelContainer:
					return i
	
	return null
# my own parts pass through each other like they sit on different layers
func ignoreOwnParts() -> void:
	var myBodies = find_children("*", "PhysicsBody2D", true, false)
	myBodies.append(self)
	for body in myBodies:
		for other in myBodies:
			if body != other:
				body.add_collision_exception_with(other)
