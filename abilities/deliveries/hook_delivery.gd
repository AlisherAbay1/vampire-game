class_name HookDelivery
extends AbilityDelivery
## Цепь с крюком: врага притягивает к вампиру, а вампира к стене или крыше.

@export var reach := 34.0
@export var pull := 24.0


func cast(context: CastContext) -> void:
	var head := context.caster.head
	var enemy := Targeting.along_ray(
		context.caster.get_world_3d(), context.tree(), head.eyes(), head.direction(), reach
	)
	var from := context.hand()
	if enemy:
		SpellFx.streak(context.world(), from, enemy.center(), context.color(), 0.06, 0.35)
		var to := context.position() - enemy.global_position
		context.strike(enemy, 1.0, to.normalized() * pull * enemy.data.radius / 0.4)
		return
	var point := context.aim_point(reach)
	SpellFx.streak(context.world(), from, point, context.color(), 0.06, 0.35)
	var way := point - context.position()
	if way.length() < reach - 1.0:
		context.caster.velocity = way.normalized() * pull + Vector3.UP * 6.0


func _grow(factor: float) -> void:
	reach *= factor
