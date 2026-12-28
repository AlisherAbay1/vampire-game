class_name StepSmoother
extends RefCounted
## Физика шагает 60 раз в секунду, а монитор может показывать 144 кадра. Чтобы картинка
## между шагами плыла, а не скакала, она чуть отстаёт от тела и догоняет его к следующему шагу.
## Само тело стоит там, где его поставила физика: на игру отставание не влияет.

## Дальше этого за один шаг не ходят: это перенос, его не сглаживаем.
const JUMP := 2.5

var _from := Vector3.INF


## Вызывается в начале шага физики, пока тело ещё на прежнем месте.
func begin_step(place: Vector3) -> void:
	_from = place


## Насколько картинка сейчас отстаёт от тела, которое стоит в этом месте.
func lag(place: Vector3) -> Vector3:
	if _from == Vector3.INF or _from.distance_squared_to(place) > JUMP * JUMP:
		return Vector3.ZERO
	return (_from - place) * (1.0 - Engine.get_physics_interpolation_fraction())
