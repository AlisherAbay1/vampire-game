class_name AbilityDelivery
extends Resource
## Базовая стратегия: как способность доходит до врагов.

## Чем стратегия становится в слиянии.
enum Role {
	## Просто бьёт рядом с соседкой.
	PLAIN,
	## Долетает до места и там отпускает чужую силу: шар, метеор, рывок.
	CARRIER,
	## Существо, оружие или само тело вампира: принимает природу чужой силы.
	VESSEL,
}

## Больше чужих природ в одном сосуде не разглядеть.
const MAX_ESSENCES := 3
## Больше сил одна другую не несёт.
const MAX_PAYLOAD := 3

## Доля урона способности, которая достаётся этой стратегии. Нужна слияниям,
## где вместе работают стратегии с очень разным уроном.
@export var power := 1.0
## Что вырывается там, куда попала эта сила, или с последним ударом серии.
@export var payload: Array[AbilityDelivery] = []
## Чьей природой пропитан сосуд.
@export var essences: Array[AbilityData] = []

## Способность, из которой стратегия пришла в слияние: от неё цвета и стихия эффектов.
var origin: AbilityData


func cast(_context: CastContext) -> void:
	pass


func active_time() -> float:
	return 0.0


func role() -> Role:
	return Role.PLAIN


## Может сработать в чужой точке, а не только вокруг вампира.
func lands() -> bool:
	return false


## Сколько раз за одно применение её можно отпустить в чужой точке.
func landings() -> int:
	return 3


## Достаточно короткая, чтобы вырываться с последним ударом каждой серии.
func is_brief() -> bool:
	return false


## Годится ли эта сила в груз к нынешней.
func accepts(_part: AbilityDelivery) -> bool:
	return false


## Природа другой способности остаётся в сосуде. Лишние не помещаются.
func infuse(source: AbilityData) -> void:
	if essences.size() < MAX_ESSENCES and source not in essences:
		essences.append(source)


## Усиленная копия для слияния способностей.
func amplified(factor: float, new_power: float) -> AbilityDelivery:
	var copy: AbilityDelivery = duplicate()
	copy.power = new_power
	copy.origin = origin
	copy.essences = essences.duplicate()
	copy.payload = []
	for part in payload:
		copy.payload.append(part.amplified(factor, part.power * new_power / power))
	copy._grow(factor)
	return copy


## Пробует вобрать в себя стратегию, с которой не может работать одновременно
## (второй рывок, вторая вспышка). Возвращает false, если они не мешают друг другу.
func absorb(_other: AbilityDelivery) -> bool:
	return false


## Наследники увеличивают здесь радиус, дальность и количество.
func _grow(_factor: float) -> void:
	pass
