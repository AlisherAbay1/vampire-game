class_name HoundGait
extends MonsterGait
## Четвероногий: медленно рысит, быстро идёт галопом. Передние лапы заданы костями рук.

const KNEEL_HOUND := {
	"thigh_l": Vector3(1.0, 0, -0.2),
	"thigh_r": Vector3(1.0, 0, 0.2),
	"shin_l": Vector3(-1.9, 0, 0),
	"shin_r": Vector3(-1.9, 0, 0),
	"foot_l": Vector3(1.0, 0, 0),
	"foot_r": Vector3(1.0, 0, 0),
	"arm_l": Vector3(0.9, 0, -0.1),
	"arm_r": Vector3(0.9, 0, 0.1),
	"fore_l": Vector3(-1.7, 0, 0),
	"fore_r": Vector3(-1.7, 0, 0),
	"hand_l": Vector3(0.8, 0, 0),
	"hand_r": Vector3(0.8, 0, 0),
	"neck": Vector3(-0.45, 0, 0),
	"head": Vector3(-0.1, 0, 0),
}


func pose(motion: MonsterMotion) -> Dictionary:
	# Галоп: задние толкают вместе, передние догоняют. Рысь: по диагонали.
	var gallop := smoothstep(0.6, 1.0, motion.move)
	var beat := motion.walk * 0.9
	var result := {
		"spine": Vector3(sin(beat) * 0.22 * gallop, 0, 0),
		"chest": Vector3(-sin(beat) * 0.18 * gallop, 0, 0),
		"neck": Vector3(-0.1 - 0.12 * motion.move + sin(beat + 0.5) * 0.12 * gallop, 0, 0),
		"head": Vector3(0.12, sin(motion.time * 0.9) * 0.1, 0),
		"tail": Vector3(0.3 * motion.move, sin(motion.time * 5.0) * 0.35, 0),
		"tail2": Vector3(0, sin(motion.time * 5.0 - 0.9) * 0.4, 0),
	}
	_leg(result, "thigh_l", "shin_l", "foot_l", beat, motion.move)
	_leg(result, "thigh_r", "shin_r", "foot_r", beat + lerpf(PI, 0.35, gallop), motion.move)
	_leg(result, "arm_l", "fore_l", "hand_l", beat + PI + 0.5 * gallop, motion.move)
	_leg(result, "arm_r", "fore_r", "hand_r", beat + lerpf(0.0, PI + 0.9, gallop), motion.move)
	return result


func lift(motion: MonsterMotion) -> float:
	return (
		absf(sin(motion.walk * 0.9)) * 0.1 * motion.move + sin(motion.time * 2.4) * 0.008
	)


func kneel_pose() -> Dictionary:
	return KNEEL_HOUND


func kneel_depth() -> float:
	return 0.28


func _leg(
	result: Dictionary, upper: String, lower: String, paw: String, phase: float, move: float
) -> void:
	var swing := sin(phase) * 0.8 * move
	var raised := maxf(cos(phase), 0.0) * move
	result[upper] = Vector3(swing + raised * 0.25, 0, 0)
	result[lower] = Vector3(-raised * 1.3, 0, 0)
	result[paw] = Vector3(raised * 0.7 - swing * 0.3, 0, 0)


func steps_into_blows() -> bool:
	return false
