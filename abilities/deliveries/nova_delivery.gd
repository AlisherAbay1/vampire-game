class_name NovaDelivery
extends AbilityDelivery
## Волна вокруг вампира, одна или несколько подряд.

@export var radius := 7.0
@export var pulses := 1
@export var interval := 0.5
@export var damage_share := 1.0
## Отталкивает, а при отрицательном значении притягивает.
@export var push := 14.0
@export var lift := 0.0
@export var look := NovaFx.Look.SHOCKWAVE
@export var shake := 0.4


func cast(context: CastContext) -> void:
	context.repeat(pulses, interval, _pulse.bind(context))


func _pulse(_index: int, context: CastContext) -> void:
	var center := context.position()
	context.shake(shake)
	var struck := Targeting.in_radius(context.tree(), center, radius)
	NovaFx.play(look, context.anchor(), context.paint, radius, interval, struck)
	for enemy in struck:
		var dir := enemy.global_position - center
		context.strike(enemy, damage_share, dir.normalized() * push + Vector3.UP * lift)


func family() -> Family:
	return Family.WAVE


func strikes() -> float:
	return pulses * damage_share


func shortened() -> AbilityDelivery:
	var copy: NovaDelivery = super()
	copy.pulses = 1
	copy.radius = minf(copy.radius, 8.0)
	return copy


func _grow(factor: float) -> void:
	radius *= factor
