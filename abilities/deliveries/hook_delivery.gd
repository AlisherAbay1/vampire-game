class_name HookDelivery
extends AbilityDelivery
## Цепь с крюком: врага притягивает к вампиру, а вампира к стене или крыше.

@export var reach := 34.0
@export var pull := 24.0


func cast(context: CastContext) -> void:
	var enemy := Targeting.along_ray(
		context.space(), context.tree(), context.eyes(), context.look_direction(), reach
	)
	var from := context.hand()
	var fuse := LandingFuse.new(self, context)
	if enemy:
		SpellFx.chain(context.world(), from, enemy.center(), context.color())
		fuse.fire(enemy.global_position)
		var to := context.position() - enemy.global_position
		context.strike(enemy, 1.0, to.normalized() * pull * enemy.data.radius / 0.4)
		return
	var point := context.aim_point(reach)
	SpellFx.chain(context.world(), from, point, context.color())
	fuse.fire(point)
	var way := point - context.position()
	if way.length() < reach - 1.0:
		context.caster.velocity = way.normalized() * pull + Vector3.UP * 6.0


func family() -> Family:
	return Family.SHOT


func shortened() -> AbilityDelivery:
	return ProjectileDelivery.crescent()


func _grow(factor: float) -> void:
	reach *= factor
