class_name NestsTrial
extends Trial
## Погасить солнечные маяки. Они стоят на соседних улицах, зовут стаи и жгут землю вокруг.

const BEACON := preload("res://actors/enemies/servants/sun_beacon.tres")
const COUNT := 3
const RANKS_PER_BEACON := 2
const NEAR := 14.0
const FAR := 34.0
## Маяки стоят не ближе этого друг к другу.
const SPACING := 14.0
const PACK_TIME := 9.0

var _beacons: Array[Enemy] = []
var _total := 0
var _pack_left := 3.0


func _ready() -> void:
	_total = COUNT + rank / RANKS_PER_BEACON
	var places: Array[Vector3] = []
	for i in _total:
		places.append(_pick_place(places))
	for place in places:
		_beacons.append(_light_up(place))


func goal() -> String:
	return "Погаси солнечные маяки"


func state() -> String:
	return "Осталось: %d из %d" % [_beacons.size(), _total]


func progress() -> float:
	return 1.0 - float(_beacons.size()) / _total


func marks() -> Array[Node3D]:
	var found: Array[Node3D] = []
	found.assign(_beacons)
	return found


func dismiss() -> void:
	for beacon in _beacons:
		if is_instance_valid(beacon):
			beacon.perish()
	super()


func _physics_process(delta: float) -> void:
	_beacons = _beacons.filter(_still_burns)
	if _beacons.is_empty():
		_win()
		return
	_pack_left -= delta
	if _pack_left <= 0.0:
		_pack_left = PACK_TIME / (1.0 - mercy)
		var beacon: Enemy = _beacons.pick_random()
		director.send_pack(2 + rank, beacon.global_position)
		Fx.pillar(get_parent(), beacon.global_position, COLOR, Color.WHITE, 1.2, 18.0)


## Ослабевший маяк не встаёт на колени, а гаснет совсем.
func _still_burns(beacon: Variant) -> bool:
	if not is_instance_valid(beacon) or not beacon.is_alive():
		return false
	if not beacon.can_be_absorbed():
		return true
	Blast.play(get_parent(), beacon.center(), Matter.Kind.FIRE, COLOR, Color.WHITE, 4.0)
	EventBus.impact.emit(beacon.global_position, 0.8)
	beacon.perish()
	return false


func _light_up(place: Vector3) -> Enemy:
	var beacon := spawner.spawn(BEACON, place)
	beacon.is_quarry = true
	beacon.rise_from_ground()
	return beacon


func _pick_place(taken: Array[Vector3]) -> Vector3:
	var place := _street(NEAR, FAR)
	for i in 20:
		var is_apart := taken.all(
			func(other: Vector3) -> bool: return other.distance_to(place) >= SPACING
		)
		if is_apart:
			break
		place = _street(NEAR, FAR)
	return place
