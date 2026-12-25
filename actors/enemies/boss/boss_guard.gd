class_name BossGuard
extends RefCounted
## Стойкость босса: сколько урона он принимает целиком за раз. Запас быстро кончается
## и понемногу копится снова, а всё сверх него проходит лишь малой долей.
## Поэтому сильнейшие слияния по-прежнему бьют больнее, но не убивают за секунду.

## Доли здоровья стадии.
const DEPTH := 0.06
const REFILL := 0.035
const LEAK := 0.06

var _left := 1.0


func update(delta: float) -> void:
	_left = minf(_left + delta * REFILL / DEPTH, 1.0)


func refill() -> void:
	_left = 1.0


## Сколько здоровья на самом деле отнимет удар.
func soften(amount: float, maximum: float) -> float:
	var room := maximum * DEPTH * _left
	var whole := minf(amount, room)
	_left -= whole / (maximum * DEPTH)
	return whole + (amount - whole) * LEAK
