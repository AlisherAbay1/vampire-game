class_name WeaponDelivery
extends AbilityDelivery
## Даёт оружие вместо когтей на время. Урон оружия равен урону способности.
## Природа другой способности горит на клинке, а её сила вырывается с последним ударом серии.

@export var weapon: WeaponData
@export var duration := 10.0
## Второе оружие, для левой руки.
@export var offhand: WeaponData


func cast(context: CastContext) -> void:
	context.caster.melee.equip(_forged(), duration, context)
	context.caster.channels.open(self, context, duration)
	Fx.burst(
		context.world(), context.position() + context.forward() + Vector3.UP, context.color(), 1.2
	)


func active_time() -> float:
	return duration


## Второе оружие ложится в левую руку, третье делает оба сильнее.
func absorb(other: AbilityDelivery) -> bool:
	if other is not WeaponDelivery:
		return false
	power += other.power
	duration = maxf(duration, other.duration)
	weapon.reach = maxf(weapon.reach, other.weapon.reach)
	if offhand == null:
		offhand = other.weapon
	for essence in other.essences:
		infuse(essence)
	for part in other.payload:
		if payload.size() < MAX_PAYLOAD:
			payload.append(part)
	return true


## Оружие в том виде, в каком его держит вампир: со второй рукой и чужой природой.
func _forged() -> WeaponData:
	if offhand == null and essences.is_empty():
		return weapon
	var forged: WeaponData = weapon.duplicate()
	forged.offhand = offhand
	forged.essences = essences
	if not essences.is_empty():
		forged.trail_color = Color(essences[0].color, weapon.trail_color.a)
		forged.light_color = essences[0].color
	return forged


func role() -> Role:
	return Role.HANDS


func strikes() -> float:
	return duration * 1.5


func shortened() -> AbilityDelivery:
	return ProjectileDelivery.crescent()


func _grow(factor: float) -> void:
	weapon = weapon.duplicate()
	weapon.reach *= factor
	duration *= factor
