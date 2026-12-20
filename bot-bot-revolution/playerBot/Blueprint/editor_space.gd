extends Control

const WheelDropGuideScene := preload("res://playerBot/Blueprint/wheel_drop_guide.gd")

@export var weight = 0.00004 #this number times total area for a weight (Full blueprint is 1,000,000)
@export var toothWeight = 0.05

@onready var wallToggleBtn = $PanelContainer/VBoxContainer/WallButton
var firstWall = true
var first2DNode: Line2D
var line2Dnode: Line2D

var blueprintBlockingRect: ColorRect
var gameplayBlockingRect: ColorRect

@onready var blueprintNode: Node2D = $EditingGrid/SubViewportContainer/SubViewport/Blueprint
@onready var part_controls_window: PanelContainer = $PartControlsWindow
@onready var part_controls_title: Label = $PartControlsWindow/MarginContainer/VBoxContainer/TitleBar/TitleLabel
@onready var teeth_label: Label = $PartControlsWindow/MarginContainer/VBoxContainer/TeethLabel
@onready var teeth_slider: HSlider = $PartControlsWindow/MarginContainer/VBoxContainer/TeethSlider
@onready var motor_controls: HBoxContainer = $PartControlsWindow/MarginContainer/VBoxContainer/MotorControls
@onready var motor_direction_label: Label = $PartControlsWindow/MarginContainer/VBoxContainer/MotorControls/MotorDirectionLabel
@onready var reverse_motor_button: Button = $PartControlsWindow/MarginContainer/VBoxContainer/MotorControls/ReverseMotorButton
@onready var wheel_controls: VBoxContainer = $PartControlsWindow/MarginContainer/VBoxContainer/WheelControls
@onready var wheel_radius_label: Label = $PartControlsWindow/MarginContainer/VBoxContainer/WheelControls/RadiusLabel
@onready var wheel_radius_slider: HSlider = $PartControlsWindow/MarginContainer/VBoxContainer/WheelControls/RadiusSlider

@onready var rotation_controls: VBoxContainer = $PartControlsWindow/MarginContainer/VBoxContainer/RotationControls
@onready var rotation_label: Label = $PartControlsWindow/MarginContainer/VBoxContainer/RotationControls/RotationLabel
@onready var rotation_slider: HSlider = $PartControlsWindow/MarginContainer/VBoxContainer/RotationControls/RotationSlider

@onready var crank_controls: HBoxContainer = $PartControlsWindow/MarginContainer/VBoxContainer/CrankControls
@onready var crank_label: Label = $PartControlsWindow/MarginContainer/VBoxContainer/CrankControls/CrankLabel
@onready var crank_slider: HSlider = $PartControlsWindow/MarginContainer/VBoxContainer/CrankControls/CrankSlider
@onready var pivot_controls: HBoxContainer = $PartControlsWindow/MarginContainer/VBoxContainer/PivotControls
@onready var pivot_label: Label = $PartControlsWindow/MarginContainer/VBoxContainer/PivotControls/PivotLabel
@onready var pivot_slider: HSlider = $PartControlsWindow/MarginContainer/VBoxContainer/PivotControls/PivotSlider

var selected_gear: Gear
var selected_gear_color: Color
var selected_wheel: Wheel
var selected_wheel_color: Color
var wheel_drop_guide: WheelDropGuide

@onready var part_items: Array[Node] = $PanelContainer/VBoxContainer.find_children("*", "MenuPartItem", true, false)
@onready var level_label: Label = $VBoxContainer/HBoxContainer/LevelLabel
@onready var status_label: Label = $VBoxContainer/Label
var part_refresh_queued := false
var level_scene := Game.get_level_scene(BotHolder.currentLevel)

