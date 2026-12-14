@tool
class_name gearData
extends Resource

@export var teeth := 10:
	set(value):
		teeth = value
		emit_changed()

@export_group("Motor")
@export var isMotorized := false
@export var motorPower := 1200000.0 # power is torque X speed
@export_enum("High Torque:20", "Balanced:40", "High Speed:80") var motorRpm: int = 40
@export var motorReversed := false

# not exported: worked out from the three settings above
var motorSpeed: float:
	get:
		if motorReversed:
			return -motorRpm
		else:
			return motorRpm

var motorTorque: float:
	get:
		return motorPower / motorRpm



@export_group("Crank")
@export var hasCrank := false
@export var crankDistance := 50.0
