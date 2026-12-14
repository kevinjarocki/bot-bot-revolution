extends Resource
class_name BotData

signal hp_changed(currentHealth, maxHealth)
signal killed

@export var bot_name: String
@export var rigidNode: PackedScene
@export var maxHealth: int = 10

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