func _ready() -> void:
	#Settings for the blocking element to prevent you from moving the gears/wheels etc. while drawing lines
	blueprintBlockingRect = ColorRect.new()
	blueprintBlockingRect.color = Color(0,0,0,0)
	blueprintBlockingRect.mouse_filter = Control.MOUSE_FILTER_STOP
	blueprintBlockingRect.position = $EditingGrid.position
	blueprintBlockingRect.size = $EditingGrid.size
	
	#Level info
	if Game.has_part_limits():
		level_label.text = Game.LEVELS[BotHolder.currentLevel]["name"]
	
		status_label.text = Game.LEVELS[BotHolder.currentLevel]["help"]
	
	_draw_Bot()

	wheel_drop_guide = WheelDropGuideScene.new()
	wheel_drop_guide.z_index = 100
	$EditingGrid/SubViewportContainer/SubViewport.add_child(wheel_drop_guide)
	for item in part_items:
		item.drag_started.connect(wheel_drop_guide.start_menu_drag)
		item.drag_ended.connect(wheel_drop_guide.end_menu_drag)
	
	line2Dnode.width = Settings.SNAP_SIZE.y/2
	blueprintNode.child_entered_tree.connect(_on_blueprint_child_entered)
	blueprintNode.child_exiting_tree.connect(_on_blueprint_child_exiting)
	for child in blueprintNode.get_children():
		_on_blueprint_child_entered(child)
	_update_part_controls()
	_refresh_part_counts()
	
	pass # Replace with function body.

func _draw_Bot():
	
	#If Bot already made
	if BotHolder.playerBot != null:
		
		BotHolder.playerBot.position = Vector2.ZERO
		BotHolder.playerBot.rotation = 0.0
		#If the player has a bot already made; delete what ever else is in the blueprint so there is only the players bot
		for x in blueprintNode.get_children():
			if x is CanvasLayer:
				pass
			else:
				blueprintNode.remove_child(x)
				x.queue_free()
		#Reparent all the parts of the bot to the blueprint
		for x in BotHolder.playerBot.get_children():
			
			if x is CollisionPolygon2D or x is Camera2D:
				continue
			
			var copy = x.duplicate()
			
			if copy is Line2D:
				line2Dnode = copy
				line2Dnode.position = Vector2.ZERO
				var shifted := PackedVector2Array()
				for pt in line2Dnode.points:
					shifted.append(pt + ($EditingGrid.size / 2))
					line2Dnode.points = shifted
				blueprintNode.add_child(copy)
				continue
				
			blueprintNode.add_child(copy)
			copy.position += $EditingGrid.size / 2
			for part in x.find_children("*", "LivePart", true, false):
				part.isLive = false
				
	else:
		line2Dnode = Line2D.new()
		blueprintNode.add_child(line2Dnode)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Part name -> how many of that part are in the blueprint (including ones snapped onto other parts)
func _count_placed_parts() -> Dictionary:
	var counts := {}
	_count_parts_under(blueprintNode, counts)
	return counts

func _count_parts_under(node: Node, counts: Dictionary) -> void:
	for child in node.get_children():
		if child.is_queued_for_deletion():
			continue
		var part_name: String = child.get_meta(Game.PART_META, "")
		if part_name != "":
			counts[part_name] = counts.get(part_name, 0) + 1
		_count_parts_under(child, counts)

# Deferred so parts that are mid-removal are already gone when counting
func _queue_part_refresh() -> void:
	if not part_refresh_queued:
		part_refresh_queued = true
		_refresh_part_counts.call_deferred()

func _refresh_part_counts() -> void:
	part_refresh_queued = false
	var counts := _count_placed_parts()
	for item in part_items:
		item.update_availability(counts.get(item.part_name, 0))

# Parts the bot has more of than the current level allows
func _get_over_limit_parts() -> Array[String]:
	var over: Array[String] = []
	if not Game.has_part_limits():
		return over
	var counts := _count_placed_parts()
	for part_name in counts:
		if counts[part_name] > Game.get_part_limit(part_name):
			over.append(part_name)
	return over
func _on_blueprint_child_exiting(child: Node) -> void:
	_queue_part_refresh()
	if child == selected_gear:
		_select_gear(null)
	elif child == selected_wheel:
		_select_wheel(null)

