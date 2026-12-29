class_name StepSmoother
extends RefCounted
## Физика шагает 60 раз в секунду, а монитор может показывать 144 кадра. Чтобы картинка
## между шагами плыла, а не скакала, она чуть отстаёт от тела и догоняет его к следующему шагу.
## Само тело стоит там, где его поставила физика: на игру отставание не влияет.

## Дальше этого за один шаг не ходят: это перенос, его не сглаживаем.
const JUMP := 2.5

var _from := Vector3.INF
var _since := 0
## На сколько шагов физики растянуто это перемещение.
var _steps := 1


## Вызывается в начале шага физики, пока тело ещё на прежнем месте. Кто шагает реже,
## за раз проходит больше: steps говорит, на сколько обычных шагов это растянуть.
func begin_step(place: Vector3, steps := 1) -> void:
	_from = place
	_steps = steps
	_since = Engine.get_physics_frames()


## Насколько картинка сейчас отстаёт от тела, которое стоит в этом месте.
func lag(place: Vector3) -> Vector3:
	if _from == Vector3.INF or _from.distance_squared_to(place) > JUMP * JUMP:
		return Vector3.ZERO
	var passed := Engine.get_physics_frames() - _since + Engine.get_physics_interpolation_fraction()
	return (_from - place) * maxf(1.0 - passed / _steps, 0.0)
