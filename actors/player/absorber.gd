class_name Absorber
extends Node
## Поглощение ослабленных врагов: лечит и отдаёт их способности.

signal started
## Сколько здоровья на самом деле прибавилось.
signal fed(amount: float)

@export var reach := 4.0
@export var duration := 0.8

var _victim: Enemy = null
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
	target.start_absorption()
	started.emit()
	SpellFx.drain(_player.get_parent(), target.center(), _player, target.data.color, duration)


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


func _finish() -> void:
	var data := _victim.data
	var nourishment := _victim.nourishment()
	_victim.finish_absorption()
	_victim = null
	if data.bonus_health > 0.0:
		_player.health.raise_maximum(data.bonus_health)
		EventBus.notice.emit("+%d к запасу здоровья" % int(data.bonus_health), data.color)
	_drink(nourishment)
	var ability := data.pick_ability(_player.abilities)
	if ability:
		_player.abilities.learn(ability)


func _drink(nourishment: float) -> void:
	var before := _player.health.current
	_player.health.heal(nourishment)
	fed.emit(_player.health.current - before)
