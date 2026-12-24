class_name NovaDelivery
extends AbilityDelivery
## Волна вокруг вампира, одна или несколько подряд.

enum Look { SHOCKWAVE, LINKS, SLASHES, TIME, DOME }

@export var radius := 7.0
@export var pulses := 1
@export var interval := 0.5
@export var damage_share := 1.0
## Отталкивает, а при отрицательном значении притягивает.
@export var push := 14.0
@export var lift := 0.0
@export var look := Look.SHOCKWAVE
@export var shake := 0.4


func cast(context: CastContext) -> void:
	context.repeat(pulses, interval, _pulse.bind(context))


func _pulse(_index: int, context: CastContext) -> void:
	var center := context.position()
	context.caster.head.shake(shake)
	if look == Look.SLASHES:
		SpellFx.slashes(context.world(), center + Vector3.UP, context.color(), radius)
	elif look == Look.DOME:
		SpellFx.dome(context.caster, context.color(), context.accent(), radius, interval + 0.15)
	elif look == Look.TIME:
		Fx.burst(context.world(), center, context.color(), 26.0, 0.8)
		Fx.runes(
			context.world(), center + Vector3.UP * 0.1, context.color(), context.accent(), 14.0, 1.6
		)
	else:
		Fx.shockwave(context.world(), center, context.color(), radius, context.accent())
		Fx.pillar(context.world(), center, context.color(), context.accent(), radius * 0.3, radius)
	for enemy in Targeting.in_radius(context.tree(), center, radius):
		var dir := enemy.global_position - center
		if look == Look.LINKS:
			SpellFx.bolt(
				context.world(), enemy.center(), center + Vector3.UP, context.color(), 0.04, 0.4
			)
		context.strike(enemy, damage_share, dir.normalized() * push + Vector3.UP * lift)


func _grow(factor: float) -> void:
	radius *= factor
