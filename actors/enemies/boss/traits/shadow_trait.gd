class_name ShadowTrait
extends BossTrait
## Тени: от босса отделяются его призраки и бьют теми же приёмами. Сами они рассыпаются
## от первой раны, но пока целы, отбиваться приходится от троих.

const PAUSE := 21.0
const DISTANCE := 6.0
const MIGHT := 0.45
const LIFETIME := 11.0

var _wait := PAUSE * 0.4


func title() -> String:
	return "Тени"


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or not is_awake():
		return
	_wait = PAUSE
	EventBus.notice.emit("Тени выходят из босса", boss.data.color)
	var side := boss.senses.to_target().normalized().cross(Vector3.UP) * DISTANCE
	for out: Vector3 in [side, -side]:
		var at := Surface.below(boss.get_world_3d(), boss.global_position + out + Vector3.UP * 2.0)
		boss.spawner.spawn_phantom(boss.data, at + Vector3.UP * 0.1, boss.might * MIGHT, LIFETIME)
		Fx.burst(boss.get_parent(), at + Vector3.UP, boss.data.color, boss.data.height * 0.5)