func _on_blueprint_child_entered(child: Node) -> void:
	_queue_part_refresh()
	if child is Gear:
		var selection_handler := _on_gear_selected.bind(child)
		if not child.selected.is_connected(selection_handler):
			child.selected.connect(selection_handler)
	elif child is Wheel:
		var selection_handler := _on_wheel_selected.bind(child)
		if not child.selected.is_connected(selection_handler):
			child.selected.connect(selection_handler)
	for descendant in child.get_children():
		_on_blueprint_child_entered(descendant)

func _on_gear_selected(gear: Gear) -> void:
	if wallToggleBtn.button_pressed or $DeleteOverlay.delete_mode:
		return
	_select_gear(gear)

func _on_wheel_selected(wheel: Wheel) -> void:
	if wallToggleBtn.button_pressed or $DeleteOverlay.delete_mode:
		return
	_select_wheel(wheel)
	wheel_drop_guide.start_wheel_drag(wheel)

func _select_gear(gear: Gear) -> void:
	_select_wheel(null)
	if is_instance_valid(selected_gear):
		selected_gear.get_node("gearDrawing").self_modulate = selected_gear_color
	selected_gear = gear
	if is_instance_valid(selected_gear):
		var drawing: Node2D = selected_gear.get_node("gearDrawing")
		selected_gear_color = drawing.self_modulate
		drawing.self_modulate = Color(1.0, 0.8, 0.2)
	_update_part_controls()

func _select_wheel(wheel: Wheel) -> void:
	_clear_selected_gear()
	if is_instance_valid(selected_wheel):
		selected_wheel.get_node("Sprite2D").self_modulate = selected_wheel_color
	selected_wheel = wheel
	if is_instance_valid(selected_wheel):
		var sprite: Sprite2D = selected_wheel.get_node("Sprite2D")
		selected_wheel_color = sprite.self_modulate
		sprite.self_modulate = Color(1.0, 0.8, 0.2)
	_update_part_controls()

func _clear_selected_gear() -> void:
	if is_instance_valid(selected_gear):
		selected_gear.get_node("gearDrawing").self_modulate = selected_gear_color
	selected_gear = null

# parent of the selected gear if its a piston or quick return else null
func _getCrankPart() -> Node2D:
	if not is_instance_valid(selected_gear):
		return null
	var parent := selected_gear.get_parent()
	if parent is Piston or parent is QuickReturn:
		return parent as Node2D
	return null

func _update_part_controls() -> void:
	var has_gear := is_instance_valid(selected_gear) and selected_gear.data != null
	var has_wheel := is_instance_valid(selected_wheel)
	if part_controls_window == null:
		push_error("PartControlsWindow is missing from EditorSpace.tscn.")
		return
	part_controls_window.visible = has_gear or has_wheel
	teeth_label.visible = has_gear
	teeth_slider.visible = has_gear
	motor_controls.visible = has_gear and selected_gear.data.isMotorized
	wheel_controls.visible = has_wheel
	var crankPart := _getCrankPart() # piston or quick return holding this gear
	var hasCrankPart := has_gear and crankPart != null
	rotation_controls.visible = hasCrankPart
	crank_controls.visible = hasCrankPart
	if hasCrankPart:
		rotation_label.text = "Rotation: %d" % int(crankPart.rotation_degrees)
		rotation_slider.set_value_no_signal(crankPart.rotation_degrees)
		crank_label.text = "Crank: %d px" % int(selected_gear.data.crankDistance)
		crank_slider.max_value = selected_gear.get_node("gearDrawing").radius
		crank_slider.set_value_no_signal(selected_gear.data.crankDistance)
	var isQuickReturn := crankPart is QuickReturn
	pivot_controls.visible = isQuickReturn
	if isQuickReturn:
		pivot_label.text = "Pivot: %d px" % int(crankPart.pivotDistance)
		pivot_slider.set_value_no_signal(crankPart.pivotDistance)
	if has_wheel:
		part_controls_title.text = "Saw" if selected_wheel is Saw else "Wheel"
		wheel_radius_label.text = "Radius: %d px" % int(selected_wheel.radius)
		wheel_radius_slider.set_value_no_signal(selected_wheel.radius)
		return
	if not has_gear:
		return

	part_controls_title.text = (
		"Motorized Gear" if selected_gear.data.isMotorized else "Gear"
	)
	if crankPart is Piston:
		part_controls_title.text = "Piston"
	elif isQuickReturn:
		part_controls_title.text = "Quick Return"
	teeth_label.text = (
		"Teeth: %d" % selected_gear.data.teeth
	)
	teeth_slider.set_value_no_signal(selected_gear.data.teeth)

	reverse_motor_button.disabled = (
		not selected_gear.data.isMotorized
		or is_zero_approx(selected_gear.data.motorSpeed)
	)
	_update_motor_direction_label()

