class_name StatusComponent
extends Node
## Действующие на существо эффекты: горение, заморозка, замедление и прочие.

signal ticked(damage: float, color: Color)
signal changed

const TICK := 0.5

## 1 значит полную длительность контроля, у боссов меньше.
var control_scale := 1.0
## Сколько секунд после оглушения и заморозки держится иммунитет к ним.
var control_rest := 0.0

## Kind -> {time, power}
var _active := {}
var _tick_timer := TICK
var _rest_left := 0.0


func _physics_process(delta: float) -> void:
	if not is_immobilized():
		_rest_left -= delta
	if _active.is_empty():
		return
	var expired := false
	for kind: StatusEffect.Kind in _active.keys():
		_active[kind].time -= delta
		if _active[kind].time <= 0.0:
			_active.erase(kind)
			expired = true
	if expired:
		changed.emit()
	_tick_timer -= delta
	if _tick_timer <= 0.0:
		_tick_timer = TICK
		_tick()


func apply(effect: StatusEffect, hit_damage: float) -> void:
	if effect.is_holding():
		if _rest_left > 0.0:
			return
		_rest_left = control_rest
	var time := effect.duration
	var power := effect.strength
	if effect.is_damaging():
		power *= hit_damage
	else:
		time *= control_scale
	var previous: Dictionary = _active.get(effect.kind, {"time": 0.0, "power": 0.0})
	_active[effect.kind] = {"time": maxf(previous.time, time), "power": maxf(previous.power, power)}
	changed.emit()


func clear() -> void:
	_active.clear()
	changed.emit()


## Начинает передышку: какое-то время существо нельзя сковать.
func rest() -> void:
	_rest_left = control_rest


func has(kind: StatusEffect.Kind) -> bool:
	return _active.has(kind)


func kinds() -> Array:
	return _active.keys()


func is_immobilized() -> bool:
	return has(StatusEffect.Kind.FREEZE) or has(StatusEffect.Kind.STUN)


func speed_scale() -> float:
	var slowest := 0.0
	for kind: StatusEffect.Kind in [StatusEffect.Kind.SLOW, StatusEffect.Kind.MIRE]:
		if _active.has(kind):
			slowest = maxf(slowest, _active[kind].power)
	return 1.0 - minf(slowest, 0.9)


func _tick() -> void:
	for kind: StatusEffect.Kind in [
		StatusEffect.Kind.BURN, StatusEffect.Kind.POISON, StatusEffect.Kind.BLEED
	]:
		if _active.has(kind):
			ticked.emit(_active[kind].power * TICK, StatusEffect.COLORS[kind])
