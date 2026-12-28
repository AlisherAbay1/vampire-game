class_name Fortitude
extends Node
## Сколько ран принимает вампир. Один приём врага ранит не чаще раза в REST секунд, сколько бы
## клинков в нём ни было, а все вместе за миг не отнимут больше DEPTH здоровья.
## Поэтому гибель всегда складывается из нескольких ошибок, а не случается за секунду.

const REST := 0.6
## Доли полного здоровья.
const DEPTH := 0.35
const REFILL := 0.2
## Сколько крови способности вернут за раз и сколько за секунду: иначе вампир бессмертен.
const DRINK_DEPTH := 0.12
const DRINK_REFILL := 0.06

var _wounds := Reserve.new(DEPTH, REFILL)
var _drinks := Reserve.new(DRINK_DEPTH, DRINK_REFILL)
## Приём -> сколько ещё он не может ранить снова.
var _resting: Dictionary[int, float] = {}

@onready var _player: Player = owner


func _physics_process(delta: float) -> void:
	_wounds.update(delta)
	_drinks.update(delta)
	for blow: int in _resting.keys():
		_resting[blow] -= delta
		if _resting[blow] <= 0.0:
			_resting.erase(blow)


## Тот же приём уже ранил только что: остальные его клинки проходят мимо.
func shrugs_off(hit: Hit) -> bool:
	return hit.blow in _resting


## Сколько здоровья отнимет рана.
func soften(hit: Hit, amount: float) -> float:
	if hit.blow != 0:
		_resting[hit.blow] = REST
	return _wounds.take(amount, _player.health.maximum)


## Способность вернула вампиру кровь.
func drink(amount: float) -> void:
	_player.health.heal(_drinks.take(amount, _player.health.maximum))
