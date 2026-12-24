class_name FlyGait
extends HoverGait
## Летит на крыльях: сильный взмах вниз поднимает тело, перепонки догоняют кость.

const RATE := 7.5


func pose(motion: MonsterMotion) -> Dictionary:
	var result := super(motion)
	var beat := motion.time * RATE
	var stroke := sin(beat) + 0.35 * sin(beat * 2.0)
	var late := sin(beat - 0.9)
	result["wing_l"] = Vector3(0, 0.25 * cos(beat), 0.6 * stroke - 0.1)
	result["wing_r"] = Vector3(0, -0.25 * cos(beat), -0.6 * stroke + 0.1)
	result["wing2_l"] = Vector3(0, 0.2 * late, 0.55 * late)
	result["wing2_r"] = Vector3(0, -0.2 * late, -0.55 * late)
	result["chest"] = Vector3(0.05 * stroke - 0.1 * motion.move, 0, 0)
	result["head"] = Vector3(0.25 * motion.move, 0, 0)
	return result


func lift(motion: MonsterMotion) -> float:
	return 0.2 + cos(motion.time * RATE) * 0.07
