extends Wheel
class_name Saw

var timerNode: Timer

func _init() -> void:
	damage = 1

func _ready() -> void:
	super()
	
	timerNode = Timer.new()
	add_child(timerNode)
	timerNode.one_shot = true
	
	contact_monitor = true
	max_contacts_reported = 5
	body_entered.connect(_on_body_entered)

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var speed = angular_velocity
	if timerNode.is_stopped():
		for x in state.get_contact_count():
			var contactNode = state.get_contact_collider_object(x)
			
			#Triggers when saw contacts Chassis
			if ( contactNode is BotBody ) and (!contactNode.is_ancestor_of(self)):
				contactNode.currentHealth -= damage * speed * int(radius*0.1)
				print("Angular velocity " + str(state.angular_velocity))
				timerNode.start(0.1)
		
func _on_body_entered(contactNode):
	
	pass
