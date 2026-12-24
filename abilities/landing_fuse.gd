class_name LandingFuse
extends RefCounted
## Запал на одно применение: отпускает груз силы там, куда она попала,
## но не чаще, чем позволяет каждая часть груза.

var _context: CastContext
var _payload: Array[AbilityDelivery]
## Сколько попаданий ждать: на столько делится урон груза.
var _expected := 1
var _fired := 0


func _init(delivery: AbilityDelivery, context: CastContext, expected := 1) -> void:
	_context = context
	_payload = delivery.payload
	_expected = expected


func is_loaded() -> bool:
	return not _payload.is_empty()


func fire(point: Vector3) -> void:
	for part in _payload:
		var times := mini(part.landings(), _expected)
		if _fired < times:
			part.cast(_context.landed(part, point, 1.0 / times))
	_fired += 1
