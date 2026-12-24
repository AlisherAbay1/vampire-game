class_name MonsterGait
extends RefCounted
## Походка существа. Потомки меняют ноги, посадку и то, как тело падает на колени.

const KNEEL := {
	"thigh_r": Vector3(1.45, 0, 0),
	"shin_r": Vector3(-1.5, 0, 0),
	"thigh_l": Vector3(-0.1, 0, 0),
	"shin_l": Vector3(-1.5, 0, 0),
	"spine": Vector3(-0.3, 0, 0),
	"chest": Vector3(-0.3, 0, 0),
	"head": Vector3(-0.35, 0, 0),
	"arm_l": Vector3(0.7, 0, 0),
	"arm_r": Vector3(0.7, 0, 0),
	"fore_l": Vector3(0.2, 0, 0),
	"fore_r": Vector3(0.2, 0, 0),
}


static func create(kind: EnemyData.Gait) -> MonsterGait:
	match kind:
		EnemyData.Gait.HOVER:
			return HoverGait.new()
		EnemyData.Gait.CRAWL:
			return CrawlGait.new()
		EnemyData.Gait.HOP:
			return HopGait.new()
		EnemyData.Gait.HOUND:
			return HoundGait.new()
		EnemyData.Gait.FLY:
			return FlyGait.new()
		EnemyData.Gait.SLITHER:
			return SlitherGait.new()
		EnemyData.Gait.CENTAUR:
			return CentaurGait.new()
	return MonsterGait.new()


## Повороты костей без атаки.
func pose(motion: MonsterMotion) -> Dictionary:
	var result := _upper_body(motion)
	result.merge(_legs(motion), true)
	if motion.climbing:
		result.merge(_climb(motion), true)
	elif not motion.grounded:
		result.merge(_airborne(motion), true)
	return result


## Подъём тела над обычным положением, в долях роста.
func lift(motion: MonsterMotion) -> float:
	return absf(cos(motion.walk)) * 0.055 * motion.move - 0.02 * motion.move


func body_scale(_motion: MonsterMotion) -> Vector3:
	return Vector3.ONE


func kneel_pose() -> Dictionary:
	return KNEEL


func kneel_depth() -> float:
	return 0.43


## Переставляет ли ноги во время удара.
func steps_into_blows() -> bool:
	return true


func _legs(motion: MonsterMotion) -> Dictionary:
	var move := motion.move
	var swing := sin(motion.walk) * 0.75 * move
	var cycle := cos(motion.walk)
	return {
		"thigh_l": Vector3(swing + 0.1 * move, 0, -0.04),
		"thigh_r": Vector3(-swing + 0.1 * move, 0, 0.04),
		"shin_l": Vector3(-maxf(cycle, 0.0) * 1.25 * move - 0.08, 0, 0),
		"shin_r": Vector3(-maxf(-cycle, 0.0) * 1.25 * move - 0.08, 0, 0),
		"foot_l": Vector3(maxf(-cycle, 0.0) * 0.35 * move, 0, 0),
		"foot_r": Vector3(maxf(cycle, 0.0) * 0.35 * move, 0, 0),
	}


## Стойка: руки наготове, тело дышит и качается в такт шагам.
func _upper_body(motion: MonsterMotion) -> Dictionary:
	var time := motion.time
	var move := motion.move
	var stride := sin(motion.walk)
	var late := sin(motion.walk - 0.6)
	var breath := sin(time * 2.0) * 0.035
	var flap := sin(time * 3.2)
	var ready := 0.35 * (1.0 - minf(move, 1.0))
	return {
		"arm_l": Vector3(-stride * 0.7 * move + ready + breath, 0, -0.16),
		"arm_r": Vector3(stride * 0.7 * move + ready + breath, 0, 0.16),
		"fore_l": Vector3(0.55 + ready + 0.3 * move - late * 0.25 * move, 0, 0),
		"fore_r": Vector3(0.55 + ready + 0.3 * move + late * 0.25 * move, 0, 0),
		"arm2_l": Vector3(sin(time * 2.3) * 0.15, sin(time * 1.7) * 0.2, 0),
		"arm2_r": Vector3(sin(time * 2.3 + 1.0) * 0.15, -sin(time * 1.7) * 0.2, 0),
		"spine": Vector3(-0.12 * move, stride * 0.12 * move, stride * 0.05 * move),
		"chest": Vector3(breath - 0.05, -stride * 0.22 * move, -stride * 0.03 * move),
		"head": Vector3(0.12 * move - breath, sin(time * 0.9) * 0.06, 0),
		"wing_l": Vector3(0, 0.25 * flap, 0.16 * flap),
		"wing_r": Vector3(0, -0.25 * flap, -0.16 * flap),
		"wing2_l": Vector3(0, 0.3 * sin(time * 3.2 - 0.8), 0),
		"wing2_r": Vector3(0, -0.3 * sin(time * 3.2 - 0.8), 0),
		"cape": Vector3(-0.35 * move - 0.05 + sin(time * 2.6) * 0.05, 0, late * 0.08 * move),
		"cape2": Vector3(-0.3 * move + sin(time * 2.6 - 0.9) * 0.1, 0, 0),
		"tail": Vector3(0, sin(time * 1.6) * 0.3 - late * 0.2 * move, 0),
		"tail2": Vector3(sin(time * 1.2) * 0.15, sin(time * 1.6 - 0.8) * 0.4, 0),
	}


## По стене карабкаются всеми четырьмя.
func _climb(motion: MonsterMotion) -> Dictionary:
	var reach := sin(motion.time * 9.0)
	return {
		"arm_l": Vector3(2.4 + reach * 0.5, 0, -0.25),
		"arm_r": Vector3(2.4 - reach * 0.5, 0, 0.25),
		"fore_l": Vector3(0.5 - reach * 0.4, 0, 0),
		"fore_r": Vector3(0.5 + reach * 0.4, 0, 0),
		"thigh_l": Vector3(1.1 - reach * 0.6, 0, -0.4),
		"thigh_r": Vector3(1.1 + reach * 0.6, 0, 0.4),
		"shin_l": Vector3(-1.5 + reach * 0.4, 0, 0),
		"shin_r": Vector3(-1.5 - reach * 0.4, 0, 0),
		"spine": Vector3(0, 0, reach * 0.15),
		"head": Vector3(0.5, 0, 0),
	}


func _airborne(motion: MonsterMotion) -> Dictionary:
	var flail := sin(motion.time * 12.0) * 0.2
	return {
		"arm_l": Vector3(1.5 + flail, 0, -1.0),
		"arm_r": Vector3(1.5 - flail, 0, 1.0),
		"thigh_l": Vector3(1.0, 0, -0.1),
		"thigh_r": Vector3(0.35, 0, 0.1),
		"shin_l": Vector3(-1.4, 0, 0),
		"shin_r": Vector3(-1.0, 0, 0),
		"spine": Vector3(-0.25, 0, 0),
	}
