extends RigidBody2D

@onready var pin1Node: Node = $LeftWheelPin
@onready var pin2Node:  Node = $RightWheelPin
@onready var wheel1Node = $LeftWheel
@onready var wheel2Node = $RightWheel

var wheel1State = 0
var wheel2State = 0
var wheelForce = 10

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#BotHolder.playerBot.queue_free()
	var playerBotInst = BotHolder.playerBot.duplicate()
	add_child(playerBotInst)
	BotHolder.playerBot.position = position
	print(playerBotInst.get_children())
	$CollisionPolygon2D.polygon = $Line2D.points
	
	for x in playerBotInst.get_children():
		print(x)
		if x is PinJoint2D:
			print (x)
			print(x.node_a)
			print(x.node_b)
	pass # Replace with function body.

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_A:
			if wheel1State == 0:
				$LeftWheelPin.motor_enabled = true
				$LeftWheelPin.motor_target_velocity = wheelForce
				$LeftWheel/Arrow.visible = true
				wheel1State += 1
			elif wheel1State == 1:
				$LeftWheelPin.motor_enabled = false
				wheel1State += 1
				$LeftWheel/Arrow.visible = false
			elif wheel1State == 2:
				$LeftWheelPin.motor_enabled = true
				$LeftWheelPin.motor_target_velocity = -wheelForce
				wheel1State += 1
				$LeftWheel/Arrow.visible = true
				$LeftWheel/Arrow.scale.x = $LeftWheel/Arrow.scale.x * -1
			elif wheel1State == 3:
				$LeftWheel/Arrow.scale.x = $LeftWheel/Arrow.scale.x * -1
				$LeftWheelPin.motor_enabled = false
				wheel1State = 0
				$LeftWheel/Arrow.visible = false
		
		if event.keycode == KEY_D:
			if wheel2State == 0:
				pin2Node.motor_enabled = true
				pin2Node.motor_target_velocity = wheelForce
				wheel2State += 1
				$RightWheel/Arrow.visible = true
			elif wheel2State == 1:
				pin2Node.motor_enabled = false
				wheel2State += 1
				$RightWheel/Arrow.visible = false
			elif wheel2State == 2:
				pin2Node.motor_enabled = true
				pin2Node.motor_target_velocity = -wheelForce
				wheel2State += 1
				$RightWheel/Arrow.visible = true
				$RightWheel/Arrow.scale.x = $RightWheel/Arrow.scale.x * -1
			elif wheel2State == 3:
				$RightWheel/Arrow.scale.x = $RightWheel/Arrow.scale.x * -1
				pin2Node.motor_enabled = false
				wheel2State = 0
				$RightWheel/Arrow.visible = false
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
