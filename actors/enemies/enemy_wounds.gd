class_name EnemyWounds
extends Node
## Раны врага: урон, кровь, эффекты и то, чем всё кончается, слабостью или гибелью.

@onready var _body: Enemy = owner


func _ready() -> void:
	var status: StatusComponent = _body.get_node("Status")
	status.ticked.connect(_on_status_tick)


func take(hit: Hit) -> void:
	if not _body.is_vulnerable():
		return
	var data := _body.data
	for effect in hit.statuses:
		_body.status.apply(effect, hit.amount)
	_body.mover.push(hit.push)
	_body.model.flinch(hit.push, hit.amount / maxf(_body.health.maximum, 1.0) * 6.0)
	Fx.blood(_body.get_parent(), _place(hit), hit.push, data.blood_color, 0.6 + data.radius)
	EventBus.enemy_hurt.emit(_body, hit)
	_lose_health(_body.soften(hit.amount))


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
	if _body.allegiance.is_thrall:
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
	var spawner: EnemySpawner = get_tree().get_first_node_in_group(&"spawner")
	for i in data.split_count:
		var side := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / data.split_count)
		spawner.spawn.call_deferred(data.split_into, _body.global_position + side * data.radius)


func _on_status_tick(damage: float, color: Color) -> void:
	if _body.is_vulnerable() and not _body.can_be_absorbed():
		Fx.burst(_body.get_parent(), _body.center(), color, _body.data.radius + 0.4)
		_lose_health(_body.soften(damage))
