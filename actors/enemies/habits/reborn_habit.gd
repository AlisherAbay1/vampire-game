class_name RebornHabit
extends Habit
## Неугомонный: убитый один раз встаёт снова. Упокоить его сразу можно только поглощением.

const DELAY := 2.4
const HEALTH_SHARE := 0.5

var _is_spent := false


func title() -> String:
	return "Встаёт снова"


func on_defeat(absorbed: bool) -> void:
	if absorbed or _is_spent:
		return
	var world := body.get_parent()
	Fx.runes(world, body.global_position, body.data.color, Color.WHITE, 2.4, DELAY)
	# Самого тела к тому времени уже не будет, поэтому срок отсчитывает мир.
	var wait := world.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	wait.tween_interval(DELAY)
	wait.tween_callback(_rise.bind(body.spawner, body.data, body.global_position))


static func _rise(spawner: EnemySpawner, data: EnemyData, at: Vector3) -> void:
	var risen := spawner.spawn(data, at + Vector3.UP * 0.1)
	risen.health.restore(risen.health.maximum * HEALTH_SHARE)
	risen.rise_from_ground()
	for habit in risen.habits:
		if habit is RebornHabit:
			(habit as RebornHabit)._is_spent = true
