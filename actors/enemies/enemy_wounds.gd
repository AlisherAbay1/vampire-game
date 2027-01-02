class_name EnemyWounds
extends Node
## Раны врага: урон, кровь, эффекты и то, чем всё кончается, слабостью или гибелью.

## Частые удары по одной цели сливаются в одну струю крови.
const BLEED_REST := 0.12

var _bleeds_after := 0

@onready var _body: Enemy = owner


func _ready() -> void:
	var status: StatusComponent = _body.get_node("Status")
	status.ticked.connect(_on_status_tick)


## Сначала решает защита, и только дошедший удар толкает, пускает кровь и накладывает эффекты.
## Иначе заморозка сковала бы врага раньше, чем он увернулся.
func take(hit: Hit) -> void:
	var wound := _body.soften(hit.amount, hit) if _body.is_vulnerable() else 0.0
	hit.is_missed = wound <= 0.0
	if hit.is_missed:
		return
	for effect in hit.statuses:
		_body.status.apply(effect, hit.amount)
	_body.mover.push(hit.push)
	_body.model.flinch(hit.push, hit.amount / maxf(_body.health.maximum, 1.0) * 6.0)
	_bleed(hit)
	_body.tactics.on_hurt()
	EventBus.enemy_hurt.emit(_body, hit)
	_lose_health(wound)


func _bleed(hit: Hit) -> void:
	var now := Engine.get_physics_frames()
	if now < _bleeds_after:
		return
	_bleeds_after = now + ceili(BLEED_REST * Engine.physics_ticks_per_second)
	var data := _body.data
	Fx.blood(_body.get_parent(), _place(hit), hit.push, data.blood_color, 0.6 + data.radius)


## Место раны: на поверхности тела со стороны удара.
func _place(hit: Hit) -> Vector3:
	if hit.source == Vector3.INF:
		return _body.center()
	var to := hit.source - _body.global_position
	to.y = 0.0
	return _body.center() + to.normalized() * _body.data.radius


func _lose_health(amount: float) -> void:
	var health := _body.health
	_body.model.flash()
	if _body.allegiance.is_thrall or _body.is_phantom():
		health.damage(amount)
		if health.current <= 0.0:
			_body.perish()
	elif _body.can_be_absorbed():
		health.damage(amount)
		if health.current <= 0.0:
			_body.defeat(false)
			_split()
			_body.states.transition(&"Dead")
	elif health.current - amount <= health.maximum * _body.weak_share():
		# Первый раз враг не умирает, а слабеет: всегда есть шанс поглотить.
		health.restore(maxf(health.current - amount, 1.0))
		_body.exhaust()
	else:
		health.damage(amount)


func _split() -> void:
	var data := _body.data
	if data.split_into == null:
		return
	for i in data.split_count:
		var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / data.split_count)
		var place := _body.global_position + side * data.radius
		_body.spawner.spawn.call_deferred(data.split_into, place)


func _on_status_tick(damage: float, color: Color) -> void:
	if _body.is_vulnerable() and not _body.can_be_absorbed():
		Fx.wisp(_body.get_parent(), _body.center(), color, _body.data.radius + 0.4)
		_lose_health(_body.soften(damage))
