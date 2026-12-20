extends Node2D
class_name WheelDropGuide

const ARROW_COLOR := Color(1.0, 1.0, 1.0, 0.9)
const DASH_LENGTH := 10.0
const DASH_GAP := 7.0
const LINE_WIDTH := 3.0
const ARROW_HEAD_LENGTH := 14.0
const ARROW_HEAD_WIDTH := 7.0

@onready var blueprint: Node2D = $"../Blueprint"

var dragging_wheel: Wheel
var dragging_from_menu := false


func start_wheel_drag(wheel: Wheel) -> void:
	dragging_wheel = wheel
	queue_redraw()


func start_menu_drag(part_name: String) -> void:
	if part_name == Game.WHEEL or part_name == Game.SAW:
		dragging_from_menu = true
		queue_redraw()


func end_menu_drag(part_name: String) -> void:
	if part_name == Game.WHEEL or part_name == Game.SAW:
		dragging_from_menu = false
		queue_redraw()


func _process(_delta: float) -> void:
	if is_instance_valid(dragging_wheel) and not dragging_wheel.dragging:
		dragging_wheel = null
	queue_redraw()


func _draw() -> void:
	var has_wheel_drag := is_instance_valid(dragging_wheel) and dragging_wheel.dragging
	if not has_wheel_drag and not dragging_from_menu:
		return

	var source := blueprint.get_global_mouse_position()
	var source_offset := 45.0
	if has_wheel_drag:
		source = dragging_wheel.global_position
		source_offset = dragging_wheel.radius + 8.0

	for target in _get_drop_targets():
		var direction := target - source
		var distance := direction.length()
		if distance < 1.0:
			continue
		direction /= distance
		_draw_dashed_arrow(source + direction * source_offset, target, direction)


func _get_drop_targets() -> Array[Vector2]:
	var targets: Array[Vector2] = []
	for gear in blueprint.find_children("*", "Gear", true, false):
		if is_instance_valid(dragging_wheel) and dragging_wheel.get_parent() == gear:
			continue
		_add_unique_target(targets, gear.global_position)

	# Mechanism pins, such as the Piston or Quick Return arm pins, can accept a
	# wheel. A normal gear pin is represented by the gear target above.
	for pin in blueprint.find_children("*", "AxlePin", true, false):
		if pin.get_node_or_null("Area2D") == null:
			continue
		_add_unique_target(targets, pin.global_position)

	return targets


func _add_unique_target(targets: Array[Vector2], target: Vector2) -> void:
	if targets.any(func(existing): return existing.distance_to(target) < 1.0):
		return
	targets.append(target)


func _draw_dashed_arrow(source: Vector2, target: Vector2, direction: Vector2) -> void:
	var arrow_tip := target - direction * 6.0
	var arrow_base := arrow_tip - direction * ARROW_HEAD_LENGTH
	var dash_end := arrow_base

	draw_dashed_line(
		source,
		dash_end,
		ARROW_COLOR,
		LINE_WIDTH,
		DASH_LENGTH,
		DASH_GAP,
		false
	)
	var perpendicular := Vector2(-direction.y, direction.x) * ARROW_HEAD_WIDTH
	draw_line(arrow_tip, arrow_base + perpendicular, ARROW_COLOR, LINE_WIDTH, true)
	draw_line(arrow_tip, arrow_base - perpendicular, ARROW_COLOR, LINE_WIDTH, true)
