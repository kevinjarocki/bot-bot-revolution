extends Node
# Tracks the selected level and how many of each part the player may use in it.

# Part keys (also the names shown in the parts menu)
const GEAR := "Gear"
const STARTER_REV_CORE := "Starter Rev Core"
const REFINED_REV_CORE := "Refined Rev Core"
const PRECISE_REV_CORE := "Precise Rev Core"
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

const LEVELS := {
	1: {"name": "Level 1 - Move", "scene": "res://levels/level1.tscn", "parts": LEVEL_1_PARTS},
	2: {"name": "Level 2 - Climb", "scene": "res://levels/level2.tscn", "parts": LEVEL_2_PARTS},
	3: {"name": "Level 3 - Race", "scene": "res://levels/Level3Hill.tscn", "parts": LEVEL_3_PARTS},
	4: {"name": "Level 4 - Steer", "scene": "res://levels/ObstacleCourse.tscn", "parts": LEVEL_4_PARTS},
	5: {"name": "Level 5 - Destroy", "scene": "res://levels/crateLvl.tscn", "parts": LEVEL_5_PARTS},
	6: {"name": "Level 6 - Battle", "scene": "res://levels/level4Attack.tscn", "parts": LEVEL_6_PARTS},
	7: {"name": "Level 7 - Hunt", "scene": "res://levels/level5.tscn", "parts": LEVEL_7_PARTS},
	8: {"name": "Level 8 - Leap", "scene": "res://levels/BigJump.tscn", "parts": LEVEL_8_PARTS},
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
