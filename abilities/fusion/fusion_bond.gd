class_name FusionBond
extends RefCounted
## Как две силы соединяются в одну. Сосуд (существо, оружие, тело) принимает природу соседки,
## снаряд или рывок несёт её внутри и отпускает там, куда попал.
## Поэтому в результате видны обе половины, а порядок слияния меняет его.

const FAN_DEGREES := 55.0

var deliveries: Array[AbilityDelivery] = []
## Что из этого вышло, словами для гримуара.
var note := ""

var _first: AbilityData
var _second: AbilityData
var _ours: Array[AbilityDelivery] = []
var _theirs: Array[AbilityDelivery] = []


## ours и theirs: усиленные копии стратегий первой и второй способности.
func _init(
	first: AbilityData,
	second: AbilityData,
	ours: Array[AbilityDelivery],
	theirs: Array[AbilityDelivery]
) -> void:
	_first = first
	_second = second
	_ours = ours.duplicate()
	_theirs = theirs.duplicate()
	_soak(_ours, _second)
	_soak(_theirs, _first)
	if has_vessel(first):
		_load(_ours, _theirs, _second)
	elif has_vessel(second):
		_load(_theirs, _ours, _first)
	elif not _load(_ours, _theirs, _second):
		_load(_theirs, _ours, _first)
	deliveries.append_array(_ours)
	deliveries.append_array(_theirs)
	_spread()


static func has_vessel(ability: AbilityData) -> bool:
	return ability.deliveries.any(_is_vessel)


static func _is_vessel(part: AbilityDelivery) -> bool:
	return part.role() == AbilityDelivery.Role.VESSEL


## Сосуды пропитываются природой соседки. Одно существо другому своей природы не даёт,
## а вот оружие пропитывает и существо, и тело.
func _soak(parts: Array[AbilityDelivery], source: AbilityData) -> void:
	var spell := source.deliveries.any(
		func(part: AbilityDelivery) -> bool: return not _is_vessel(part)
	)
	var armed := source.deliveries.any(
		func(part: AbilityDelivery) -> bool: return part is WeaponDelivery
	)
	var soaked: Array[String] = []
	for part in parts:
		if not _is_vessel(part):
			continue
		if spell or (armed and part is not WeaponDelivery):
			part.infuse(source)
			if _name_of(part) not in soaked:
				soaked.append(_name_of(part))
	_say_soaked(soaked, source)


## После нескольких слияний сосудов много, но каждый назван один раз и одной фразой на всех.
## Имена сил уже стоят в начале описания, поэтому здесь хватает «первой» и «второй».
func _say_soaked(vessels: Array[String], source: AbilityData) -> void:
	var whose := "первой" if source == _first else "второй"
	if vessels.size() == 1:
		_say("%s принимает природу %s силы." % [vessels[0], whose])
	elif vessels.size() > 1:
		_say("Природу %s силы принимают: %s." % [whose, ", ".join(vessels).to_lower()])


## Несколько зверей встают веером, а не друг на друга.
func _spread() -> void:
	var beasts := deliveries.filter(
		func(part: AbilityDelivery) -> bool: return part is AllyDelivery
	)
	for i in beasts.size():
		beasts[i].bearing_degrees = (i - (beasts.size() - 1) * 0.5) * FAN_DEGREES


## Прячет силы соседки в первую стратегию, которая умеет их нести.
func _load(
	carriers: Array[AbilityDelivery], cargo: Array[AbilityDelivery], source: AbilityData
) -> bool:
	for carrier in carriers:
		var loaded := false
		for part: AbilityDelivery in cargo.duplicate():
			if carrier.payload.size() < AbilityDelivery.MAX_PAYLOAD and carrier.accepts(part):
				carrier.payload.append(part)
				cargo.erase(part)
				loaded = true
		if loaded:
			_say(_release_note(carrier) % ("первая" if source == _first else "вторая"))
			return true
	return false


func _release_note(carrier: AbilityDelivery) -> String:
	if carrier is AllyDelivery:
		return "Там, где встаёт существо, бьёт %s сила."
	if _is_vessel(carrier):
		return "С последним ударом каждой серии вырывается %s сила."
	return "В точке попадания вырывается %s сила."


func _name_of(vessel: AbilityDelivery) -> String:
	if vessel is AllyDelivery:
		return vessel.form.title
	if vessel is SummonDelivery:
		return "Свита"
	return "Оружие" if vessel is WeaponDelivery else "Твоё тело"


func _say(phrase: String) -> void:
	note += " " + phrase
