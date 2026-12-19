extends StaticBody2D

@onready var visualNode = $Line2D
@onready var colNode = $CollisionPolygon2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var pointArray = Geometry2D.offset_polyline(visualNode.points,visualNode.width/2,Geometry2D.JOIN_MITER,Geometry2D.END_BUTT)
	colNode.polygon = pointArray[0]
	print(pointArray[0])
	colNode.position = visualNode.position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
