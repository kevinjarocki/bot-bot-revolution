extends baseLevel

@onready var spawnerNodes = []
var targetKill = 5
var killCount = 0:
	set (value):
		killCount = value
		$CanvasLayer/Goal.text = "Destroyed: " + str(killCount) + "/" + str(targetKill)
		if killCount >= targetKill:
			_level_complete()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	for x in get_children():
		if x is Marker2D:
			if x == $SpawnPoint:
				continue
			else:
				spawnerNodes.append(x)
	
	$CanvasLayer/Goal.text = "Destroyed: 0/" + str(targetKill)
	for i in spawnerNodes:
		print(i)
		var inst = preload("res://enemyBots/staticBot.tscn")
		inst = inst.instantiate()
		add_child(inst)
		inst.position = i.position
		inst.killed.connect(_on_dummy_kill)
	
	pass # Replace with function body.
	
func _on_dummy_kill ():
	killCount += 1
