class_name PowerChannels
extends Node
## Силы, вложенные в оружие и тело. Вырываются с последним ударом каждой серии,
## пока держится сама способность.


## Сила, которая ждёт завершающего удара.
class Channel:
	var delivery: AbilityDelivery
	var context: CastContext
	var time_left := 0.0
	## Две вложенные силы вырываются по очереди.
	var turn := 0


var _open: Array[Channel] = []


func _physics_process(delta: float) -> void:
	for i in range(_open.size() - 1, -1, -1):
		_open[i].time_left -= delta
		if _open[i].time_left <= 0.0:
			_open.remove_at(i)


## Та же способность второй раз заменяет свой прежний груз.
func open(delivery: AbilityDelivery, context: CastContext, seconds: float) -> void:
	if delivery.releases().is_empty():
		return
	_open = _open.filter(
		func(known: Channel) -> bool: return known.context.ability != context.ability
	)
	var added := Channel.new()
	added.delivery = delivery
	added.context = context
	added.time_left = seconds
	_open.append(added)


## Оружие сменилось или рассыпалось: сила, вложенная в прежнее, уходит вместе с ним.
func forget_weapon(_new_weapon: WeaponData) -> void:
	_open = _open.filter(
		func(known: Channel) -> bool: return known.delivery.role() != AbilityDelivery.Role.HANDS
	)


## Завершающий удар серии выпускает очередную силу.
func release() -> void:
	for channel in _open:
		var parts := channel.delivery.releases()
		var part := parts[channel.turn % parts.size()]
		channel.turn += 1
		part.cast(channel.context.again(part))
