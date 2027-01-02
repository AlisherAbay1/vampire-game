class_name WardHabit
extends Habit
## Оберег: за раз отнимает лишь часть здоровья, как бы силён ни был удар. Так наместник не падает
## от первого слияния, а пленник от одного огромного кулака.

## Ниже этой доли здоровья оберег пока не пускает.
var least := 0.0

var _reserve: Reserve


## depth и refill: сколько здоровья можно отнять разом и в секунду, в долях.
static func create(depth: float, refill: float) -> WardHabit:
	var ward := WardHabit.new()
	ward._reserve = Reserve.new(depth, refill)
	return ward


func soften(amount: float, _hit: Hit) -> float:
	var health := body.health
	var spare := maxf(health.current - health.maximum * least, 0.0)
	return _reserve.take(minf(amount, spare), health.maximum)


func _physics_process(delta: float) -> void:
	_reserve.update(delta)
