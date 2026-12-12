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
	$CollisionPolygon2D.polygon = $Line2D.points
	pass # Replace with function body.

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_A:
			if wheel1State == 0:
				$LeftWheelPin.motor_enabled = true
				$LeftWheelPin.motor_target_velocity = wheelForce
				print ("spinning CW")
				wheel1State += 1
			elif wheel1State == 1:
				$LeftWheelPin.motor_enabled = false
				wheel1State += 1
				print ("off")
			elif wheel1State == 2:
				$LeftWheelPin.motor_enabled = true
				$LeftWheelPin.motor_target_velocity = -wheelForce
				print ("spinning CCW")
				wheel1State += 1
			elif wheel1State == 3:
				$LeftWheelPin.motor_enabled = false
				wheel1State = 0
				print ("off")
		
		if event.keycode == KEY_D:
			if wheel2State == 0:
				pin2Node.motor_enabled = true
				pin2Node.motor_target_velocity = wheelForce
				print ("spinning CW")
				wheel2State += 1
			elif wheel2State == 1:
				pin2Node.motor_enabled = false
				wheel2State += 1
				print ("off")
			elif wheel2State == 2:
				pin2Node.motor_enabled = true
				pin2Node.motor_target_velocity = -wheelForce
				print ("spinning CCW")
				wheel2State += 1
			elif wheel2State == 3:
				pin2Node.motor_enabled = false
				wheel2State = 0
				print ("off")
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
