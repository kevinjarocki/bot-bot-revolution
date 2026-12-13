extends Control

var wallToggle = false
var line2Dnode: Line2D

@onready var blueprintNode: Node2D = $EditingGrid/SubViewportContainer/SubViewport/Blueprint
const WHEEL_SCENE: PackedScene = preload("res://mechanicalParts/wheel.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if BotHolder.playerBot != null:
		
		BotHolder.playerBot.position = Vector2.ZERO
		BotHolder.playerBot.rotation = 0.0
		#If the player has a bot already made; delete what ever else is in the blueprint so there is only the players bot
		for x in blueprintNode.get_children():
			if x is CanvasLayer:
				pass
			else:
				x.queue_free()
		#Reparent all the parts of the bot to the blueprint
		for x in BotHolder.playerBot.get_children():
			
			if x is CollisionPolygon2D:
				continue
			
			if x is Line2D:
				line2Dnode = x
				line2Dnode.position = Vector2.ZERO
				var shifted := PackedVector2Array()
				for pt in line2Dnode.points:
					shifted.append(pt + Vector2(365, 155))
					line2Dnode.points = shifted
				x.reparent(blueprintNode)
				continue
				
			x.reparent(blueprintNode)
			x.position += Vector2(365, 155)
	
	else:
		line2Dnode = Line2D.new()
		blueprintNode.add_child(line2Dnode)

	_on_teeth_slider_value_changed($PanelContainer/VBoxContainer/TeethSlider.value)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event):	
	if $DeleteOverlay.delete_mode:
		return
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		if $EditingGrid.get_global_rect().has_point(get_global_mouse_position()):
			#if you pressed in the blueprint rectangle and the toggle for walls is on, it will draw a wall at the location
			if wallToggle:
				line2Dnode.add_point(blueprintNode.get_global_mouse_position().snapped(Vector2(24,24)))
				
			pass

func _on_wall_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$DeleteModeButton.button_pressed = false
	wallToggle = toggled_on
	
	if !toggled_on:
		$PanelContainer/VBoxContainer/WallButton.text = "Wall Piece"
		if line2Dnode.points.size() <= 1:
			line2Dnode.clear_points()
		elif line2Dnode.points[0] != line2Dnode.points[-1]:
			line2Dnode.add_point(line2Dnode.points[0])
		pass
	
	else:
		$PanelContainer/VBoxContainer/WallButton.text = "Click nodes to place exterior walls for your bot"
	
	pass # Replace with function body.


func _on_delete_mode_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$PanelContainer/VBoxContainer/WallButton.button_pressed = false
	$DeleteOverlay.set_delete_mode(toggled_on)


func _on_clear_walls_pressed() -> void:
	line2Dnode.clear_points()
	pass # Replace with function body.


func _on_launch_pressed() -> void:
	
	var offset: Vector2
	for x in line2Dnode.points:
		offset += x
	offset = offset/line2Dnode.points.size()
	
	var centered_points := PackedVector2Array()
	for x in line2Dnode.points:
		centered_points.append(x - offset)
	
	#Create a temporary RigidBody/model of the player bot (and then at the end will transfer all this to the singleton)
	$DeleteModeButton.button_pressed = false
	var playerBotRigid = RigidBody2D.new()
	var CollisionPolygon = CollisionPolygon2D.new()
	CollisionPolygon.polygon = centered_points

	playerBotRigid.add_child(CollisionPolygon)
	var line2D = Line2D.new()
	line2D.points = centered_points
	playerBotRigid.add_child(line2D)
	
	#var wheel = WHEEL_SCENE.instantiate()
	#wheel.gravity_scale = 0
	#wheel.position = Vector2(300, 155)
	#playerBotRigid.add_child(wheel)
	#
	#var pin = PinJoint2D.new()
	#playerBotRigid.add_child(pin)
	#pin.position = wheel.position
	#pin.node_a = pin.get_path_to(playerBotRigid)
	#pin.node_b = pin.get_path_to(wheel)
	#pin.motor_enabled = false
	#pin.motor_target_velocity = 3
	
	##Determine what is inside the bot to determine what is being transfered over. Anything outside the bots enclosed area will not be moved
	print(CollisionPolygon.polygon)
	for x in blueprintNode.get_children():
		print(x)
		#We skip CanvasLayer
		if x is CanvasLayer:
			continue
		print(x.position)
		print (x.position - offset)
		
		if x is Line2D:
			pass
		
		#This is the check for if it is in the collision polygon
		
		elif Geometry2D.is_point_in_polygon(x.position - offset, CollisionPolygon.polygon):
			#If wheel: we want to do the pin
			#if "type" in x:
			#	if x.type == "wheel":
			#		for i in x.get_children():
			#			if i is PinJoint2D:
			#				i.node_a = playerBotRigid
			x.position -= offset
			x.reparent(playerBotRigid)
			
			
	BotHolder.playerBot = playerBotRigid
	get_tree().change_scene_to_file("res://levels/sandbox.tscn")
	pass # Replace with function body.


func _on_teeth_slider_value_changed(value: float) -> void:
	var teeth := int(value)
	$PanelContainer/VBoxContainer/TeethLabel.text = "Teeth: %d" % teeth
	$PanelContainer/VBoxContainer/GearItem/SubViewport/SampleGear.teeth = teeth
	
	# just adding for a test
	$PanelContainer/VBoxContainer/GearItem/SubViewport/SampleGear.tooth_size.x = teeth
	$PanelContainer/VBoxContainer/GearItem/SubViewport/SampleGear.tooth_size.y = teeth
# this function updates the label and sample gear when slider changes
