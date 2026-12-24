class_name MeleeAttacker
extends Node
## Ближний бой: когти или временно призванное оружие. Удары складываются в серию.

signal swung(weapon: WeaponData, swing: SwingData)
## Удар кого-то задел.
signal landed(swing: SwingData)
## Последний удар серии: с ним вырываются силы, вложенные в оружие и тело.
signal finished
signal weapon_changed(weapon: WeaponData)

## Каждый удар когтями или клинком немного утоляет жажду.
const BLOOD_PER_HIT := 0.8

@export var claws: WeaponData

var weapon: WeaponData
var time_left := 0.0

var _timer := 0.0
var _step := 0
var _idle := 0.0
## Удар, который ещё не достиг цели, и сколько до этого осталось.
var _pending: SwingData
var _closes_combo := false
var _pending_time := 0.0
var _context: CastContext

@onready var _player: Player = owner


func _ready() -> void:
	weapon = claws


func _physics_process(delta: float) -> void:
	_timer = maxf(_timer - delta, 0.0)
	_idle += delta
	if _pending:
		_pending_time -= delta
		if _pending_time <= 0.0:
			_land(_pending)
			var blow := _pending
			_player.body.repeat_blow(func(share: float) -> void: _land(blow, share))
			_pending = null
			if _closes_combo:
				finished.emit()
	if time_left > 0.0:
		time_left -= delta
		if time_left <= 0.0:
			drop()


## Урон и эффекты оружия берутся из применённой способности.
func equip(new_weapon: WeaponData, duration: float, context: CastContext) -> void:
	weapon = new_weapon
	_step = 0
	_pending = null
	time_left = duration
	_context = context
	weapon_changed.emit(weapon)


func reach() -> float:
	var own := weapon.reach + (_player.stats.claw_reach() if weapon.is_claws() else 0.0)
	return own * _player.body.reach()


func claw_damage() -> float:
	return _own_claws().damage * _player.stats.claw_scale() * _player.buffs.damage_scale()


func drop() -> void:
	time_left = 0.0
	_context = null
	weapon = _own_claws()
	_step = 0
	_pending = null
	weapon_changed.emit(weapon)


func attack() -> void:
	if _timer > 0.0:
		return
	if _idle > weapon.combo_window:
		_step = 0
	var swing := weapon.swing_at(_step)
	_closes_combo = weapon.is_last(_step)
	_step += 1
	_idle = 0.0
	var haste := _player.buffs.speed_scale() * _player.status.speed_scale() * _player.body.haste()
	_timer = weapon.cooldown / haste
	if swing.lunge > 0.0:
		_player.velocity += _player.look_forward() * swing.lunge
	_pending = swing
	_pending_time = swing.contact_time()
	swung.emit(weapon, swing)


## Клинок дошёл до цели: задевает всех, кто перед игроком.
func _land(swing: SwingData, share := 1.0) -> void:
	var from := _player.global_position
	var half_angle := deg_to_rad(weapon.half_angle_degrees)
	var victims := Targeting.in_cone(
		get_tree(), from, _player.look_forward(), reach(), half_angle, 0.6
	)
	for enemy in victims:
		var push := (enemy.global_position - from).normalized() * weapon.push * swing.push_scale
		_hit(enemy, swing, push, share)
	if not victims.is_empty():
		landed.emit(swing)


func _hit(enemy: Enemy, swing: SwingData, push: Vector3, share: float) -> void:
	if _context:
		_context.strike(enemy, swing.power * share, push)
	else:
		var amount := claw_damage() * swing.power * share
		enemy.take_hit(Hit.new(amount, push, _player.global_position))
		_player.stats.train(PlayerStats.Kind.CLAWS, 1.0)
	_player.health.heal(weapon.heal_on_hit + Profile.bonus(UpgradeData.Effect.LIFE_STEAL))
	_player.thirst.feed(BLOOD_PER_HIT)
	enemy.model.hold_frame(_hold_time(swing))


## Когти нынешнего тела: у оборотня и великана они свои.
func _own_claws() -> WeaponData:
	return _player.body.claws(claws)


## Тело изменилось, а с ним и когти.
func refresh_claws() -> void:
	if _context == null and weapon != _own_claws():
		drop()


func _hold_time(swing: SwingData) -> float:
	return 0.03 + swing.weight * 0.09
