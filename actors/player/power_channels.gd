class_name PowerChannels
extends Node
## Силы, вложенные в оружие и тело. Груз вырывается сразу, а потом с последним ударом
## каждой серии, пока держится сама способность.

## Доля урона силы, которая вырывается с последним ударом серии.
const FINISHER_SHARE := 0.5


## Сила, которая ждёт завершающего удара.
class Channel:
	var delivery: AbilityDelivery
	var context: CastContext
	var time_left := 0.0


var _open: Array[Channel] = []


func _physics_process(delta: float) -> void:
	for i in range(_open.size() - 1, -1, -1):
		_open[i].time_left -= delta
		if _open[i].time_left <= 0.0:
			_open.remove_at(i)


## Та же способность второй раз заменяет свой прежний груз.
func open(delivery: AbilityDelivery, context: CastContext, seconds: float) -> void:
	if delivery.payload.is_empty():
		return
	_open = _open.filter(
		func(known: Channel) -> bool: return known.context.ability != context.ability
	)
	var added := Channel.new()
	added.delivery = delivery
	added.context = context
	added.time_left = seconds
	_open.append(added)
	for part in delivery.payload:
		part.cast(context.again(part))


## Завершающий удар серии выпускает всё, что вложено.
func release() -> void:
	for channel in _open:
		for part in channel.delivery.payload:
			part.cast(channel.context.again(part, FINISHER_SHARE))