func _update_motor_direction_label() -> void:
	if not is_instance_valid(selected_gear) or selected_gear.data == null or not selected_gear.data.isMotorized:
		return
	if is_zero_approx(selected_gear.data.motorSpeed):
		motor_direction_label.text = "Direction: Stopped"
	elif selected_gear.data.motorSpeed > 0.0:
		motor_direction_label.text = "Direction: Clockwise"
	else:
		motor_direction_label.text = "Direction: Counterclockwise"

func _on_reverse_motor_button_pressed() -> void:
	if not is_instance_valid(selected_gear) or selected_gear.data == null or !blueprintNode.is_ancestor_of(selected_gear) or selected_gear.is_queued_for_deletion():
		_select_gear(null)
		return
	var motor_data: gearData = selected_gear.data.duplicate()
	motor_data.motorReversed = !motor_data.motorReversed
	selected_gear.data = motor_data
	_update_part_controls()

func _on_part_teeth_slider_value_changed(value: float) -> void:
	
	if not is_instance_valid(selected_gear) or selected_gear.data == null:
		return
	
	var oldData : gearData = selected_gear.data
	var newData : gearData = oldData.duplicate()
	
	newData.teeth = int(value) #gonna use in for loop needs to be int
	selected_gear.data = newData
	if newData.teeth <= oldData.teeth: #if we have less teeth than last iteration
		_update_part_controls()
		return
	var drawing = selected_gear.get_node("gearDrawing")
	var bluePrintArea := Rect2(Vector2.ZERO, Vector2($EditingGrid/SubViewportContainer/SubViewport.size))
	
	for toothCount in range(int(value),oldData.teeth, -1):
		newData.teeth = toothCount
		var outer = drawing.radius + drawing.tooth_size.y
		var gearBox := Rect2(selected_gear.global_position - Vector2(outer, outer), Vector2(outer,outer)*2)# a box around the gear we will use for checks that the gear is still in the erditorspace
		if selected_gear.spotIsFree(selected_gear.global_position) and bluePrintArea.encloses(gearBox):
			_update_part_controls()
			return
	selected_gear.data = oldData
	_update_part_controls()
	

func _on_part_controls_close_pressed() -> void:
	_select_gear(null)
	_select_wheel(null)
	
func _on_rotation_slider_value_changed(value: float) -> void:
	var crankPart := _getCrankPart()
	if crankPart != null:
		crankPart.rotation_degrees = value
	_update_part_controls()
	
func _on_wheel_radius_slider_value_changed(value: float) -> void:
	if not is_instance_valid(selected_wheel):
		return
	selected_wheel.radius = value
	_update_part_controls()

