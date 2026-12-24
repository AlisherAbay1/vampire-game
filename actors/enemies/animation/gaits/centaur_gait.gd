class_name CentaurGait
extends HoundGait
## Торс на лошадином теле. Передние ноги отдельные: fleg, fshin, fhoof, а руки держат оружие.


func pose(motion: MonsterMotion) -> Dictionary:
	var result := _upper_body(motion)
	var gallop := smoothstep(0.6, 1.0, motion.move)
	var beat := motion.walk * 0.9
	_leg(result, "thigh_l", "shin_l", "foot_l", beat, motion.move)
	_leg(result, "thigh_r", "shin_r", "foot_r", beat + lerpf(PI, 0.35, gallop), motion.move)
	_leg(result, "fleg_l", "fshin_l", "fhoof_l", beat + PI + 0.5 * gallop, motion.move)
	_leg(result, "fleg_r", "fshin_r", "fhoof_r", beat + lerpf(0.0, PI + 0.9, gallop), motion.move)
	result["hips"] = Vector3(sin(beat) * 0.1 * gallop, 0, 0)
	result["tail"] = Vector3(0.4 * motion.move, sin(motion.time * 3.0) * 0.3, 0)
	return result


func kneel_pose() -> Dictionary:
	var result := KNEEL.duplicate()
	for side: String in ["_l", "_r"]:
		result["thigh" + side] = Vector3(1.0, 0, 0)
		result["shin" + side] = Vector3(-1.9, 0, 0)
		result["fleg" + side] = Vector3(1.2, 0, 0)
		result["fshin" + side] = Vector3(-2.0, 0, 0)
	return result


func kneel_depth() -> float:
	return 0.3
