class_name BossGuard
extends RefCounted
## Стойкость босса: сколько урона он принимает целиком за раз. Запас быстро кончается
## и понемногу копится снова, а всё сверх него проходит лишь малой долей.
## Поэтому сильнейшие слияния по-прежнему бьют больнее, но не убивают за секунду.
## Выдохшийся босс раскрыт: в эти секунды запас втрое глубже.

## Доли здоровья стадии.
const DEPTH := 0.06
const REFILL := 0.035
const LEAK := 0.06
const OPEN_DEPTH := 0.18
const OPEN_REFILL := 0.05

var _reserve := Reserve.new(DEPTH, REFILL)


func update(delta: float) -> void:
	_reserve.update(delta)


func refill() -> void:
	_reserve.fill()


func open() -> void:
	_reserve = Reserve.new(OPEN_DEPTH, OPEN_REFILL)


func close() -> void:
	_reserve = Reserve.new(DEPTH, REFILL)


## Сколько здоровья на самом деле отнимет удар.
func soften(amount: float, maximum: float) -> float:
	var whole := _reserve.take(amount, maximum)
	return whole + (amount - whole) * LEAK
