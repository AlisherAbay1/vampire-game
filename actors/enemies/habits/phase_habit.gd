class_name PhaseHabit
extends Habit
## Бесплотный: раз в несколько секунд становится тенью, и удары проходят насквозь.

const SOLID_TIME := 4.0
const GHOST_TIME := 1.7
const GHOST_LOOK := 0.72
const FADE_SPEED := 5.0

var _time_left := randf_range(1.0, SOLID_TIME)
var _is_ghost := false
var _fade := 0.0


func title() -> String:
	return "Бесплотный"


func soften(amount: float, _hit: Hit) -> float:
	return 0.0 if _is_ghost else amount


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if not is_awake():
		_is_ghost = false
	elif _time_left <= 0.0:
		_is_ghost = not _is_ghost
		_time_left = GHOST_TIME if _is_ghost else SOLID_TIME
	var wanted := GHOST_LOOK if _is_ghost else 0.0
	if _fade != wanted:
		_fade = move_toward(_fade, wanted, FADE_SPEED * delta)
		body.model.fade(_fade)
