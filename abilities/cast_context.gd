class_name CastContext
extends RefCounted
## Всё, что нужно стратегии в момент применения. Избавляет её от знаний об игроке.

var caster: Player
var ability: AbilityData
var damage := 0.0
var level := 1


func _init(player: Player, data: AbilityData, ability_level: int, power := 1.0) -> void:
	caster = player
	ability = data
	level = ability_level
	damage = data.damage_at(ability_level) * _strength(player) * power


## Узел, в который добавляются снаряды и эффекты.
func world() -> Node:
	return caster.get_parent()


func tree() -> SceneTree:
	return caster.get_tree()


func color() -> Color:
	return ability.color


func accent() -> Color:
	return ability.second_color()


func position() -> Vector3:
	return caster.global_position


func forward() -> Vector3:
	return caster.look_forward()


func hand() -> Vector3:
	return caster.head.hand_position()


func aim_point(reach := 80.0) -> Vector3:
	return caster.head.aim_point(reach)


## Наносит врагу долю урона способности вместе со всеми её эффектами.
func strike(enemy: Enemy, share := 1.0, push := Vector3.ZERO) -> void:
	var amount := damage * share
	enemy.take_hit(Hit.new(amount, push, position()).with_statuses(ability.statuses))
	if ability.life_steal > 0.0:
		caster.health.heal(amount * ability.life_steal)


## Удар по точке: задевает всех в радиусе и отталкивает от центра.
func strike_area(point: Vector3, radius: float, share := 1.0, push := 6.0) -> void:
	for enemy in Targeting.in_radius(tree(), point, radius):
		strike(enemy, share, (enemy.center() - point).normalized() * push)


## Повторяет действие count раз с промежутком. Прекращается вместе с игроком.
func repeat(count: int, interval: float, action: Callable) -> void:
	var tween := caster.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in count:
		tween.tween_callback(action.bind(i))
		tween.tween_interval(interval)


static func _strength(player: Player) -> float:
	return player.buffs.damage_scale() * player.stats.spell_scale()
