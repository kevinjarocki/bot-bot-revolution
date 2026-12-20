extends Wheel
class_name Saw

var timerNode: Timer

func _init() -> void:
	damage = 1

func _ready() -> void:
	super()
	$Sprite2D.texture = load("res://mechanicalParts/saw.png")
	
	timerNode = Timer.new()
	add_child(timerNode)
	timerNode.one_shot = true
	
	contact_monitor = true
	max_contacts_reported = 8
	body_entered.connect(_on_body_entered)

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	
	if timerNode.is_stopped():
		for x in state.get_contact_count():
			var contactNode = state.get_contact_collider_object(x)
			
			#Triggers when saw contacts Chassis
			if ( contactNode is BotBody ) and (!contactNode.is_ancestor_of(self)):
				var rotationSpeed = 0
				if get_parent() is Gear:
					rotationSpeed = get_parent().toothRate
				var translationSpeed = ((contactNode.linear_velocity - linear_velocity).length())
				
				if translationSpeed > 40:
					contactNode.currentHealth -= abs(damage * clampf(rotationSpeed, 1, rotationSpeed) * (translationSpeed*.03) * 0.03)
				else:
					contactNode.currentHealth -= abs(damage * rotationSpeed  * 0.03)
				timerNode.start(0.1)
		
func _on_body_entered(contactNode):
	
	pass
