class_name WeaponDelivery
extends AbilityDelivery
## Даёт оружие вместо когтей на время. Урон оружия равен урону способности.
## Природа другой способности горит на клинке, а её сила вырывается с последним ударом серии.
## Два оружия перековываются в одно новое (WeaponPattern) со своим завершающим приёмом.

## Какая доля силы двух оружий остаётся во взмахах, а какая уходит в завершающий приём.
const SWING_SHARE := 0.75
const TECHNIQUE_SHARE := 0.45

@export var weapon: WeaponData
@export var duration := 10.0
## Такое же оружие в левой руке.
@export var offhand: WeaponData
## По какому образцу перековано. У обычного оружия пусто.
@export var pattern: WeaponPattern
## Приём, которым выкованное оружие завершает серию.
@export var technique: WorkDelivery
## Силы, из которых оно выковано, в порядке половин образца.
@export var halves: Array[AbilityData] = []


func cast(context: CastContext) -> void:
	context.caster.melee.equip(_held(), duration, context)
	context.caster.channels.open(self, context, duration)
	Fx.burst(
		context.world(), context.position() + context.forward() + Vector3.UP, context.color(), 1.2
	)


func active_time() -> float:
	return duration


## Два оружия становятся одним. Выкованное тоже можно перековать.
func absorb(other: AbilityDelivery, own: AbilityData, added: AbilityData) -> bool:
	if other is not WeaponDelivery:
		return false
	var second: WeaponDelivery = other
	var reach := maxf(weapon.reach, second.weapon.reach)
	var force := _force() + second._force()
	pattern = WeaponPattern.of(weapon.kind, second.weapon.kind)
	force *= pattern.might
	halves = [own, added]
	if pattern.first_kind != weapon.kind:
		halves = [added, own]
	weapon = pattern.weapon.duplicate()
	weapon.reach = maxf(weapon.reach, reach)
	if offhand or second.offhand:
		offhand = weapon
	power = force * SWING_SHARE / weapon.rhythm()
	var burst := force * TECHNIQUE_SHARE * weapon.combo_time()
	technique = pattern.technique.amplified(1.0, burst / pattern.technique.strikes())
	duration = maxf(duration, second.duration)
	for essence in second.essences:
		infuse(essence)
	return true


## Своя половина уже светится и без того.
func infuse(source: AbilityData) -> void:
	if source not in halves:
		super(source)


func releases() -> Array[AbilityDelivery]:
	if technique == null:
		return payload
	var all: Array[AbilityDelivery] = [technique]
	all.append_array(payload)
	return all


func amplified(factor: float, new_power: float) -> AbilityDelivery:
	var copy: WeaponDelivery = super(factor, new_power)
	if technique:
		copy.technique = technique.amplified(factor, technique.power * new_power / power)
	return copy


func role() -> Role:
	return Role.HANDS


func strikes() -> float:
	return duration * 1.5


## Зверь не держит меча, но бьёт его приёмом.
func shortened() -> AbilityDelivery:
	return technique.shortened() if technique else ProjectileDelivery.crescent()


## Сколько полных ударов способности оружие наносит за секунду вместе с приёмом.
func _force() -> float:
	var force := power * weapon.rhythm()
	if technique:
		force += technique.power * technique.strikes() / weapon.combo_time()
	return force


## Оружие в том виде, в каком его держит вампир.
func _held() -> WeaponData:
	var held := _painted(weapon)
	if offhand:
		held.offhand = _painted(offhand)
	return held


func _painted(plain: WeaponData) -> WeaponData:
	if halves.is_empty() and essences.is_empty() and offhand == null:
		return plain
	var painted: WeaponData = plain.duplicate()
	painted.halves = halves
	painted.essences = essences
	var soul: AbilityData = null
	if not halves.is_empty():
		soul = halves[0]
	elif not essences.is_empty():
		soul = essences[0]
	if soul:
		painted.trail_color = Color(soul.color, plain.trail_color.a)
		painted.light_color = soul.color
	return painted


func _grow(factor: float) -> void:
	weapon = weapon.duplicate()
	weapon.reach *= factor
	duration *= factor
