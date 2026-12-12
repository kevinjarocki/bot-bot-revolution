extends Line2D

@onready var shapeNode = $"../CollisionShape2D"

@export var jitterSpeed: float = 0.2
@export var jitterStrength = 5
var timer: float = 0
var height
var length
var pos
var direction
var default_width = width

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	height = width
	var delta = points[1] - points[0]
	length = delta.length()
	direction = delta.normalized()
	pos = points[0]
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	width = default_width -2
	timer += delta
	
	if timer >= jitterSpeed:
		
		timer = 0
		
		var iterations: int = (length / 10 ) * jitterStrength
		if iterations <= 2:
			iterations = 2
			
		var new_points := PackedVector2Array()
		new_points.resize(iterations)

		var perp = direction.orthogonal()

		for x in range(iterations):
			var t = float(x) / float(iterations - 1)
			var along: float = length * t
			var jitter = randf_range(-2*jitterStrength, 2*jitterStrength) * perp
			new_points[x] = pos + along * direction + jitter

		points = new_points
		
	pass
