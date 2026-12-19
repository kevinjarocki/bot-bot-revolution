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
		label.text = str(currentHealth)
		currentHealth = clampi(value, 0, maxHealth)
		if currentHealth <= 0:
			_on_death()

var label: Label
var chasisDmgTimer: Timer

#Time when it can take damage from chasis
var chasisDmgTime: float = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	label = Label.new()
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

#Chasis on chasis action
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if chasisDmgTimer.is_stopped():
		for x in state.get_contact_count():
			var collider = state.get_contact_collider_object(x)
			if collider is StaticBody2D:
				continue
			
			var opponentSpeed = state.get_contact_collider_velocity_at_position(x)
			
			print("Team " + str(team))
			print(" And opponents: " + str(opponentSpeed.length()))

			if "damageMult" in collider:
				take_damage(collider.damageMult * opponentSpeed.length() * 0.01)
				#state.get_contact_impulse()

			pass

#currently not much but we can add sound or something to this
func take_damage(dmgTaken):
	chasisDmgTimer.start(chasisDmgTime)
	currentHealth -= dmgTaken
	pass

func _on_body_entered(collidingNode):
	#print("HIT!: " + str(collidingNode))
	#if "team" in collidingNode:
	#	print("Hit parent: " + str(collidingNode.team))
	#elif "team" in collidingNode.get_parent():
	#	print("Hit Child: " + str(collidingNode.get_parent().team))
	#else:
	#	return
		
	pass

func _on_death():
	queue_free()
	killed.emit()
