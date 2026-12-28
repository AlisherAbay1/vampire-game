class_name FusionBond
extends RefCounted
## Во что сплавляются две силы. Два заклинания становятся одним новым творением (FusionManner).
## Сила босса подчиняет себе обычное заклинание: остаётся собой, но бьёт природой обоих.
## Заклинание вместе с оружием, обликом или зверем живёт внутри него: вырывается с последним
## ударом серии или из пасти. Два сосуда соединяются в один: два оружия перековываются в новое
## (WeaponPattern), два зверя становятся одним.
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
	var work := _subdue() if _first.is_trophy and not _second.is_trophy else _invent()
	# Второе такое же творение появляется, когда первое уже догорает.
	_result.cooldown = maxf(_result.cooldown, work.duration * 0.8)
	var strength := FusionBudget.per_second(_first) + FusionBudget.per_second(_second)
	strength *= FusionBudget.gain(_path) * _result.cooldown
	if _first.element == _second.element:
		strength *= FusionBudget.RESONANCE
	_result.damage = strength / work.strikes()
	_result.deliveries = [work]


## Пара семейств даёт новое творение.
func _invent() -> WorkDelivery:
	var manner := FusionManner.of(_first.deliveries[0].family(), _second.deliveries[0].family())
	_result.noun = manner.noun
	_result.title = "%s %s и %s" % [manner.noun, _first.essence, _second.essence]
	_result.description += " " + manner.description
	_result.gesture = manner.gesture
	return manner.delivery.amplified(_size, 1.0)


## Творение босса остаётся прежним и вбирает чужую природу.
func _subdue() -> WorkDelivery:
	_result.is_trophy = true
	_result.description += " Сила босса сохранила свой нрав и бьёт природой обеих."
	return _first.deliveries[0].amplified(_size, 1.0)


# --- Сосуд ---


func _inhabit() -> void:
	_result.damage = _first.damage * _path.damage
	for part in _first.deliveries.filter(_is_vessel):
		_result.deliveries.append(part.amplified(_size, part.power))
	var is_joined := has_vessel(_second) and _join()
	var host := _host()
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
	if not guests.is_empty() and (not is_joined or _is_forged(host)):
		_describe_guest(host, guests[-1])


## Кто несёт в себе чужое заклинание. У выкованного оружия уже есть свой приём, и силы чередуются
## с ним, а не вырываются разом из оружия и облика.
func _host() -> AbilityDelivery:
	for vessel in _result.deliveries:
		if _is_forged(vessel):
			return vessel
	return _result.deliveries[0]


static func _is_forged(vessel: AbilityDelivery) -> bool:
	var armed := vessel as WeaponDelivery
	return armed != null and armed.pattern != null


## Второе оружие, второй облик или второй зверь: одинаковые становятся одним, а разные,
## как меч и крылья, вампир носит вместе.
func _join() -> bool:
	var joined := false
	for part: AbilityDelivery in _second.deliveries.filter(_is_vessel):
		var share := _second.damage / _first.damage
		var added := part.amplified(_size, part.power * share)
		if added.origin == null:
			added.origin = _second
		if _merge(added):
			joined = true
		elif _is_worn(added) and _is_worn(_result.deliveries[0]):
			if _result.deliveries.size() < MAX_VESSELS:
				_result.deliveries.append(added)
			joined = true
	if joined:
		for part in _result.deliveries:
			part.infuse(_first if part.origin == _second else _second)
	return joined


func _merge(added: AbilityDelivery) -> bool:
	for known in _result.deliveries:
		if not known.absorb(added, _first, _second):
			continue
		if _is_forged(known):
			_name_after((known as WeaponDelivery).pattern)
		return true
	return false


## «Меч огня» и «Коса жатвы» становятся «Глефой огня и жатвы».
func _name_after(pattern: WeaponPattern) -> void:
	_result.noun = pattern.noun
	_result.title = "%s %s и %s" % [pattern.noun, _first.essence, _second.essence]
	_result.description += " " + pattern.description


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
	if host.role() == AbilityDelivery.Role.SERVANT:
		_result.description += " Одно существо с приёмами обоих."
	elif _result.deliveries.size() > 1 or not _is_forged(host):
		_result.description += " Обе силы на тебе сразу, в одном облике."


func _describe_guest(host: AbilityDelivery, guest: AbilityData) -> void:
	var line := "Последний удар каждой серии выпускает силу «%s»."
	if _is_forged(host):
		line = "Через раз вместо своего приёма выпускает силу «%s»."
	elif host is AllyDelivery:
		line = "Существо само применяет силу «%s»."
	elif host is SummonDelivery:
		line = "Каждая тень, исчезая, выпускает силу «%s»."
	elif host is RaiseDeadDelivery:
		line = "Где встаёт мертвец, вырывается сила «%s»."
	_result.description += " " + line % guest.title
