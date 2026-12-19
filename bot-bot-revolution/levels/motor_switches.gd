extends HBoxContainer
# spawns an on/off switch for every motorized gear on the player's bot

const SWITCH_ON := preload("res://GameArt/switchON.png")
const SWITCH_OFF := preload("res://GameArt/switchOFF.png")

var motorGears: Array[Gear] = []


func _ready() -> void:
	# children are ready before the level root, so wait for it to spawn playerBotInst
	if owner.is_node_ready():
		spawnSwitches()
	else:
		owner.ready.connect(spawnSwitches, CONNECT_ONE_SHOT)


func spawnSwitches() -> void:
	var bot = owner.get("playerBotInst")
	if bot == null:
		return
	motorGears.clear()
	for gear in bot.find_children("*", "Gear", true, false):
		if gear.data != null and gear.data.isMotorized:
			gear.data = gear.data.duplicate()
			motorGears.append(gear)
	motorGears.sort_custom(func(a, b): return a.global_position.x < b.global_position.x)

	for i in motorGears.size():
		var gear := motorGears[i]
		var entry := VBoxContainer.new()
		var label := Label.new()
		label.text = "Motor %d" % (i + 1)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var switch := TextureButton.new()
		switch.toggle_mode = true
		switch.texture_normal = SWITCH_OFF
		switch.texture_pressed = SWITCH_ON
		switch.button_pressed = true
		switch.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		switch.toggled.connect(gear.setMotorized)
		entry.add_child(label)
		entry.add_child(switch)
		add_child(entry)
