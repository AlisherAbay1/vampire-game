class_name CastContext
extends RefCounted
## Всё, что нужно стратегии в момент применения. Избавляет её от знаний об игроке.

## Дольше этого эффекты вокруг метки не живут.
const ANCHOR_TIME := 6.0
## Если от прицела до ближайшего врага дальше, взгляд прошёл мимо.
const MISS := 4.0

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
## Откуда бьёт призванный зверь. INF значит, что сила просто вырвалась в точке.
var _mouth := Vector3.INF
var _touch: ElementTouch


func _init(
	player: Player, instance: AbilityInstance, power := 1.0, look: AbilityData = null
) -> void:
	caster = player
	source = instance
	ability = instance.data
	paint = look if look else ability
	level = instance.level
	damage = ability.damage_at(level) * _strength(player) * power
	if not ability.touches.is_empty():
		_touch = ElementTouch.new(caster, ability)


## Та же способность, но часть её груза срабатывает в этой точке.
func landed(part: AbilityDelivery, point: Vector3, share := 1.0) -> CastContext:
	var context := again(part, share)
	context._spot = Surface.below(space(), point + Vector3.UP * 0.3)
	return context


## Ещё раз из рук вампира: так груз вырывается с последним ударом серии.
func again(part: AbilityDelivery, share := 1.0) -> CastContext:
	var context := CastContext.new(
		caster, source, part.power * share, part.origin if part.origin else paint
	)
	context._touch = _touch
	return context


## Из пасти зверя в его жертву.
func voiced(part: AbilityDelivery, mouth: Vector3, target: Vector3) -> CastContext:
	var context := landed(part, target)
	context._mouth = mouth
	return context


## Сила вырвалась вдали от вампира.
func is_remote() -> bool:
	return _spot != Vector3.INF


## Силу кто-то направляет: сам вампир или его зверь.
func is_aimed() -> bool:
	return not is_remote() or _mouth != Vector3.INF


## Узел в середине действия: сам вампир или метка там, куда попала сила.
func anchor() -> Node3D:
	if not is_remote():
		return caster
	if not is_instance_valid(_anchor):
		_anchor = Node3D.new()
		world().add_child(_anchor)
		_anchor.global_transform = Transform3D(caster.global_basis, position())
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
	if _mouth != Vector3.INF:
		return Surface.below(space(), _mouth)
	return _spot if is_remote() else caster.global_position


func forward() -> Vector3:
	if _mouth == Vector3.INF:
		return caster.look_forward()
	var way := _spot - _mouth
	way.y = 0.0
	return way.normalized() if way.length() > 0.1 else caster.look_forward()


func eyes() -> Vector3:
	return caster.head.eyes() if _mouth == Vector3.INF else _mouth


func look_direction() -> Vector3:
	if _mouth == Vector3.INF:
		return caster.head.direction()
	return (_spot + Vector3.UP - _mouth).normalized()


func shake(amount: float) -> void:
	caster.head.shake(amount)


func space() -> World3D:
	return caster.get_world_3d()


func hand() -> Vector3:
	if _mouth != Vector3.INF:
		return _mouth
	return _spot + Vector3.UP if is_remote() else caster.head.hand_position()


func aim_point(reach := 80.0) -> Vector3:
	return _spot if is_remote() else caster.head.aim_point(reach)


## Куда лечь силе, которую ставят на землю. Взгляд мимо всех уносил бы её в конец улицы,
## поэтому тогда она ложится под врага, ближайшего к прицелу.
func landing_point(reach := 80.0) -> Vector3:
	var aimed := aim_point(reach)
	if is_remote() or not Targeting.in_radius(tree(), aimed, MISS).is_empty():
		return aimed
	var prey := Targeting.along_ray(space(), tree(), eyes(), look_direction(), reach)
	return prey.center() if prey else aimed


## Откуда и куда выпускать снаряд: [точка, направление].
func launch_line(ahead: float) -> Array[Vector3]:
	if _mouth != Vector3.INF:
		return [_mouth + look_direction() * ahead, look_direction()]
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
	var was_weak := enemy.can_be_absorbed()
	var statuses := _touch.temper(enemy, ability.statuses) if _touch else ability.statuses
	var hit := caster.stats.blow(enemy, amount, push, position()).with_statuses(statuses)
	enemy.take_hit(hit)
	source.train(maxf(before - enemy.health.current, 0.0) / enemy.health.maximum)
	if _touch and not hit.is_missed:
		_touch.land(enemy, amount, enemy.is_dead() or enemy.can_be_absorbed() != was_weak)
	if ability.life_steal > 0.0:
		caster.fortitude.drink(amount * ability.life_steal)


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
