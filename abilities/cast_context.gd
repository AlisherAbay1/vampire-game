class_name CastContext
extends RefCounted
## Всё, что нужно стратегии в момент применения. Избавляет её от знаний об игроке.

## Дольше этого эффекты вокруг метки не живут.
const ANCHOR_TIME := 6.0

var caster: Player
var ability: AbilityData
## Чьи цвета и стихию показывают эффекты: у слияния каждая половина выглядит собой.
var paint: AbilityData
## Кто получает опыт за удары.
var source: AbilityInstance
var damage := 0.0
var level := 1

## Место, где сила вырвалась из другой. INF значит, что применяет сам вампир.
var _spot := Vector3.INF
var _anchor: Node3D


func _init(
	player: Player, instance: AbilityInstance, power := 1.0, look: AbilityData = null
) -> void:
	caster = player
	source = instance
	ability = instance.data
	paint = look if look else ability
	level = instance.level
	damage = ability.damage_at(level) * _strength(player) * power


## Та же способность, но часть её груза срабатывает в этой точке.
func landed(part: AbilityDelivery, point: Vector3, share := 1.0) -> CastContext:
	var context := again(part, share)
	context._spot = Surface.below(space(), point + Vector3.UP * 0.3)
	return context


## Ещё раз из рук вампира: так груз вырывается с последним ударом серии.
func again(part: AbilityDelivery, share := 1.0) -> CastContext:
	return CastContext.new(
		caster, source, part.power * share, part.origin if part.origin else paint
	)


## Сила вырвалась вдали от вампира.
func is_remote() -> bool:
	return _spot != Vector3.INF


## Узел в середине действия: сам вампир или метка там, куда попала сила.
func anchor() -> Node3D:
	if not is_remote():
		return caster
	if not is_instance_valid(_anchor):
		_anchor = Node3D.new()
		world().add_child(_anchor)
		_anchor.global_transform = Transform3D(caster.global_basis, _spot)
		_anchor.create_tween().tween_callback(_anchor.queue_free).set_delay(ANCHOR_TIME)
	return _anchor


## Узел, в который добавляются снаряды и эффекты.
func world() -> Node:
	return caster.get_parent()


func tree() -> SceneTree:
	return caster.get_tree()


func color() -> Color:
	return paint.color


func accent() -> Color:
	return paint.second_color()


func position() -> Vector3:
	return _spot if is_remote() else caster.global_position


func forward() -> Vector3:
	return caster.look_forward()


func eyes() -> Vector3:
	return caster.head.eyes()


func look_direction() -> Vector3:
	return caster.head.direction()


func shake(amount: float) -> void:
	caster.head.shake(amount)


func space() -> World3D:
	return caster.get_world_3d()


func hand() -> Vector3:
	return _spot + Vector3.UP if is_remote() else caster.head.hand_position()


func aim_point(reach := 80.0) -> Vector3:
	return _spot if is_remote() else caster.head.aim_point(reach)


## Откуда и куда выпускать снаряд: [точка, направление].
func launch_line(ahead: float) -> Array[Vector3]:
	if is_remote():
		return [_spot + Vector3.UP, forward()]
	return caster.head.launch_line(ahead)


## Вампир занят и сам двигаться не может: пьёт жертву или летит мышью.
func is_caster_busy() -> bool:
	return caster.absorber.is_absorbing() or caster.motor.is_bat()


## Наносит врагу долю урона способности вместе со всеми её эффектами.
func strike(enemy: Enemy, share := 1.0, push := Vector3.ZERO) -> void:
	var amount := damage * share
	var before := enemy.health.current
	enemy.take_hit(Hit.new(amount, push, position()).with_statuses(ability.statuses))
	source.train(maxf(before - enemy.health.current, 0.0) / enemy.health.maximum)
	if ability.life_steal > 0.0:
		caster.health.heal(amount * ability.life_steal)


## Удар по точке: задевает всех в радиусе и отталкивает от центра.
func strike_area(point: Vector3, radius: float, share := 1.0, push := 6.0) -> void:
	for enemy in Targeting.in_radius(tree(), point, radius):
		strike(enemy, share, (enemy.center() - point).normalized() * push)


## Повторяет действие count раз с промежутком. Прекращается с гибелью игрока.
func repeat(count: int, interval: float, action: Callable) -> void:
	var tween := caster.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in count:
		tween.tween_callback(
			func() -> void:
				if not caster.is_dead():
					action.call(i)
		)
		tween.tween_interval(interval)


static func _strength(player: Player) -> float:
	return player.buffs.damage_scale() * player.stats.spell_scale()
