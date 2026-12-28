class_name Reserve
extends RefCounted
## Запас, который быстро тратится и понемногу копится снова. Мерится в долях целого,
## поэтому одинаково служит и новичку, и вампиру с огромным здоровьем.

## Сколько вмещает и сколько возвращается за секунду.
var depth := 0.1
var refill := 0.05

var _left := 0.0


func _init(full_depth: float, per_second: float) -> void:
	depth = full_depth
	refill = per_second
	_left = depth


func update(delta: float) -> void:
	_left = minf(_left + delta * refill, depth)


func fill() -> void:
	_left = depth


## Берёт из запаса сколько есть, но не больше просимого. whole: целое, от которого считаются доли.
func take(amount: float, whole: float) -> float:
	var taken := minf(amount, whole * _left)
	_left -= taken / whole
	return taken