func _input(event):
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		if wheel_radius_slider.is_visible_in_tree():
			wheel_radius_slider.value += 1
		if teeth_slider.is_visible_in_tree():
			teeth_slider.value += 1
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		if wheel_radius_slider.is_visible_in_tree():
			wheel_radius_slider.value -= 1
		if teeth_slider.is_visible_in_tree():
			teeth_slider.value -= 1
	
	if $DeleteOverlay.delete_mode and event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		if !$EditingGrid.get_global_rect().has_point(get_global_mouse_position()) and !$HBoxContainer/DeleteModeButton.is_hovered():
			$HBoxContainer/DeleteModeButton.button_pressed = false
		return
	
	if event is InputEventMouseButton and event.button_mask == 2 and event.pressed and not event.is_echo():
		$HBoxContainer/DeleteModeButton.button_pressed = true
		pass
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and not event.pressed:
		$HBoxContainer/DeleteModeButton.button_pressed = false
		pass
	
	if $DeleteOverlay.delete_mode:
		return
	
	if event is InputEventMouse:
		$Brush.position = event.position
	
	#if event is InputEventMouseButton and ((event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT) or (event.pressed)):
	if event is InputEventMouse and event.button_mask == 1:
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
	elif line2Dnode.points.size() >= 3 and _intersection_checker(tempPos) != null:
		
		if _intersection_checker(tempPos) == tempPos:
			_make_chasis_line(line2Dnode.points[0])
			
		else:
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
		$Brush.visible = true
		add_child(blueprintBlockingRect)
		_select_gear(null)
		_select_wheel(null)
		$HBoxContainer/DeleteModeButton.button_pressed = false
		firstWall = true
		line2Dnode.clear_points()
		#$WallsTooltip.visible = true
		wallToggleBtn.text = "Click nodes to place exterior walls for your bot"
		
	if !toggled_on:
		$Brush.visible = false
		remove_child(blueprintBlockingRect)
		wallToggleBtn.text = "Re-Design Chassis"
		if line2Dnode.points.size() <= 2:
			line2Dnode.clear_points()
			wallToggleBtn.text = "Paint a Chassis"
		elif line2Dnode.points[0] != line2Dnode.points[-1]:
			_make_chasis_line(line2Dnode.points[0])
			
		wallToggleBtn.button_pressed = false

		#$WallsTooltip.visible = false
	
	pass # Replace with function body.

#Checks intersections but ignores the most recent line
func _intersection_checker(tempPos):
	
	for x in range(line2Dnode.points.size() - 2):
		var checker = Geometry2D.segment_intersects_segment(line2Dnode.points[0+x], line2Dnode.points[1+x], line2Dnode.points[-1], tempPos)
		if (checker != null) and (checker != line2Dnode.points[-1]) and (line2Dnode.points[0] != checker):
			return checker
			
	return null

func _on_delete_mode_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		_select_gear(null)
		_select_wheel(null)
		$PanelContainer/VBoxContainer/WallButton.button_pressed = false
	$DeleteOverlay.set_delete_mode(toggled_on)

func _pack_up_bot():
	_select_gear(null)
	_select_wheel(null)
	
	#If there is no chassis drawn
	if line2Dnode.points.size() == 0:
		var label = Label.new()
		label.text = "Paint your chassis before you start"
		$VBoxContainer.add_child(label)
		label.add_theme_font_size_override("font_size", 24)
		get_tree().create_timer(2.0).timeout.connect(label.queue_free)
		return false
	
	#Center the lines that were created in the blueprint area to 0,0 so the RigidBody (and mass thereof) is in the center
	var offset: Vector2
	for x in line2Dnode.points:
		offset += x
	offset = offset/line2Dnode.points.size()
	
	var centered_points := PackedVector2Array()
	for x in line2Dnode.points:
		centered_points.append(x - offset)
		
	var totalArea = 0
	for x in range (line2Dnode.points.size()-1):
		var width = line2Dnode.points[x] -  line2Dnode.points[x+1]
		totalArea += absf( ( width.length() *  (offset - (line2Dnode.points[x] + (width/2))).length())/2 )
	
	#Create a temporary RigidBody/model of the player bot (and then at the end will transfer all this to the singleton)
	$HBoxContainer/DeleteModeButton.button_pressed = false
	var playerBotRigid = RigidBody2D.new()
	var CollisionPolygon = CollisionPolygon2D.new()
	CollisionPolygon.polygon = centered_points
	
	playerBotRigid.set_script(preload("res://playerBot/playerBotScript.gd"))
	playerBotRigid.mass = .0001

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
		
		if x is Wheel:
			continue
		
		#This is the check for if it is in the collision polygon
		elif Geometry2D.is_point_in_polygon(x.position - offset, CollisionPolygon.polygon):
				
			x.position -= offset
			x.reparent(playerBotRigid)
			#physics_material_override
			
			if x is Gear:
				playerBotRigid.mass += x.data.teeth * toothWeight
			
				
			for joint in x.find_children("*", "Joint2D", true, false):
				if joint.node_a.is_empty():
					joint.node_a = joint.get_path_to(findMountBody(joint))
			
	##Change up the physics material of the mainChasis
	var physicsMat = PhysicsMaterial.new()
	physicsMat.friction = 0.1
	playerBotRigid.physics_material_override = physicsMat
	
	var cameraNode = Camera2D.new()
	playerBotRigid.add_child(cameraNode)
	cameraNode.zoom -= Vector2(.5, .5)
	
	playerBotRigid.mass += totalArea * weight
	BotHolder.playerBot = playerBotRigid
	
	_draw_Bot()
	return true
	#Launch level
	#get_tree().change_scene_to_file(level_scene)

