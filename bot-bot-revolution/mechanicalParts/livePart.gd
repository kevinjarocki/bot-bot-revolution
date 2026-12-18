extends RigidBody2D
class_name LivePart

@export var isLive := false # false in blueprint true in a level
@export var damage := 0.0
@export var health := 1.0

var dragging := false
signal selected

func _ready() -> void:
	if isLive:
		freeze = false
		var spot = global_transform
		top_level = true # stop following parent so physics can move me
		global_transform = spot
	else:
		freeze = true

func _physics_process(delta: float) -> void:
	if isLive:
		pass
	elif dragging:
		global_position = get_global_mouse_position().snapped(Settings.SNAP_SIZE)

func onPartClicked(viewport, event, shapeIdx) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		selected.emit()
		dragging = true

func _input(event: InputEvent) -> void:
	if dragging:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			dragging = false
			onDropped()

func onDropped() -> void:
	pass # parts override this to snap onto stuff
