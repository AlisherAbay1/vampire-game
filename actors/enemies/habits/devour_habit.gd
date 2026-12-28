class_name DevourHabit
extends Habit
## Обжора: съедает ослабевших вокруг себя раньше вампира, лечится и растёт.

const REACH := 8.0
const GAP := 1.6
const HEALING := 0.25
const GROWTH := 1.09
const MIGHT := 1.12
const MOST := 5

var _eaten := 0
var _wait := GAP


func title() -> String:
	return "Обжора"


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or not is_awake():
		return
	_wait = GAP
	for prey in Targeting.in_radius(get_tree(), body.global_position, REACH):
		if prey != body and prey.can_be_absorbed() and prey is not Boss:
			_eat(prey)
			return


func _eat(prey: Enemy) -> void:
	SpellFx.drain(body.get_parent(), prey.center(), body, prey.data.color, 0.5)
	prey.perish()
	body.health.heal(body.health.maximum * HEALING)
	if _eaten < MOST:
		_eaten += 1
		body.might *= MIGHT
		body.model.scale *= GROWTH
