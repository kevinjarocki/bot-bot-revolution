extends RigidBody2D
class_name BotBody

signal hp_changed(currentHealth, maxHealth)
signal killed

@export var bot_name: String
#1 is friendly, 2 is enemy
var team: int
@export var maxHealth: int = 10000
var damageMult = 3

var currentHealth: int = 10:
	
	set(value):
		currentHealth = clampi(value, 0, maxHealth)
		label.text = str(currentHealth)
		if currentHealth <= 0:
			_on_death()

var label: Label
var chasisDmgTimer: Timer

#Time when it can take damage from chasis
var chasisDmgTime: float = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	label = Label.new()
	label.position += Vector2(-35, 50)
	label.scale = Vector2(10, 10)
	label.text = str(currentHealth)
	add_child(label)
	
	chasisDmgTimer = Timer.new()
	add_child(chasisDmgTimer)
	chasisDmgTimer.one_shot = true
	
	#For collision monitoring
	contact_monitor = true
	max_contacts_reported = 5
	body_entered.connect(_on_body_entered)
	
	currentHealth = maxHealth
	
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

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
