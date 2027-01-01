class_name ChaseTrial
extends Trial
## Погоня за светом: поймать цепочку огней по улицам и крышам, пока не кончилось время.
## Каждый пойманный добавляет секунд. Драться некогда, выручают бег, стены и летучая мышь.

const COUNT := 6
const TIME := 15.0
const TIME_PER_LIGHT := 7.0
const CATCH := 2.6
const NEAR := 14.0
const FAR := 30.0
## Огни не уводят от печати дальше этого.
const LEASH := 62.0
## Выше этого крыша для погони не годится, ниже этого это ещё улица.
const HIGHEST := 12.0
const LOWEST_ROOF := 3.0
const LIFT := 1.4
const TRIES := 24
## Над огнём должно хватать места, чтобы встать.
const HEADROOM := 3.0

var _light: WillOWisp
var _caught := 0
var _total := 0
var _time_left := TIME


func _ready() -> void:
	_total = COUNT + rank
	_time_left = TIME * _patience()
	_kindle(global_position)


func goal() -> String:
	return "Лови огни"


func state() -> String:
	return "Поймано %d из %d, осталось %.1f с" % [_caught, _total, _time_left]


func progress() -> float:
	return float(_caught) / _total


func marks() -> Array[Node3D]:
	return _mark(_light)


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if _light.is_caught(CATCH):
		_catch()
	elif _time_left <= 0.0:
		_lose("Огни погасли")


func _catch() -> void:
	_caught += 1
	_time_left += TIME_PER_LIGHT * _patience()
	var at := _light.global_position
	Fx.burst(get_parent(), at, COLOR, 2.0)
	SpellFx.drain(get_parent(), at, player, COLOR, 0.4)
	EventBus.impact.emit(at, 0.25)
	_light.queue_free()
	if _caught >= _total:
		_win()
	else:
		_kindle(at)


## После неудачи времени дают больше.
func _patience() -> float:
	return 1.0 + mercy


func _kindle(from: Vector3) -> void:
	_light = WillOWisp.create(player, COLOR)
	add_child(_light)
	_light.global_position = _next_place(from) + Vector3.UP * LIFT


## Через один огни горят на крышах, если подходящая крыша нашлась.
func _next_place(from: Vector3) -> Vector3:
	if _caught % 2 == 1:
		for i in TRIES:
			var roof := _find_roof(from)
			if roof != Vector3.INF:
				return roof
	var ground := Vector3(from.x, 0.1, from.z)
	var streets := spawner.city.streets_around(ground, NEAR, FAR).filter(_is_close)
	return _street(NEAR, FAR) if streets.is_empty() else streets.pick_random()


func _is_close(place: Vector3) -> bool:
	return place.distance_to(global_position) <= LEASH


## Случайная точка вокруг, под которой оказалась невысокая крыша.
func _find_roof(from: Vector3) -> Vector3:
	var aside := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(NEAR, FAR * 0.8)
	var sky := Vector3(from.x + aside.x, HIGHEST + HEADROOM, from.z + aside.z)
	var world := get_world_3d()
	var place := Surface.below(world, sky)
	var is_roof := place.y >= LOWEST_ROOF and place.y <= HIGHEST
	if not is_roof or not _is_close(place):
		return Vector3.INF
	# Луч, который начался внутри дома, его не замечает: сверху туда должно быть видно небо.
	var up := place + Vector3.UP * 0.3
	return place if Targeting.is_clear(world, up + Vector3.UP * 40.0, up) else Vector3.INF
