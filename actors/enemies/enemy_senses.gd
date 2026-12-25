class_name EnemySenses
extends Node
## Что враг знает о жертве: где она, видна ли, и какой атакой её достать.

static var _dice := RandomNumberGenerator.new()

## Сколько ещё перезаряжается каждая из редких атак.
var _spent: Dictionary[EnemyAttack, float] = {}

@onready var _body: Enemy = owner


func _physics_process(delta: float) -> void:
	for attack: EnemyAttack in _spent.keys():
		_spent[attack] -= delta
		if _spent[attack] <= 0.0:
			_spent.erase(attack)


## Редкая атака уходит на перезарядку.
func spend(attack: EnemyAttack) -> void:
	if attack.recharge > 0.0:
		_spent[attack] = attack.recharge


func to_target() -> Vector3:
	var to := _body.target.global_position - _body.global_position
	to.y = 0.0
	return to


## Расстояние до жертвы с учётом высоты: до стоящего на крыше так просто не дотянуться.
func target_distance() -> float:
	var foot := _body.global_position.y
	var rise := _body.target.global_position.y
	var gap := rise - clampf(rise, foot - 1.0, foot + _body.data.height * 0.8)
	return Vector2(maxf(to_target().length() - _body.target.girth(), 0.0), gap).length()


## Куда целиться: в грудь жертве.
func target_point() -> Vector3:
	return _body.target.center()


func sees_target() -> bool:
	var from := _body.global_position + Vector3.UP * minf(_body.data.height * 0.75, 2.2)
	return Targeting.is_clear(_body.get_world_3d(), from, target_point())


## Куда повернуть голову, чтобы смотреть на жертву.
func gaze() -> Vector2:
	if not _body.is_alive():
		return Vector2.ZERO
	var to := _body.model.global_basis.inverse() * (target_point() - _body.center())
	if to.z > 0.0:
		return Vector2.ZERO
	var pitch := atan2(to.y, Vector2(to.x, to.z).length())
	return Vector2(clampf(atan2(-to.x, -to.z), -1.1, 1.1), clampf(pitch, -0.7, 0.7))


func in_attack_range(distance: float) -> bool:
	return _body.data.attacks.any(
		func(attack: EnemyAttack) -> bool:
			# Дальние приёмы с минимальной дистанцией не повод стоять и ждать перезарядки.
			var ready := _body.attack_cooldown <= 0.0 or attack.min_distance <= 0.0
			return ready and _can_use(attack, distance)
	)


## Случайная из подходящих атак с учётом их веса.
func pick_attack(distance: float) -> EnemyAttack:
	var fitting := _body.data.attacks.filter(_can_use.bind(distance))
	var weights := PackedFloat32Array()
	for attack: EnemyAttack in fitting:
		weights.append(attack.weight)
	return fitting[_dice.rand_weighted(weights)]


## Луч зрения дорогой, поэтому он проверяется последним.
func _can_use(attack: EnemyAttack, distance: float) -> bool:
	if _body.allegiance.fights_monsters() and not attack.suits_thralls():
		return false
	if attack in _spent or not attack.fits(distance) or not attack.is_wanted(_body):
		return false
	return not attack.needs_sight() or sees_target()