#You press top right button and now we create the bot and send it over to the selected level (or the sandbox if none)
func _on_launch_pressed() -> void:
	var over_limit := _get_over_limit_parts()
	if not over_limit.is_empty():
		status_label.text = "Incompatible parts for this level: " + ", ".join(over_limit)
		$EditingGrid/DropTarget/AudioStreamPlayer2D.play()
		return
	if not _pack_up_bot():
		status_label.text = "Use the Paint Chassis button in the bottom left"
		return
	if level_scene == "":
		level_scene = "res://levels/sandbox.tscn"
	get_tree().change_scene_to_file(level_scene)

func _on_change_level_pressed() -> void:
	#Keep the bot for the next level. Without walls there is nothing to keep
	if not _pack_up_bot():
		BotHolder.playerBot = null
	get_tree().change_scene_to_file("res://levelSelect/LevelSelect.tscn")

func _on_crank_slider_value_changed(value: float) -> void:
	var crankPart := _getCrankPart()
	if crankPart != null:
		var updatedData: gearData = selected_gear.data.duplicate()
		updatedData.crankDistance = value
		selected_gear.data = updatedData
		crankPart.applyCrank() # quick return also pushes its pivot out if needed
	_update_part_controls()
	
func findMountBody(joint: Joint2D) -> RigidBody2D:
	var ownBody = joint.get_node_or_null(joint.node_b)
	var node = joint.get_parent()
	while node!= null:
		if node is RigidBody2D and node != ownBody: #skip the part the joint is holding (groove joint holding the piston head for example)
			return node
		node = node.get_parent()
	return null

func _on_pivot_slider_value_changed(value: float) -> void:
	var crankPart := _getCrankPart()
	if crankPart is QuickReturn:
		crankPart.pivotDistance = value
		crankPart.applyCrank() # moves the pin and resizes the arm
	_update_part_controls()


func _on_save_enemy_button_pressed() -> void:
	saveEnemy($HBoxContainer/EnemyNameEdit.text)
	
func saveEnemy(enemyName : String) -> void:
	if enemyName.is_empty() or line2Dnode.points.is_empty():
		status_label.text = "Paint a chassis and give it a name first"
		return
	_pack_up_bot()
	
	var enemy: RigidBody2D = BotHolder.playerBot.duplicate()
	enemy.set_script(preload("res://enemyBots/enemyBot.gd"))
	enemy.name = enemyName
	for node in enemy.find_children("*", "", true, false):
		if node is Camera2D:
			node.free() # enemies dont need your camera
			continue
		if node.owner == null:
			node.owner = enemy # only owned nodes get saved
		if node.scene_file_path != "":
			enemy.set_editable_instance(node, true) # keeps joint node a inside wheel scenes
		if node is Gear and node.data != null:
			node.data.resource_local_to_scene = true # each enemy copy gets its own motor data
	for node in enemy.find_children("*", "", true, false):
		for connection in node.get_incoming_connections():
			if connection.flags & CONNECT_PERSIST:
				connection.signal.disconnect(connection.callable) # part scenes remake these when loaded
	var scene := PackedScene.new()
	scene.pack(enemy)
	ResourceSaver.save(scene, "res://enemyBots/" + enemyName + ".tscn")
	enemy.free() # the copy never entered the tree so free it ourselves
	status_label.text = "Saved enemyBots/" + enemyName + ".tscn"
