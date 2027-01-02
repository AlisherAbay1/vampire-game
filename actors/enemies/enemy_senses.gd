class_name EnemySenses
extends Node
## Что враг знает о жертве: где она, видна ли, и какой атакой её достать.

## Раз в столько секунд враг проверяет лучом, не закрыта ли жертва стеной.
const GLANCE_TIME := 0.1
## Дальше этого, секунд, путь жертвы не угадать.
const LONGEST_GUESS := 1.1
## Только что показанный приём враг повторяет реже: драка разнообразнее.
const STALE := 0.4

static var _dice := RandomNumberGenerator.new()

## Сколько ещё перезаряжается каждая из редких атак.
var _spent: Dictionary[EnemyAttack, float] = {}

var _last: EnemyAttack
var _glance_again := 0
var _sees := false
var _glanced_at: Actor

@onready var _body: Enemy = owner


func _ready() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	for attack: EnemyAttack in _spent.keys():
		_spent[attack] -= delta
		if _spent[attack] <= 0.0:
			_spent.erase(attack)
	set_physics_process(not _spent.is_empty())


## Редкая атака уходит на перезарядку.
func spend(attack: EnemyAttack) -> void:
	if attack.recharge > 0.0:
		_spent[attack] = attack.recharge
		set_physics_process(true)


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


## На сколько жертва сместится за столько секунд, если враг верно угадал. Глупый и не гадает.
func target_shift(seconds: float) -> Vector3:
	return _body.tactics.foresight() * minf(seconds, LONGEST_GUESS)


## Спрашивают на каждую дальнюю атаку, поэтому ответ недолго помнится.
func sees_target() -> bool:
	var now := Engine.get_physics_frames()
	if now >= _glance_again or not is_same(_glanced_at, _body.target):
		_glance_again = now + int(GLANCE_TIME * Engine.physics_ticks_per_second)
		_glanced_at = _body.target
		var from := _body.global_position + Vector3.UP * minf(_body.data.height * 0.75, 2.2)
		_sees = Targeting.is_clear(_body.get_world_3d(), from, target_point())
	return _sees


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
	var is_ready := _body.attack_cooldown <= 0.0
	for attack in _body.data.attacks:
		# Дальние приёмы с минимальной дистанцией не повод стоять и ждать перезарядки.
		if (is_ready or attack.min_distance <= 0.0) and _can_use(attack, distance):
			return true
	return false


## Случайная из подходящих атак с учётом их веса.
func pick_attack(distance: float) -> EnemyAttack:
	var fitting := _body.data.attacks.filter(_can_use.bind(distance))
	var weights := PackedFloat32Array()
	for attack: EnemyAttack in fitting:
		weights.append(attack.weight * (STALE if attack == _last else 1.0))
	_last = fitting[_dice.rand_weighted(weights)]
	return _last


## Луч зрения дорогой, поэтому он проверяется последним.
func _can_use(attack: EnemyAttack, distance: float) -> bool:
	if not attack.fits(distance) or attack in _spent or not attack.is_wanted(_body):
		return false
	if _body.allegiance.fights_monsters() and not attack.suits_thralls():
		return false
	return not attack.needs_sight() or sees_target()
