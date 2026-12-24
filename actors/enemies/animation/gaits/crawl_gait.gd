class_name CrawlGait
extends MonsterGait
## Восемь паучьих ног: соседние шагают в противофазе.


func pose(motion: MonsterMotion) -> Dictionary:
	return _step(_upper_body(motion), motion, 0.0)


func kneel_pose() -> Dictionary:
	return _step(KNEEL.duplicate(), MonsterMotion.new(), 0.5)


func kneel_depth() -> float:
	return 0.3


func _step(result: Dictionary, motion: MonsterMotion, bend: float) -> Dictionary:
	for i in 4:
		for side: String in ["_l", "_r"]:
			var mirror := -1.0 if side == "_l" else 1.0
			var phase := (
				motion.walk * 1.6 + (PI if (i % 2 == 0) == (side == "_l") else 0.0) + i * 0.3
			)
			var raised := maxf(sin(phase), 0.0) * 0.4 * motion.move
			raised += sin(motion.time * 1.5 + i) * 0.03
			result["leg%d%s" % [i, side]] = Vector3(
				0, cos(phase) * 0.34 * motion.move, mirror * (raised + bend)
			)
			result["knee%d%s" % [i, side]] = Vector3(0, 0, mirror * (raised * 0.4 - bend * 0.6))
	return result


func steps_into_blows() -> bool:
	return false
