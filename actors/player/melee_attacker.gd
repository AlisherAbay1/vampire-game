class_name MeleeAttacker
extends Node
## Ближний бой: когти или временно призванное оружие.

signal swung(weapon: WeaponData)
signal weapon_changed(weapon: WeaponData)

## Каждый удар когтями или клинком немного утоляет жажду.
const BLOOD_PER_HIT := 0.8

@export var claws: WeaponData

var weapon: WeaponData
var time_left := 0.0

var _timer := 0.0
var _context: CastContext

@onready var _player: Player = owner


func _ready() -> void:
	weapon = claws


func _physics_process(delta: float) -> void:
	_timer = maxf(_timer - delta, 0.0)
	if time_left > 0.0:
		time_left -= delta
		if time_left <= 0.0:
			drop()


## Урон и эффекты оружия берутся из применённой способности.
func equip(new_weapon: WeaponData, duration: float, context: CastContext) -> void:
	weapon = new_weapon
	time_left = duration
	_context = context
	weapon_changed.emit(weapon)


func reach() -> float:
	return weapon.reach + (_player.stats.claw_reach() if weapon.is_claws() else 0.0)


func claw_damage() -> float:
	return claws.damage * _player.stats.claw_scale() * _player.buffs.damage_scale()


func drop() -> void:
	time_left = 0.0
	_context = null
	weapon = claws
	weapon_changed.emit(weapon)


func attack() -> void:
	if _timer > 0.0:
		return
	_timer = weapon.cooldown / _player.buffs.speed_scale()
	swung.emit(weapon)
	var from := _player.global_position
	var half_angle := deg_to_rad(weapon.half_angle_degrees)
	for enemy in Targeting.in_cone(
		get_tree(), from, _player.look_forward(), reach(), half_angle, 0.6
	):
		_hit(enemy, (enemy.global_position - from).normalized() * weapon.push)


func _hit(enemy: Enemy, push: Vector3) -> void:
	if _context:
		_context.strike(enemy, 1.0, push)
	else:
		enemy.take_hit(Hit.new(claw_damage(), push, _player.global_position))
		_player.stats.train(PlayerStats.Kind.CLAWS, 1.0)
	_player.health.heal(weapon.heal_on_hit + Profile.bonus(UpgradeData.Effect.LIFE_STEAL))
	_player.thirst.feed(BLOOD_PER_HIT)
	_player.head.shake(0.15)
