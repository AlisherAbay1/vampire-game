class_name HoverGait
extends MonsterGait
## Парит над землёй: ноги висят, тело плывёт вперёд наклонившись.


func pose(motion: MonsterMotion) -> Dictionary:
	var result := _upper_body(motion)
	var drift := sin(motion.time * 1.8)
	result.merge(_legs(motion), true)
	result["spine"] = Vector3(-0.3 * motion.move, drift * 0.05, 0)
	result["arm_l"] = Vector3(0.3 - 0.5 * motion.move + drift * 0.08, 0, -0.35)
	result["arm_r"] = Vector3(0.3 - 0.5 * motion.move - drift * 0.08, 0, 0.35)
	return result


func lift(motion: MonsterMotion) -> float:
	return 0.25 + sin(motion.time * 1.8) * 0.12


func _legs(motion: MonsterMotion) -> Dictionary:
	var drift := sin(motion.time * 1.4) * 0.08
	return {
		"thigh_l": Vector3(0.12 - 0.45 * motion.move + drift, 0, 0),
		"thigh_r": Vector3(-0.1 - 0.45 * motion.move - drift, 0, 0),
		"shin_l": Vector3(-0.45, 0, 0),
		"shin_r": Vector3(-0.25, 0, 0),
		"foot_l": Vector3(-0.5, 0, 0),
		"foot_r": Vector3(-0.5, 0, 0),
	}


func steps_into_blows() -> bool:
	return false
