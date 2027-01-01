class_name Fortitude
extends Node
## Сколько ран принимает вампир. Один приём врага ранит не чаще раза в REST секунд, сколько бы
## клинков в нём ни было, а все вместе за миг не отнимут больше DEPTH здоровья.
## Поэтому гибель всегда складывается из нескольких ошибок, а не случается за секунду.
## Кровавый панцирь копит лечение, которое не поместилось в здоровье, и гибнет раньше него.

signal shield_changed(amount: float)

const REST := 0.6
## Доли полного здоровья.
const DEPTH := 0.35
const REFILL := 0.2
## Сколько крови способности вернут за раз и сколько за секунду: иначе вампир бессмертен.
const DRINK_DEPTH := 0.12
const DRINK_REFILL := 0.06

## Сколько ран ещё примет на себя панцирь.
var shield := 0.0:
	set(new_shield):
		shield = new_shield
		shield_changed.emit(shield)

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


## Сколько здоровья отнимет рана. hit пустой, когда ранит горение или яд.
func soften(amount: float, hit: Hit = null) -> float:
	if hit and hit.blow != 0:
		_resting[hit.blow] = REST
	var wound := _wounds.take(amount, _player.health.maximum)
	var blocked := minf(wound, shield)
	if blocked > 0.0:
		shield -= blocked
	return wound - blocked


## Лечит, а лишнее откладывает в панцирь, если он куплен.
func feed(amount: float) -> void:
	var health := _player.health
	var spare := amount - (health.maximum - health.current)
	health.heal(amount)
	var room := health.maximum * Profile.bonus(UpgradeData.Effect.BLOOD_SHIELD)
	if spare > 0.0 and room > shield:
		shield = minf(shield + spare, room)


## Способность вернула вампиру кровь.
func drink(amount: float) -> void:
	feed(_drinks.take(amount, _player.health.maximum))
