class_name SkyStrike
extends Node3D
## Предмет, падающий с неба в отмеченный круг. Здесь срок и удар, внешность в SkyLook.

enum Look { METEOR, BLADE, LIGHTNING, EXPLOSION, MOON, BONE, SUN, BEAST }

const HEIGHT := 24.0

var radius := 3.0
var delay := 0.8
var color := Color.WHITE
var accent := Color.WHITE
var matter := Matter.Kind.FIRE
var look := Look.METEOR
## impact(point: Vector3)
var impact: Callable

var _time := 0.0
var _body: Node3D
## Откуда падает: слегка сбоку, чтобы падение было видно от первого лица.
var _from := Vector3.UP * HEIGHT


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.08


func _ready() -> void:
	SkyLook.warn.call_deferred(self)
	_body = SkyLook.body(self)
	if not _body:
		return
	add_child(_body)
	if look == Look.METEOR:
		_from += Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
	elif look == Look.EXPLOSION:
		_from = Vector3.UP * 1.5
	_body.position = _from


func _physics_process(delta: float) -> void:
	_time += delta
	var share := clampf(_time / delay, 0.0, 1.0)
	if look == Look.EXPLOSION:
		# Сгусток сжимается перед взрывом.
		_body.scale = Vector3.ONE * radius * 0.28 * sin(minf(share * 2.0, 1.75) * PI * 0.5)
	elif _body:
		_body.position = _from * (1.0 - share * share) + Vector3.UP * SkyLook.rest(self)
	if _time >= delay:
		_land()
		queue_free()


func _land() -> void:
	EventBus.impact.emit(global_position, clampf(radius * 0.13, 0.25, 1.0))
	SkyLook.land(self)
	impact.call(global_position)
