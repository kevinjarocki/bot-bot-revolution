extends baseLevel

var spawnerNodes = []
var targetKill = 0
var killCount = 0:
	set(value):
		killCount = value
		$CanvasLayer/Goal.text = "Destroyed: " + str(killCount) + "/" + str(targetKill)
		if killCount >= targetKill and !complete:
			_level_complete()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	for x in get_children():
		if x is Marker2D and x != $SpawnPoint:
			spawnerNodes.append(x)

	targetKill = spawnerNodes.size()
	$CanvasLayer/Goal.text = "Destroyed: 0/" + str(targetKill)

	var crateScene = preload("res://enemyBots/Crate.tscn")
	for spawner in spawnerNodes:
		var inst = crateScene.instantiate()
		for x in inst.get_children():
			if x is Camera2D:
				x.queue_free()
		add_child(inst)
		inst.global_position = spawner.global_position
		# One-shot so a crate can't be counted twice if it takes damage again before queue_free runs.
		inst.killed.connect(_on_crate_killed, CONNECT_ONE_SHOT)

func _on_crate_killed() -> void:
	killCount += 1
