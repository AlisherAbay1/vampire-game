class_name CorpseBlastDelivery
extends AbilityDelivery
## Взрывает всех павших вокруг. Если павших нет, взрывается сама земля под прицелом.

@export var reach := 30.0
@export var radius := 6.0
@export var interval := 0.12
## Доля урона, когда взрывать некого.
@export var empty_share := 0.5


func cast(context: CastContext) -> void:
	var places := context.caster.necromancer.spend_souls(context.position(), reach)
	if places.is_empty():
		_blast(context.aim_point(reach), empty_share, context)
		return
	context.repeat(places.size(), interval, func(i: int) -> void: _blast(places[i], 1.0, context))


func _blast(at: Vector3, share: float, context: CastContext) -> void:
	Blast.play(
		context.world(),
		at + Vector3.UP,
		Matter.of(context.paint),
		context.color(),
		context.accent(),
		radius * 0.8
	)
	Puffs.chunks(context.world(), at + Vector3.UP, FxShapes.bone_spear(context.color()), 14, 11.0)
	Fx.pillar(context.world(), at, context.color(), context.accent(), radius * 0.35, 9.0)
	Fx.splash(context.world(), at + Vector3.UP, Fx.BLOOD, 26)
	EventBus.impact.emit(at, 0.6)
	context.strike_area(at, radius, share, 12.0)


func family() -> Family:
	return Family.SKY


func _grow(factor: float) -> void:
	radius *= factor
	reach *= factor
