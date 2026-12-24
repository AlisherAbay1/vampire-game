class_name SlitherGait
extends MonsterGait
## Змеиное тело: волна бежит от торса к кончику хвоста по костям seg0..seg7.

const SEGMENTS := 8


func pose(motion: MonsterMotion) -> Dictionary:
	var result := _upper_body(motion)
	var width := 0.14 + 0.24 * minf(motion.move, 1.0)
	var beat := motion.time * 1.3 + motion.walk * 1.1
	for i in SEGMENTS:
		result["seg%d" % i] = Vector3(0, sin(beat - i * 0.95) * width, 0)
	result["hips"] = Vector3(0, -sin(beat + 0.6) * width * 0.5, 0)
	return result


func lift(motion: MonsterMotion) -> float:
	return sin(motion.time * 1.7) * 0.012


func kneel_pose() -> Dictionary:
	return {
		"spine": Vector3(-0.6, 0, 0),
		"chest": Vector3(-0.5, 0, 0),
		"head": Vector3(-0.35, 0, 0),
		"arm_l": Vector3(0.9, 0, 0),
		"arm_r": Vector3(0.9, 0, 0),
	}


func kneel_depth() -> float:
	return 0.0


func steps_into_blows() -> bool:
	return false
