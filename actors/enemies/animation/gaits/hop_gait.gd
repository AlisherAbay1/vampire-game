class_name HopGait
extends MonsterGait
## Слизень прыгает и сплющивается, приземляясь.


func pose(motion: MonsterMotion) -> Dictionary:
	return _upper_body(motion)


func lift(motion: MonsterMotion) -> float:
	return absf(sin(motion.walk)) * motion.move * 0.45


func body_scale(motion: MonsterMotion) -> Vector3:
	var squash := (0.5 - absf(sin(motion.walk))) * 0.45 * motion.move
	squash += sin(motion.time * 3.0) * 0.05
	return Vector3(1.0 + squash * 0.5, 1.0 - squash, 1.0 + squash * 0.5)


func kneel_depth() -> float:
	return 0.0


func steps_into_blows() -> bool:
	return false
