class_name FusionBudget
## Сила слияния считается от силы частей: сколько урона в секунду давали они,
## столько же, умноженное на путь, даёт и новая способность, какой бы ни была её механика.

## Слияние равно сумме обеих частей, помноженной на путь.
const GAIN := 0.7
## Две силы одной стихии усиливают друг друга.
const RESONANCE := 1.2
## Как часто сосуд выпускает вложенную силу, в секундах: серия ударов, голос зверя.
const COMBO := 1.4
const VOICE := 4.0


## Урон в секунду на первом уровне, если применять способность без остановки.
static func per_second(ability: AbilityData) -> float:
	var strikes := 0.0
	for part in ability.deliveries:
		strikes += part.power * part.strikes()
	return strikes * ability.damage / maxf(ability.cooldown + ability.active_time(), 0.5)


## Во сколько раз путь поднимает урон в секунду.
static func gain(path: FusionPath) -> float:
	return path.damage / path.cooldown * GAIN


## Раз во сколько секунд этот сосуд отпускает то, что несёт.
static func rhythm(vessel: AbilityDelivery, ability: AbilityData) -> float:
	if vessel is AllyDelivery:
		return VOICE
	if vessel.role() == AbilityDelivery.Role.SERVANT:
		# Тень отпускает силу один раз, когда исчезает.
		return ability.cooldown * 0.25
	return COMBO
