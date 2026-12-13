extends Control

@onready var wallToggleBtn = $PanelContainer/VBoxContainer/WallButton
var firstWall = true
var first2DNode: Line2D
var line2Dnode: Line2D

@onready var blueprintNode: Node2D = $EditingGrid/SubViewportContainer/SubViewport/Blueprint
var selected_motor: Gear
var selected_motor_color: Color

@onready var levelNodes = [$HBoxContainer/Level1, $HBoxContainer/Level2, $HBoxContainer/Level3, $HBoxContainer/Level4]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	BotHolder.currentLevel = null
	#If Bot already made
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
			
			if x is CollisionPolygon2D or x is Camera2D:
				continue
			
			if x is Line2D:
				line2Dnode = x
				line2Dnode.position = Vector2.ZERO
				var shifted := PackedVector2Array()
				for pt in line2Dnode.points:
					shifted.append(pt + ($EditingGrid.size / 2))
					line2Dnode.points = shifted
				x.reparent(blueprintNode)
				continue
				
			x.reparent(blueprintNode)
			x.position += $EditingGrid.size / 2
			if x is Gear:
				for child in x.get_children():
					if child is Wheel:
						child.isLive = false
	
	else:
		line2Dnode = Line2D.new()
		blueprintNode.add_child(line2Dnode)

	_on_teeth_slider_value_changed($PanelContainer/VBoxContainer/TeethSlider.value)
	line2Dnode.width = Settings.SNAP_SIZE.y/2
	blueprintNode.child_entered_tree.connect(_on_blueprint_child_entered)
	blueprintNode.child_exiting_tree.connect(_on_blueprint_child_exiting)
	for child in blueprintNode.get_children():
		_on_blueprint_child_entered(child)
	_update_motor_direction_control()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_blueprint_child_exiting(child: Node) -> void:
	if child == selected_motor:
		_select_motor(null)
	if child is Gear:
		var selection_handler := _on_gear_selected.bind(child)
		if child.selected.is_connected(selection_handler):
			child.selected.disconnect(selection_handler)

func _on_blueprint_child_entered(child: Node) -> void:
	if child is Gear:
		var selection_handler := _on_gear_selected.bind(child)
		if not child.selected.is_connected(selection_handler):
			child.selected.connect(selection_handler)

func _on_gear_selected(gear: Gear) -> void:
	if wallToggleBtn.button_pressed or $DeleteOverlay.delete_mode:
		return
	if gear.data != null and gear.data.isMotorized:
		_select_motor(gear)
	else:
		_select_motor(null)

func _select_motor(motor: Gear) -> void:
	if is_instance_valid(selected_motor):
		selected_motor.get_node("gearDrawing").self_modulate = selected_motor_color
	selected_motor = motor
	if is_instance_valid(selected_motor):
		var drawing: Node2D = selected_motor.get_node("gearDrawing")
		selected_motor_color = drawing.self_modulate
		drawing.self_modulate = Color(1.0, 0.8, 0.2)
	_update_motor_direction_control()

func _update_motor_direction_control() -> void:
	var has_motor := is_instance_valid(selected_motor)
	$ReverseMotorButton.disabled = not has_motor or is_zero_approx(selected_motor.data.motorSpeed)
	if not has_motor:
		$MotorDirectionLabel.text = "Click a motor to select it"
	elif is_zero_approx(selected_motor.data.motorSpeed):
		$MotorDirectionLabel.text = "Selected motor: Stopped"
	elif selected_motor.data.motorSpeed > 0.0:
		$MotorDirectionLabel.text = "Selected motor: Clockwise"
	else:
		$MotorDirectionLabel.text = "Selected motor: Counterclockwise"

func _on_reverse_motor_button_pressed() -> void:
	if not is_instance_valid(selected_motor) or selected_motor.get_parent() != blueprintNode or selected_motor.is_queued_for_deletion():
		_select_motor(null)
		return
	var motor_data: gearData = selected_motor.data.duplicate()
	motor_data.motorSpeed = -motor_data.motorSpeed
	selected_motor.data = motor_data
	_update_motor_direction_control()

func _input(event):
	
	if $DeleteOverlay.delete_mode and event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		if !$EditingGrid.get_global_rect().has_point(get_global_mouse_position()):
			$DeleteModeButton.button_pressed = false
		return
	
	elif $DeleteOverlay.delete_mode:
		return
		
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		
		#Wall placement logic
		if wallToggleBtn.button_pressed:
			
			if $EditingGrid.get_global_rect().has_point(get_global_mouse_position()):
				
				if line2Dnode.points.size() >= 3:
					if line2Dnode.points[0] == line2Dnode.points[-1]:
						wallToggleBtn.press()
						return
				
				var tempPos: Vector2 = blueprintNode.get_global_mouse_position().snapped(Settings.SNAP_SIZE)
				_make_chasis_line(tempPos)
					
			#If you press the button
			elif wallToggleBtn.get_global_rect().has_point(get_global_mouse_position()):
				pass
				
			#If clicked outside of area, therefore, exit wall build mode
			else:
				wallToggleBtn.press()

