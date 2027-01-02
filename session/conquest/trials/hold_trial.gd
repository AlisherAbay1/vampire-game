class_name HoldTrial
extends Trial
## Держать круг. Он наполняется, пока вампир стоит внутри, а враги в круге мешают.
## Наполнившись на треть, круг перелетает на другую улицу, и туда надо прорваться.

const RADIUS := 8.0
const LEAPS := 3
const SECONDS := 24.0
const SECONDS_PER_RANK := 3.0
## Каждый враг в круге отнимает такую долю скорости, но остановить его совсем нельзя.
const HINDRANCE := 0.14
const SLOWEST := 0.3
## Как быстро круг пустеет без вампира.
const LEAK := 0.35
## С такой высоты круг уже не чувствует вампира: с крыши его не удержать.
const REACH_UP := 4.0
const PACK_TIME := 8.0

var _circle: ClaimCircle
var _leap := 0
var _share := 0.0
var _hinderers := 0
var _pack_left := 1.5


func _ready() -> void:
	_circle = ClaimCircle.create(RADIUS, COLOR)
	add_child(_circle)


func goal() -> String:
	return "Удержи круг"


func state() -> String:
	if not _is_held():
		return "Вернись в круг: он пустеет" if _share > 0.0 else "Войди в круг"
	return "Врагов в круге: %d, они мешают" % _hinderers if _hinderers > 0 else "Круг наполняется"


func progress() -> float:
	return (_leap + _share) / LEAPS


func marks() -> Array[Node3D]:
	return _mark(_circle, not _is_held())


func _physics_process(delta: float) -> void:
	_pack_left -= delta
	if _pack_left <= 0.0:
		_pack_left = PACK_TIME
		_call_pack(2 + rank)
	_hinderers = _count_hinderers()
	var full := (SECONDS + SECONDS_PER_RANK * rank) * (1.0 - mercy) / LEAPS
	if _is_held():
		_share += delta / full * maxf(1.0 - HINDRANCE * _hinderers, SLOWEST)
	else:
		_share = maxf(_share - delta / full * LEAK, 0.0)
	_circle.share = _share
	if _share >= 1.0:
		_next_leap()


func _is_held() -> bool:
	var to := player.global_position - _circle.global_position
	return Vector2(to.x, to.z).length() <= RADIUS and to.y < REACH_UP


func _count_hinderers() -> int:
	return (
		Targeting
		. in_radius(get_tree(), _circle.global_position, RADIUS)
		. filter(func(enemy: Enemy) -> bool: return not enemy.can_be_absorbed())
		. size()
	)


func _next_leap() -> void:
	_leap += 1
	_share = 0.0
	Fx.shockwave(get_parent(), _circle.global_position, COLOR, RADIUS * 1.4)
	if _leap >= LEAPS:
		_win()
		return
	var from := _circle.global_position
	_circle.global_position = _next_place(from)
	_circle.share = 0.0
	var up := Vector3.UP * 1.5
	SpellFx.streak(get_parent(), from + up, _circle.global_position + up, COLOR, 0.2, 0.9)
	Fx.pillar(get_parent(), _circle.global_position, COLOR, Color.WHITE, RADIUS * 0.4, 14.0)
	EventBus.notice.emit("Круг перелетел: за ним!", COLOR)


## Новое место подальше от прежнего, иначе бежать было бы некуда.
func _next_place(from: Vector3) -> Vector3:
	var best := _street(12.0, 30.0)
	for i in 6:
		var other := _street(12.0, 30.0)
		if other.distance_to(from) > best.distance_to(from):
			best = other
	return Vector3(best.x, global_position.y, best.z)
