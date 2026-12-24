class_name MonsterStrike
extends RefCounted
## Удар поверх походки: замах, выпад и проводка по позам из AttackMove.

const RECOVER := 0.45

var _move: AttackMove
## Позы замаха, удара и проводки выбранного варианта.
var _stages: Array[Dictionary] = []
var _time := 0.0
var _windup := 0.5


func start(kind: StringName, windup: float) -> void:
	_move = AttackMove.named(kind)
	_stages = _move.pick()
	_time = 0.0
	_windup = windup


func stop() -> void:
	_stages = []


## Подмешивает удар в позу. steps: стоит ли существо на ногах, которыми можно шагнуть.
func blend(pose: Dictionary, delta: float, steps: bool) -> void:
	if _stages.is_empty():
		return
	_time += delta
	if _time > _windup + RECOVER:
		stop()
		return
	var strike := _strike_share()
	var follow := smoothstep(_windup + 0.04, _windup + 0.24, _time)
	var weight := _raise_share() * _release_share()
	# В конце замаха тело чуть дрожит от напряжения.
	var tremble := sin(_time * 55.0) * 0.02 * _raise_share() * (1.0 - strike)
	var bones := {}
	for stage in _stages:
		bones.merge(stage)
	for bone: String in bones:
		var base: Vector3 = pose.get(bone, Vector3.ZERO)
		var from: Vector3 = _stages[0].get(bone, base)
		var to: Vector3 = _stages[1].get(bone, base)
		var after: Vector3 = _stages[2].get(bone, to)
		var wanted := from.lerp(to, strike).lerp(after, follow) + Vector3.ONE * tremble
		pose[bone] = base.lerp(wanted, weight)
	if steps:
		var legs := _move.legs()
		for bone: String in legs:
			pose[bone] = pose.get(bone, Vector3.ZERO).lerp(legs[bone], strike * weight)


## Тело подаётся назад в замахе и вперёд в ударе. Доля роста.
func lunge() -> float:
	if _stages.is_empty():
		return 0.0
	return _move.lunge * (_strike_share() * 1.4 - 0.4 * _raise_share()) * _release_share()


func _raise_share() -> float:
	return smoothstep(0.0, _windup * 0.7, _time)


func _strike_share() -> float:
	return smoothstep(_windup - 0.05, _windup + 0.06, _time)


func _release_share() -> float:
	return 1.0 - smoothstep(_windup + 0.22, _windup + RECOVER, _time)
