extends baseLevel

@export var enemyScene: PackedScene

func _ready() -> void:
	spawnEnemy()
	super()

func spawnEnemy() -> void:
	var enemy = enemyScene.instantiate()
	for part in enemy.find_children("*", "LivePart", true, false):
		part.isLive = true # saved in blueprint mode so wake the parts up
	enemy.position = $SpawnPoint2.position # before add_child so wheels go live in the right spot
	add_child(enemy)
	enemy.killed.connect(_level_complete)