func _make_chasis_line(tempPos):
	#This "firstwall" is just to place a temporary visual at the location. This gets deleted after the second click is located and therefore a real wall is drawn
	if firstWall:
		first2DNode = Line2D.new()
		first2DNode.add_point(tempPos - Vector2(Settings.SNAP_SIZE.x/4,0) + $EditingGrid.position) 
		first2DNode.add_point(tempPos + Vector2(Settings.SNAP_SIZE.x/4,0)+ $EditingGrid.position) 
		first2DNode.width = Settings.SNAP_SIZE.y/2
		add_child(first2DNode)
		
	elif first2DNode and line2Dnode.points.size() == 1:
		first2DNode.queue_free()
		
	firstWall = false
	
	#If second segment is the same point as first segment; ignore second click
	if (line2Dnode.points.size() >= 1) and (line2Dnode.points[-1] == tempPos):
		pass
	
	#Check if you double back on your most recent line (ILLEGAL!)
	elif ( line2Dnode.points.size() >= 2 and 
	(line2Dnode.points[-1] - line2Dnode.points[-2]).normalized() ==  (tempPos - line2Dnode.points[-1]).normalized()*-1 ):
		line2Dnode.remove_point(line2Dnode.points.size() - 1)
	
	#If the new point will intersect, all previous segments (except for most recent segment)
	elif line2Dnode.points.size() >= 3 and _intersection_checker(tempPos):
		line2Dnode.clear_points()
		firstWall = true
	
	#If you complete the enclosure. Toggle off build mode
	elif (line2Dnode.points.size() >=2 ) and (line2Dnode.points[0] == tempPos):
		line2Dnode.add_point(tempPos)
		#wallToggleBtn.press()
	
	#Catchall (Usually (hopefully only)) when placing second point
	else:
		line2Dnode.add_point(tempPos)

#When you toggle the walls button
func _on_wall_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		_select_motor(null)
		$DeleteModeButton.button_pressed = false
		firstWall = true
		line2Dnode.clear_points()
		$WallsTooltip.visible = true
		wallToggleBtn.text = "Click nodes to place exterior walls for your bot"
		
	if !toggled_on:
		
		if line2Dnode.points.size() <= 2:
			line2Dnode.clear_points()
		elif line2Dnode.points[0] != line2Dnode.points[-1]:
			print("here")
			_make_chasis_line(line2Dnode.points[0])
			
		wallToggleBtn.button_pressed = false
		wallToggleBtn.text = "Wall Piece"
		$WallsTooltip.visible = false
	
	pass # Replace with function body.

#Checks intersections but ignores the most recent line
func _intersection_checker(tempPos):
	for x in range(line2Dnode.points.size() - 2):
		var checker = Geometry2D.segment_intersects_segment(line2Dnode.points[0+x], line2Dnode.points[1+x], line2Dnode.points[-1], tempPos)
		if (checker != null) and (checker != line2Dnode.points[-1]) and (line2Dnode.points[0] != checker):
			return true
			
	return false

func _on_delete_mode_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		_select_motor(null)
		$PanelContainer/VBoxContainer/WallButton.button_pressed = false
	$DeleteOverlay.set_delete_mode(toggled_on)

func _pack_up_bot():
	_select_motor(null)
	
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
	
	##Determine what is inside the bot to determine what is being transfered over. Anything outside the bots enclosed area will not be moved
	for x in blueprintNode.get_children():
		#We skip CanvasLayer
		if x is CanvasLayer:
			continue
		
		if x is Line2D:
			pass
		
		#This is the check for if it is in the collision polygon
		elif Geometry2D.is_point_in_polygon(x.position - offset, CollisionPolygon.polygon):
				
			x.position -= offset
			x.reparent(playerBotRigid)
			#physics_material_override
			
			if x is Gear:
				for child in x.get_children():
					if child is Wheel:
						var wheelPin = child.get_node("PinJoint2D")
						wheelPin.node_a = wheelPin.get_path_to(playerBotRigid)
			
			
	##Change up the physics material of the mainChasis
	var physicsMat = PhysicsMaterial.new()
	physicsMat.friction = 0.1
	playerBotRigid.physics_material_override = physicsMat
	
	var cameraNode = Camera2D.new()
	playerBotRigid.add_child(cameraNode)
	cameraNode.zoom -= Vector2(.5, .5)
	
	BotHolder.playerBot = playerBotRigid
	pass

#You press top right button and now we create the bot and send it over to the next scene
func _on_launch_pressed() -> void:
	_pack_up_bot()
	get_tree().change_scene_to_file("res://levels/sandbox.tscn")
	pass # Replace with function body.



func _on_teeth_slider_value_changed(value: float) -> void:
	var teeth := int(value)
	$PanelContainer/VBoxContainer/TeethLabel.text = "Teeth: %d" % teeth
	$PanelContainer/VBoxContainer/GearEntry/GearItem/SubViewport/SampleGear.teeth = teeth
	
# this function updates the label and sample gear when slider changes

func _on_level_1_pressed() -> void:
	_pack_up_bot()
	BotHolder.currentLevel = 1
	get_tree().change_scene_to_file("res://levels/level1.tscn")
	pass # Replace with function body.

func _on_level_2_pressed() -> void:
	_pack_up_bot()
	BotHolder.currentLevel = 2
	get_tree().change_scene_to_file("res://levels/level2.tscn")
	pass # Replace with function body.

func _on_level_3_pressed() -> void:
	_pack_up_bot()
	BotHolder.currentLevel = 3
	get_tree().change_scene_to_file("res://levels/Level3Hill.tscn")
