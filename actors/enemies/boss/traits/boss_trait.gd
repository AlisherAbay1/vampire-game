class_name BossTrait
extends Habit
## Повадка босса. Каждый следующий босс приходит с новыми: опаснее становятся приёмы, а не цифры.

var boss: Boss:
	get:
		return body as Boss


## Началась новая стадия.
func on_stage() -> void:
	pass


## Босса нельзя застать врасплох оглушением, зато он выдыхается.
func is_awake() -> bool:
	return boss.is_vulnerable() and not boss.states.is_in(&"Winded") and not boss.target.is_dead()
