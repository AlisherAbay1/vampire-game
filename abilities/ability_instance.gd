class_name AbilityInstance
extends RefCounted
## Способность в руках игрока: уровень, опыт и перезарядка.

## Уровень вырос от применения, а не от поглощения.
signal leveled(ability: AbilityInstance)

## Опыт на следующий уровень. Одна жертва, побеждённая этой способностью, даёт около единицы.
const FIRST_STEP := 1.0
const STEP_GROWTH := 0.05

var data: AbilityData
var level := 1
var experience := 0.0
var cooldown_left := 0.0
var active_left := 0.0


func _init(ability: AbilityData, start_level := 1) -> void:
	data = ability
	level = clampi(start_level, 1, data.level_cap())


## recharge: во сколько раз быстрее идёт перезарядка.
func tick(delta: float, recharge := 1.0) -> void:
	if active_left > 0.0:
		active_left = maxf(active_left - delta, 0.0)
		if active_left <= 0.0:
			cooldown_left = data.cooldown
		return
	cooldown_left = maxf(cooldown_left - delta * recharge, 0.0)


func is_ready() -> bool:
	return cooldown_left <= 0.0 and active_left <= 0.0


func is_active() -> bool:
	return active_left > 0.0


func start() -> void:
	active_left = data.active_time()
	if active_left <= 0.0:
		cooldown_left = data.cooldown


## Время отмоталось: перезарядки как не бывало.
func refresh() -> void:
	cooldown_left = 0.0


func level_up(count := 1) -> void:
	level = mini(level + count, data.level_cap())


## Способность растёт от применения.
func train(amount: float) -> void:
	if is_mature():
		return
	experience += amount
	while experience >= next_step() and not is_mature():
		experience -= next_step()
		level_up()
		leveled.emit(self)


func next_step() -> float:
	return FIRST_STEP + STEP_GROWTH * level


## Достигла предела и готова к слиянию.
func is_mature() -> bool:
	return level >= data.level_cap()


## Описание вместе с тем, что делает каждый удар слияния.
func story() -> String:
	if data.touches.is_empty():
		return data.description
	var phrases := data.touches.map(
		func(touch: AbilityData.Element) -> String: return ElementTouch.PHRASES[touch]
	)
	return "%s Каждый удар: %s." % [data.description, "; ".join(phrases)]


## Главные числа одной строкой.
func summary() -> String:
	var line := (
		"Уровень %d из %d. Урон %s. Перезарядка %.1f с."
		% [level, data.level_cap(), _damage_text(), data.cooldown]
	)
	if data.life_steal > 0.0:
		line += " Крадёт жизнь."
	return line


## Сила, которая бьёт много раз, названа и одним касанием, и целиком: иначе она кажется слабой.
func _damage_text() -> String:
	var blow := data.damage_at(level)
	var strikes := 0.0
	for part in data.deliveries:
		if part.is_vessel():
			return Amount.brief(roundi(blow))
		strikes += part.power * part.strikes()
	if strikes < 1.5:
		return Amount.brief(roundi(blow))
	return (
		"%s за касание, до %s за всё"
		% [Amount.brief(roundi(blow)), Amount.brief(roundi(blow * strikes))]
	)
