extends Node
# Tracks the selected level and how many of each part the player may use in it.

# Part keys (also the names shown in the parts menu)
const GEAR := "Gear"
const STARTER_REV_CORE := "Starter Motor"
const REFINED_REV_CORE := "Intermediate Motor"
const PRECISE_REV_CORE := "Advanced Motor"
const WHEEL := "Wheel"
const SAW := "Saw"
const PISTON := "Piston"
const QUICK_RETURN := "Quick Return"

const ALL_PARTS: Array[String] = [GEAR, STARTER_REV_CORE, REFINED_REV_CORE, PRECISE_REV_CORE, WHEEL, SAW, PISTON, QUICK_RETURN]
# these are hidden from the parts menu instead of greyed out when a level gives none
const HIDDEN_WHEN_UNAVAILABLE: Array[String] = [REFINED_REV_CORE, PRECISE_REV_CORE]

# metadata key put on every part dropped in the blueprint so it can be counted
const PART_META := &"part_name"

# Per-level part allowances. Any part left out is not allowed (0).
const LEVEL_1_PARTS := {
	STARTER_REV_CORE: 1,
	GEAR: 6,
	WHEEL: 6,
}
const LEVEL_2_PARTS := {
	STARTER_REV_CORE: 1,
	GEAR: 6,
	WHEEL: 6,
}
const LEVEL_3_PARTS := {
	STARTER_REV_CORE: 1,
	GEAR: 6,
	WHEEL: 6,
}
const LEVEL_4_PARTS := {
	REFINED_REV_CORE: 4,
	GEAR: 8,
	WHEEL: 4,
	PISTON: 0,
	QUICK_RETURN: 0,
}
const LEVEL_5_PARTS := {
	STARTER_REV_CORE: 2,
	REFINED_REV_CORE: 2,
	PRECISE_REV_CORE: 1,
	GEAR: 8,
	WHEEL: 4,
	SAW: 1,
	PISTON: 2,
	QUICK_RETURN: 2,
}
const LEVEL_6_PARTS := {
	STARTER_REV_CORE: 1,
	REFINED_REV_CORE: 1,
	PRECISE_REV_CORE: 2,
	GEAR: 8,
	WHEEL: 4,
	SAW: 2,
	PISTON: 2,
	QUICK_RETURN: 2,
}

const LEVEL_7_PARTS := {
	STARTER_REV_CORE: 1,
	REFINED_REV_CORE: 1,
	PRECISE_REV_CORE: 1,
	GEAR: 8,
	WHEEL: 4,
	SAW: 2,
	QUICK_RETURN: 2,
}

const LEVEL_8_PARTS := {
	STARTER_REV_CORE: 0,
	REFINED_REV_CORE: 0,
	PRECISE_REV_CORE: 3,
	GEAR: 8,
	WHEEL: 4,
	SAW: 0,
	PISTON: 1,
	QUICK_RETURN: 1,
}

const LEVEL_9_PARTS := {
	STARTER_REV_CORE: 0,
	REFINED_REV_CORE: 0,
	PRECISE_REV_CORE: 3,
	GEAR: 4,
	WHEEL: 0,
	SAW: 0,
	PISTON: 0,
	QUICK_RETURN: 4,
}

const PARTS_99 := {
	STARTER_REV_CORE: 99,
	REFINED_REV_CORE: 99,
	PRECISE_REV_CORE: 99,
	GEAR: 99,
	WHEEL: 99,
	SAW: 99,
	PISTON: 99,
	QUICK_RETURN: 99,
}
  
const LEVEL_10_PARTS := {
	STARTER_REV_CORE: 0,
	REFINED_REV_CORE: 0,
	PRECISE_REV_CORE: 3,
	GEAR: 4,
	WHEEL: 2,
	SAW: 0,
	PISTON: 0,
	QUICK_RETURN: 4,
}

const LEVELS := {
	1: {"name": "Level 1 - Move", "scene": "res://levels/level1.tscn", "parts": LEVEL_1_PARTS, "help": "Drag a motor from the left into the blueprint, the motor can accept a wheel; or drag in some more gears to mesh with the motor. Drag wheels onto gears and then enclose at least the axle of every gear in a chassis body by painting it's outer walls."},
	2: {"name": "Level 2 - Climb", "scene": "res://levels/level2.tscn", "parts": LEVEL_2_PARTS, "help": "A small motor is slow but powerful; a large motor is fast but weak. Try changing the teeth counts."},
	3: {"name": "Level 3 - Race", "scene": "res://levels/Level3Hill.tscn", "parts": LEVEL_3_PARTS, "help": ""},
	4: {"name": "Level 4 - Steer", "scene": "res://levels/ObstacleCourse.tscn", "parts": LEVEL_4_PARTS, "help": "In case you missed it, in game motors can be activated and deactivated in the top left of the screen. Try flipping the direction of one motor."},
	5: {"name": "Level 5 - Destroy", "scene": "res://levels/crateLvl.tscn", "parts": LEVEL_5_PARTS, "help": ""},
	6: {"name": "Level 6 - Battle", "scene": "res://levels/level4Attack.tscn", "parts": LEVEL_6_PARTS, "help": ""},
	7: {"name": "Level 7 - Hunt", "scene": "res://levels/level5.tscn", "parts": LEVEL_7_PARTS, "help": ""},
	8: {"name": "Level 8 - Leap", "scene": "res://levels/BigJump.tscn", "parts": LEVEL_8_PARTS, "help": ""},
	9: {"name": "Level 9 - Hop Along", "scene": "res://levels/HopAlong.tscn", "parts": LEVEL_9_PARTS, "help": "Use pistons and quick returns to move the chasis to the finish line."},
	10: {"name": "Level 10 - Whack Attack", "scene": "res://levels/WhackAttack.tscn", "parts": LEVEL_10_PARTS, "help": "Break the boxes using any tools provided, like whack-a-mole!"},
  12: {"name": "Bonus Levels - SkiJump", "scene": "res://levels/SkiJump.tscn", "parts": PARTS_99, "help": ""},
	13: {"name": "Bonus Levels - Hammertime", "scene": "res://levels/HammerScene.tscn", "parts": PARTS_99, "help": ""},
	14: {"name": "Bonus Levels - Trash Talk", "scene": "res://levels/BoxerScene.tscn", "parts": PARTS_99, "help": ""},
}

# Part name -> number of that part available in the current level.
# Empty when no level is selected (sandbox), which means unlimited parts.
var parts: Dictionary[String, int] = {}

func select_level(level: int) -> void:
	BotHolder.currentLevel = level
	parts.clear()
	var allowance: Dictionary = LEVELS[level]["parts"]
	for part in ALL_PARTS:
		parts[part] = allowance.get(part, 0)


func clear_level() -> void:
	BotHolder.currentLevel = null
	parts.clear()


func has_part_limits() -> bool:
	return not parts.is_empty()


# -1 means unlimited
func get_part_limit(part: String) -> int:
	if not has_part_limits():
		return -1
	return parts.get(part, 0)


func get_level_scene(level) -> String:
	if LEVELS.has(level):
		return LEVELS[level]["scene"]
	return ""
