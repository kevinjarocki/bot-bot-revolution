extends Control

@onready var wallToggleBtn = $PanelContainer/VBoxContainer/WallButton
var firstWall = true
var first2DNode: Line2D
var line2Dnode: Line2D

@onready var blueprintNode: Node2D = $EditingGrid/SubViewportContainer/SubViewport/Blueprint
const WHEEL_SCENE: PackedScene = preload("res://mechanicalParts/wheel.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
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
					shifted.append(pt + Vector2(365, 155))
					line2Dnode.points = shifted
				x.reparent(blueprintNode)
				continue
				
			x.reparent(blueprintNode)
			x.position += Vector2(365, 155)
			if x is Gear:
				for child in x.get_children():
					if child is Wheel:
						child.isLive = false
	
	else:
		line2Dnode = Line2D.new()
		blueprintNode.add_child(line2Dnode)

	_on_teeth_slider_value_changed($PanelContainer/VBoxContainer/TeethSlider.value)
	line2Dnode.width = Settings.SNAP_SIZE.y/2
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event):
	
	if $DeleteOverlay.delete_mode:
		return
		
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		
		#Wall placement logic
		if wallToggleBtn.button_pressed:
			
			if $EditingGrid.get_global_rect().has_point(get_global_mouse_position()):
				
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
		
	elif first2DNode:
		first2DNode.queue_free()
		
	firstWall = false
	
	#If second segment is the same point as first segment; ignore second click
	if (line2Dnode.points.size() == 1) and (line2Dnode.points[0] == tempPos):
		pass
	
	#If the new point will intersect, all previous segments (except for most recent segment)
	elif line2Dnode.points.size() >= 2 and _intersection_checker(tempPos):
		line2Dnode.clear_points()
		firstWall = true
	
	#If you complete the enclosure. Toggle off build mode
	elif (line2Dnode.points.size() >=2 ) and (line2Dnode.points[0] == tempPos):
		line2Dnode.add_point(tempPos)
		wallToggleBtn.press()
	
	#Check if you double back on your most recent line (ILLEGAL!)
	elif ( line2Dnode.points.size() >= 2 and 
	(line2Dnode.points[-1] - line2Dnode.points[-2]).normalized() ==  (tempPos - line2Dnode.points[-1]).normalized()*-1 ):
		line2Dnode.remove_point(line2Dnode.points.size() - 1)
	
	#Catchall (Usually (hopefully only)) when placing second point
	else:
		line2Dnode.add_point(tempPos)

#When you toggle the walls button
func _on_wall_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$DeleteModeButton.button_pressed = false
		firstWall = true
		line2Dnode.clear_points()
		$WallsTooltip.visible = true
		wallToggleBtn.text = "Click nodes to place exterior walls for your bot"
		
	if !toggled_on:
		wallToggleBtn.button_pressed = false
		wallToggleBtn.text = "Wall Piece"
		$WallsTooltip.visible = false
		if line2Dnode.points.size() <= 2:
			line2Dnode.clear_points()
		elif line2Dnode.points[0] != line2Dnode.points[-1] and !_intersection_checker(line2Dnode.points[0]):
			_make_chasis_line(line2Dnode.points[0])
	
	pass # Replace with function body.

#Checks intersections but ignores the most recent line
func _intersection_checker(tempPos):
	
	for x in range(line2Dnode.points.size() - 1):
		var checker = Geometry2D.segment_intersects_segment(line2Dnode.points[0+x], line2Dnode.points[1+x], line2Dnode.points[-1], tempPos)
		if (checker != null) and (checker != line2Dnode.points[-1]) and (line2Dnode.points[0] != checker):
			return true
			
	return false

func _on_delete_mode_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$PanelContainer/VBoxContainer/WallButton.button_pressed = false
	$DeleteOverlay.set_delete_mode(toggled_on)

#You press top right button and now we create the bot and send it over to the next scene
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
	physicsMat.friction = 0.5
	playerBotRigid.physics_material_override = physicsMat
	
	var cameraNode = Camera2D.new()
	playerBotRigid.add_child(cameraNode)
	cameraNode.zoom -= Vector2(.5, .5)
	
	BotHolder.playerBot = playerBotRigid
	get_tree().change_scene_to_file("res://levels/sandbox.tscn")
	pass # Replace with function body.


func _on_teeth_slider_value_changed(value: float) -> void:
	var teeth := int(value)
	$PanelContainer/VBoxContainer/TeethLabel.text = "Teeth: %d" % teeth
	$PanelContainer/VBoxContainer/GearItem/SubViewport/SampleGear.teeth = teeth
	
# this function updates the label and sample gear when slider changes

# Function to handle Base Main Gear RPM slider value change
func _on_base_main_gear_rpm_slider_value_changed(value: float) -> void:
	var rpm := int(value)
	$CentralMainGearTuning/BaseMainGearRPMLabel.text = "Base Main Gear RPM: %d" % rpm
	
	# Update the blueprint node's base main gear RPM property
	if blueprintNode.has_method("set_base_main_gear_rpm"):
		var method = blueprintNode.get_method("set_base_main_gear_rpm")
		method.call(rpm)

# Function to handle Gear Ratio slider value change
func _on_gear_ratio_slider_value_changed(value: float) -> void:
	var ratio := round(value * 100.0) / 100.0
	$CentralMainGearTuning/GearRatioLabel.text = "Gear Ratio: %.2fx (Speed vs Torque)" % ratio
	
	# Update the blueprint node's gear ratio property
	if blueprintNode.has_method("set_gear_ratio"):
		var method = blueprintNode.get_method("set_gear_ratio")
		method.call(ratio)
