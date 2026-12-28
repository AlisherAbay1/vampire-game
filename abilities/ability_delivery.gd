class_name AbilityDelivery
extends Resource
## Базовая стратегия: как способность доходит до врагов.

## Кто живёт внутри стратегии. Заклинание можно вложить в чужой сосуд, остальные сами сосуды.
enum Role {
	SPELL,
	## Оружие в руках.
	HANDS,
	## Само тело вампира: облик или усиление.
	BODY,
	## Зверь, тень или поднятый мертвец.
	SERVANT,
}
## Как сила бьёт. По паре семейств слияние находит свою механику (FusionManner).
enum Family { SHOT, RAY, FIELD, WAVE, SKY, STEP, WALL, BLADE }

## Больше чужих природ в одном сосуде не разглядеть.
const MAX_ESSENCES := 3
## Больше сил сосуд не несёт. Две вырываются по очереди.
const MAX_PAYLOAD := 2
## Во сколько раз меньше та же сила, когда она вырывается из сосуда.
const SHORT := 0.7

## Доля урона способности, которая достаётся этой стратегии. Нужна слияниям,
## где вместе работают стратегии с очень разным уроном.
@export var power := 1.0
## Что вырывается там, куда попала эта сила, с последним ударом серии или из пасти зверя.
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
	return Role.SPELL


func is_vessel() -> bool:
	return role() != Role.SPELL


func family() -> Family:
	return Family.BLADE


## Сколько полных ударов приходится на одно применение. По ним слияние считает свою силу.
func strikes() -> float:
	return 1.0


## Малая копия, которую сосуд выпускает из себя раз за разом.
func shortened() -> AbilityDelivery:
	return amplified(SHORT, power)


## Сколько раз за одно применение её можно отпустить в чужой точке.
func landings() -> int:
	return 3


## Что вырывается из сосуда с последним ударом серии. Если сил несколько, то по очереди.
func releases() -> Array[AbilityDelivery]:
	return payload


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


## Пробует вобрать в себя такой же сосуд: второе оружие, второго зверя.
## own и added это силы, из которых пришли оба. Возвращает false, если они уживаются рядом.
func absorb(_other: AbilityDelivery, _own: AbilityData, _added: AbilityData) -> bool:
	return false


## Наследники увеличивают здесь радиус, дальность и количество.
func _grow(_factor: float) -> void:
	pass
