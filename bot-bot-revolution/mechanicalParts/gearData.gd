@tool
class_name gearData
extends Resource

@export var teeth := 10:
	set(value):
		teeth = value
		emit_changed()

@export_group("Motor")
@export var isMotorized := false
@export var motorSpeed := 1.0
@export var motorTorque := 30000.0

@export_group("Crank")
@export var hasCrank := false
@export var crankDistance := 50.0
