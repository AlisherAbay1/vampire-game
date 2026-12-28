class_name CloakHabit
extends Habit
## Невидимка: издали видны только горящие глаза. Проступает вблизи, от раны и перед ударом.

const NEAR := 6.5
const HIDDEN := 0.94
const FADE_SPEED := 3.0
const EXPOSED_TIME := 2.2

var _exposed := 0.0
var _fade := 0.0


func title() -> String:
	return "Невидимка"


func soften(amount: float, _hit: Hit) -> float:
	_exposed = EXPOSED_TIME
	return amount


func _physics_process(delta: float) -> void:
	_exposed -= delta
	if not body.states.is_in(&"Chase"):
		_exposed = maxf(_exposed, 0.6)
	var hides := _exposed <= 0.0 and body.senses.target_distance() > NEAR
	var wanted := HIDDEN if hides else 0.0
	if _fade != wanted:
		_fade = move_toward(_fade, wanted, FADE_SPEED * delta)
		body.model.fade(_fade)
