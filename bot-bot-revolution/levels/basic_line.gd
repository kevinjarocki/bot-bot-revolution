extends StaticBody2D

@onready var visualNode = $Line2D
@onready var colNode = $CollisionPolygon2D

var height
var length
var pos
var direction

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	height = visualNode.width
	var delta = visualNode.points[1] - visualNode.points[0]
	length = delta.length()
	direction = delta.normalized()
	pos = visualNode.points[0]

	colNode.polygon = PackedVector2Array([
		pos + (height/2 * direction.orthogonal()),
		pos + (height/2 * direction.orthogonal() + (length*direction)),
		pos + (height/2 * -direction.orthogonal() + (length*direction)),
		pos + (height/2 * -direction.orthogonal()),
	])
	
	print(pos)
	print(length)
	print(direction)
	print(height)
	print(colNode.polygon)

	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	pass
