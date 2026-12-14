@tool
extends Node2D
@export var radius: float:
	get:
		return teeth * radius_per_tooth

@export var teeth := 5:
	set(value):
		teeth = value
		queue_redraw()
@export var radius_per_tooth := 3.6:
	set(value):
		radius_per_tooth = value
		queue_redraw()
@export var tooth_size := Vector2(20, 22):
	set(value):
		tooth_size = value
		queue_redraw()
@export var tooth_texture: Texture2D:
	set(value):
		tooth_texture = value
		queue_redraw()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
func _draw():
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, Color.WHITE, 2.0, true)
	for i in teeth:
		var angle = TAU * i/teeth
		var dir = Vector2.from_angle(angle)
		draw_set_transform(dir*(radius + tooth_size.y/2), angle + TAU /4 )
		draw_texture_rect(tooth_texture, Rect2(Vector2(-tooth_size.x/2,-tooth_size.y/2),tooth_size),false)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
