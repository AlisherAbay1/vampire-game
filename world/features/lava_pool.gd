class_name LavaPool
extends Pool
## Лава: пока игрок стоит в ней, она его жжёт. Врагам преисподней она не вредит.

const DAMAGE := 7.5
const SPLASH := Color(1.0, 0.32, 0.05)


func _touch(actor: Actor) -> void:
	actor.take_hit(Hit.new(DAMAGE))
	Fx.splash(get_parent(), actor.global_position, SPLASH, 18)
