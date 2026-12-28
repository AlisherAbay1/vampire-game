class_name FusionBond
extends RefCounted
## Во что сплавляются две силы. Два заклинания становятся одним новым творением (FusionManner).
## Заклинание вместе с оружием, обликом или зверем живёт внутри него: вырывается с последним
## ударом серии или из пасти. Два сосуда соединяются в один.
## Ни в одном случае слияние не применяет обе исходные силы разом.

const MAX_VESSELS := 3

var _result: AbilityData
var _first: AbilityData
var _second: AbilityData
var _path: FusionPath
var _size := 1.0


## first всегда содержит сосуд, если он есть хоть у одной из сил.
func _init(
	result: AbilityData, first: AbilityData, second: AbilityData, path: FusionPath, size: float
) -> void:
	_result = result
	_first = first
	_second = second
	_path = path
	_size = size


static func has_vessel(ability: AbilityData) -> bool:
	return ability.deliveries.any(_is_vessel)


func weld() -> void:
	if has_vessel(_first):
		_inhabit()
	else:
		_conjure()


static func _is_vessel(part: AbilityDelivery) -> bool:
	return part.is_vessel()


# --- Два заклинания ---


func _conjure() -> void:
	var manner := FusionManner.of(_first.deliveries[0].family(), _second.deliveries[0].family())
	var work: WorkDelivery = manner.delivery.amplified(_size, 1.0)
	_result.noun = manner.noun
	_result.title = "%s %s и %s" % [manner.noun, _first.essence, _second.essence]
	_result.description += " " + manner.description
	_result.gesture = manner.gesture
	# Второе такое же творение появляется, когда первое уже догорает.
	_result.cooldown = maxf(_result.cooldown, work.duration * 0.8)
	var strength := FusionBudget.per_second(_first) + FusionBudget.per_second(_second)
	strength *= FusionBudget.gain(_path) * _result.cooldown
	if _first.element == _second.element:
		strength *= FusionBudget.RESONANCE
	_result.damage = strength / work.strikes()
	_result.deliveries = [work]


# --- Сосуд ---


func _inhabit() -> void:
	_result.damage = _first.damage * _path.damage
	for part in _first.deliveries.filter(_is_vessel):
		_result.deliveries.append(part.amplified(_size, part.power))
	var is_joined := has_vessel(_second) and _join()
	var host := _result.deliveries[0]
	var guests: Array[AbilityData] = []
	for ability: AbilityData in [_first, _second]:
		var guest := _guest_of(ability)
		if guest == null and ability == _second and not is_joined:
			guest = _second
		if guest:
			guests.append(guest)
	# Две силы внутри одного сосуда тоже сплавляются, если это заклинания.
	if guests.size() == 2 and not guests.any(has_vessel):
		guests = [AbilityFusion.combine(guests[0], guests[1], _path)]
	for vessel in _result.deliveries:
		vessel.payload = []
	for guest in guests:
		_load(host, guest)
	if is_joined:
		_describe_union(host)
	elif not guests.is_empty():
		_describe_guest(host, guests[-1])


## Второе оружие, второй облик или второй зверь встают рядом с первым.
func _join() -> bool:
	var joined := false
	for part: AbilityDelivery in _second.deliveries.filter(_is_vessel):
		var share := _second.damage / _first.damage
		var added := part.amplified(_size, part.power * share)
		if added.origin == null:
			added.origin = _second
		if _result.deliveries.any(func(known: AbilityDelivery) -> bool: return known.absorb(added)):
			joined = true
		elif _is_worn(added) and _is_worn(_result.deliveries[0]):
			if _result.deliveries.size() < MAX_VESSELS:
				_result.deliveries.append(added)
			joined = true
	if joined:
		for part in _result.deliveries:
			part.infuse(_first if part.origin == _second else _second)
	return joined


## Надето на самого вампира: оружие и облик друг другу не мешают.
func _is_worn(part: AbilityDelivery) -> bool:
	return part.role() in [AbilityDelivery.Role.HANDS, AbilityDelivery.Role.BODY]


## Заклинание, которое несёт в себе эта сила: она сама или то, что уже вложено в её сосуд.
func _guest_of(ability: AbilityData) -> AbilityData:
	if not has_vessel(ability):
		return ability
	for part in ability.deliveries:
		if part.payload.is_empty():
			continue
		var cargo := part.payload[0]
		if cargo.origin:
			return cargo.origin
		# У легенды груз прописан вручную: он сам себе способность.
		var alone: AbilityData = ability.duplicate()
		alone.deliveries = [cargo.amplified(1.0, cargo.power)]
		alone.cooldown = FusionBudget.VOICE
		return alone
	return null


func _load(host: AbilityDelivery, guest: AbilityData) -> void:
	if host.payload.size() >= AbilityDelivery.MAX_PAYLOAD:
		return
	var part := guest.deliveries[0].shortened()
	part.origin = guest
	var strength := FusionBudget.per_second(guest) * FusionBudget.gain(_path)
	strength *= FusionBudget.rhythm(host, _result)
	part.power = strength / (part.strikes() * _result.damage)
	host.payload.append(part)
	for vessel in _result.deliveries:
		vessel.infuse(guest)


func _describe_union(host: AbilityDelivery) -> void:
	match host.role():
		AbilityDelivery.Role.SERVANT:
			_result.description += " Одно существо с приёмами обоих."
		_:
			_result.description += " Обе силы на тебе сразу, в одном облике."


func _describe_guest(host: AbilityDelivery, guest: AbilityData) -> void:
	var line := "Последний удар каждой серии выпускает силу «%s»."
	if host is AllyDelivery:
		line = "Существо само применяет силу «%s»."
	elif host is SummonDelivery:
		line = "Каждая тень, исчезая, выпускает силу «%s»."
	elif host is RaiseDeadDelivery:
		line = "Где встаёт мертвец, вырывается сила «%s»."
	_result.description += " " + line % guest.title
