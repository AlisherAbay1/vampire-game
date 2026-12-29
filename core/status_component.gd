class_name StatusComponent
extends Node
## Действующие на существо эффекты: горение, заморозка, замедление и прочие.

signal ticked(damage: float, color: Color)
signal changed

const TICK := 0.5
const SLOWING: Array[StatusEffect.Kind] = [StatusEffect.Kind.SLOW, StatusEffect.Kind.MIRE]
const HURTING: Array[StatusEffect.Kind] = [
	StatusEffect.Kind.BURN, StatusEffect.Kind.POISON, StatusEffect.Kind.BLEED
]


## Эффект, который сейчас держится на существе.
class Active:
	var time_left := 0.0
	var power := 0.0


## 1 значит полную длительность контроля, у боссов меньше.
var control_scale := 1.0
## Сколько секунд после оглушения и заморозки держится иммунитет к ним.
var control_rest := 0.0

var _active: Dictionary[StatusEffect.Kind, Active] = {}
## Начало случайное: толпа, подожжённая разом, не вспыхивает в один кадр.
var _tick_timer := randf() * TICK
var _rest_left := 0.0


func _physics_process(delta: float) -> void:
	if not is_immobilized():
		_rest_left -= delta
	if _active.is_empty():
		# Здоровому существу считать нечего: узел проснётся с первым эффектом.
		set_physics_process(_rest_left > 0.0)
		return
	var expired := false
	for kind: StatusEffect.Kind in _active.keys():
		_active[kind].time_left -= delta
		if _active[kind].time_left <= 0.0:
			_active.erase(kind)
			expired = true
	if expired:
		changed.emit()
	_tick_timer -= delta
	if _tick_timer <= 0.0:
		_tick_timer += TICK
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
	if not _active.has(effect.kind):
		_active[effect.kind] = Active.new()
	var active := _active[effect.kind]
	active.time_left = maxf(active.time_left, time)
	active.power = maxf(active.power, power)
	set_physics_process(true)
	changed.emit()


func clear() -> void:
	_active.clear()
	changed.emit()


## Начинает передышку: какое-то время существо нельзя сковать.
func rest() -> void:
	_rest_left = control_rest
	set_physics_process(true)


func has(kind: StatusEffect.Kind) -> bool:
	return _active.has(kind)


func kinds() -> Array[StatusEffect.Kind]:
	return _active.keys()


func is_immobilized() -> bool:
	return has(StatusEffect.Kind.FREEZE) or has(StatusEffect.Kind.STUN)


func speed_scale() -> float:
	var slowest := 0.0
	for kind in SLOWING:
		if _active.has(kind):
			slowest = maxf(slowest, _active[kind].power)
	return 1.0 - minf(slowest, 0.9)


## Урон может снять с существа все эффекты, поэтому каждый проверяется заново.
func _tick() -> void:
	for kind in HURTING:
		if _active.has(kind):
			ticked.emit(_active[kind].power * TICK, StatusEffect.COLORS[kind])
