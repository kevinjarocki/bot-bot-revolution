extends Line2D

@export var jitterSpeed: float = 0.2
@export var jitterStrength = 5
var timer: float = 0
var default_width = width

var basePoints : PackedVector2Array

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	default_width = width
	width = default_width -2
	basePoints = points


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	
	if timer >= jitterSpeed:
		
		timer = 0
		var new_points := PackedVector2Array()
		
		for i in range(basePoints.size() -1):
			var segment = basePoints[i + 1] - basePoints[i] #gets the difference between this step and the step before
			var direction = segment.normalized()
			var pos = basePoints[i]
			var length = segment.length()
			var iterations: int = (length / 10) * jitterStrength
			if iterations <= 2:
				iterations = 2
			var perp = direction.orthogonal()

			for x in range(iterations):
				var t = float(x) / float(iterations - 1)
				var along: float = length * t
				var jitter = randf_range(-2*jitterStrength, 2*jitterStrength) * perp
				new_points.append(pos + along * direction + jitter)

		points = new_points
		
	pass
