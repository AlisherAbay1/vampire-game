class_name Absorber
extends Node
## Поглощение ослабленных врагов: лечит и отдаёт их способности.

signal started
## Сколько здоровья на самом деле прибавилось.
signal fed(amount: float)

## Как далеко стоят те, кого общая чаша выпивает вместе с жертвой.
const COMMUNION_REACH := 9.0

@export var reach := 4.0
@export var duration := 0.8

var _victim: Enemy = null
## Кого вампир пьёт заодно.
var _companions: Array[Enemy] = []
var _time_left := 0.0

@onready var _player: Player = owner


func is_absorbing() -> bool:
	return _victim != null


## Ближайший ослабленный враг.
func find_target() -> Enemy:
	var best: Enemy = null
	var best_gap := reach
	for enemy in Targeting.in_radius(get_tree(), _player.global_position, reach):
		var gap := enemy.gap_to(_player.global_position)
		if enemy.can_be_absorbed() and gap <= best_gap:
			best = enemy
			best_gap = gap
	return best


func start() -> void:
	var target := find_target()
	if target == null or is_absorbing():
		return
	_victim = target
	_time_left = duration
	_companions = _find_companions(target)
	for enemy: Enemy in [target] + _companions:
		enemy.start_absorption()
		SpellFx.drain(_player.get_parent(), enemy.center(), _player, enemy.data.color, duration)
	started.emit()


func update(delta: float) -> void:
	if not is_instance_valid(_victim):
		_victim = null
		return
	# Взгляд сам поворачивается к жертве.
	var to := _victim.global_position - _player.global_position
	_player.rotation.y = lerp_angle(_player.rotation.y, atan2(-to.x, -to.z), delta * 6.0)
	_time_left -= delta
	if _time_left <= 0.0:
		_finish()


## Ближайшие ослабленные вокруг жертвы. Боссов пьют только по одному.
func _find_companions(target: Enemy) -> Array[Enemy]:
	var found: Array[Enemy] = []
	var room := int(Profile.bonus(UpgradeData.Effect.COMMUNION))
	if room > 0:
		found = Targeting.in_radius(get_tree(), target.global_position, COMMUNION_REACH).filter(
			func(enemy: Enemy) -> bool:
				return enemy != target and enemy is not Boss and enemy.can_be_absorbed()
		)
	return found.slice(0, room)


func _finish() -> void:
	var victims: Array[Enemy] = [_victim]
	victims.append_array(_companions)
	_victim = null
	_companions = []
	for victim in victims:
		if is_instance_valid(victim):
			_consume(victim)


func _consume(victim: Enemy) -> void:
	var data := victim.data
	var nourishment := victim.nourishment()
	var gift := victim.gift(_player.abilities)
	var levels := victim.gift_levels()
	victim.finish_absorption()
	if data.bonus_health > 0.0:
		_player.health.raise_maximum(data.bonus_health)
		EventBus.notice.emit("+%d к запасу здоровья" % int(data.bonus_health), data.color)
	_drink(nourishment)
	if gift:
		_player.abilities.learn(gift, levels)


func _drink(nourishment: float) -> void:
	var before := _player.health.current
	_player.fortitude.feed(nourishment)
	fed.emit(_player.health.current - before)
