class_name AbilityDelivery
extends Resource
## Базовая стратегия: как способность доходит до врагов.

## Доля урона способности, которая достаётся этой стратегии. Нужна слияниям,
## где вместе работают стратегии с очень разным уроном.
@export var power := 1.0

## Способность, из которой стратегия пришла в слияние: от неё цвета и стихия эффектов.
var origin: AbilityData


func cast(_context: CastContext) -> void:
	pass


func active_time() -> float:
	return 0.0


## Усиленная копия для слияния способностей.
func amplified(factor: float, new_power: float) -> AbilityDelivery:
	var copy: AbilityDelivery = duplicate()
	copy.power = new_power
	copy.origin = origin
	copy._grow(factor)
	return copy


## Пробует вобрать в себя стратегию, с которой не может работать одновременно
## (второе оружие, второй рывок). Возвращает false, если они не мешают друг другу.
func absorb(_other: AbilityDelivery) -> bool:
	return false


## Наследники увеличивают здесь радиус, дальность и количество.
func _grow(_factor: float) -> void:
	pass
