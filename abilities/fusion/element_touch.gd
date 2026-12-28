class_name ElementTouch
extends RefCounted
## Прикосновение стихии: что каждый удар слияния делает с врагом сверх урона.
## У слияния две природы, поэтому и прикосновений два: огонь с молнией и поджигает, и скачет.
## Помнит, сколько раз кого коснулось за одно применение.

## Чаще этого одна стихия одного врага не трогает.
const REST := 0.45
const JUMP_REACH := 8.0
const ECHO_DELAY := 0.4

## Как это звучит в гримуаре.
const PHRASES: Dictionary[AbilityData.Element, String] = {
	AbilityData.Element.FIRE: "огонь поджигает, а сломленный враг взрывается",
	AbilityData.Element.WATER: "холод сковывает, третье касание замораживает",
	AbilityData.Element.LIGHTNING: "разряд скачет на соседей",
	AbilityData.Element.EARTH: "из-под врага бьют шипы",
	AbilityData.Element.WIND: "ветер подбрасывает",
	AbilityData.Element.BLOOD: "кровь врага лечит тебя",
	AbilityData.Element.SHADOW: "тень повторяет удар",
	AbilityData.Element.STEEL: "каждый новый удар по той же цели больнее",
	AbilityData.Element.SPIRIT: "третья метка духа взрывается",
	AbilityData.Element.DEATH: "яд травит, из сломленного летит череп",
}

var _context: CastContext
## Враг -> сколько касаний и когда было последнее.
var _marks: Dictionary[int, Vector2] = {}


func _init(context: CastContext) -> void:
	_context = context


## Эффекты этого удара. Держать врага на месте может только первое касание:
## частые удары творения иначе не дали бы ему сделать и шага.
func temper(enemy: Enemy, statuses: Array[StatusEffect]) -> Array[StatusEffect]:
	if not _marks.has(enemy.get_instance_id()):
		return statuses
	return statuses.filter(func(effect: StatusEffect) -> bool: return not effect.is_holding())


## broken: этот удар сломил врага, он ослаб или погиб.
func land(enemy: Enemy, amount: float, broken: bool) -> void:
	var now := Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)
	var id := enemy.get_instance_id()
	var mark: Vector2 = _marks.get(id, Vector2(0, -REST))
	if now - mark.y < REST and not broken:
		return
	mark = Vector2(mark.x + 1.0, now)
	_marks[id] = mark
	for element in _context.ability.touches:
		_touch(element, enemy, amount, int(mark.x), broken)


func _touch(
	element: AbilityData.Element, enemy: Enemy, amount: float, count: int, broken: bool
) -> void:
	var world := _context.world()
	var at := enemy.center()
	match element:
		AbilityData.Element.FIRE:
			_afflict(enemy, StatusEffect.Kind.BURN, 3.0, 0.2, amount)
			if broken:
				var ability := _context.ability
				Blast.play(world, at, Matter.Kind.FIRE, ability.color, ability.second_color(), 2.6)
				_splash(enemy, at, 3.2, amount * 0.8)
		AbilityData.Element.WATER:
			_afflict(enemy, StatusEffect.Kind.SLOW, 2.0, 0.45, amount)
			if count % 3 == 0:
				_afflict(enemy, StatusEffect.Kind.FREEZE, 1.2, 1.0, amount)
				Blast.play(world, at, Matter.Kind.ICE, Color(0.6, 0.9, 1), Color.WHITE, 1.4)
		AbilityData.Element.LIGHTNING:
			_jump(enemy, amount * 0.4)
		AbilityData.Element.EARTH:
			if count % 2 == 1:
				SpellFx.spikes(world, enemy.global_position, Color(0.55, 0.42, 0.3), 1.0)
				_splash(enemy, enemy.global_position, 2.4, amount * 0.4)
		AbilityData.Element.WIND:
			if not enemy.data.is_big():
				enemy.velocity.y = maxf(enemy.velocity.y, 6.5)
			Slash.arc(world, at, Basis(Vector3.UP, randf() * TAU), Color(0.8, 1, 0.9), 1.4)
			_echo(enemy, amount * 0.15)
		AbilityData.Element.BLOOD:
			_context.caster.fortitude.drink(amount * 0.08)
			SpellFx.drain(world, at, _context.caster, Color(0.9, 0.05, 0.15), 0.4)
		AbilityData.Element.SHADOW:
			var later := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
			# Замыкание держит само прикосновение в памяти, пока тень не ударит.
			later.tween_callback(func() -> void: _shade(enemy, amount * 0.45)).set_delay(ECHO_DELAY)
		AbilityData.Element.STEEL:
			Fx.sparks(world, at, Color(1, 0.9, 0.7), 0.8)
			_echo(enemy, amount * minf(0.15 * count, 0.9))
		AbilityData.Element.SPIRIT:
			if count % 3 == 0:
				Blast.play(world, at, Matter.Kind.SPIRIT, Color(1, 0.95, 0.7), Color.WHITE, 2.2)
				_splash(enemy, at, 2.6, amount * 0.6)
				_echo(enemy, amount * 0.8)
		AbilityData.Element.DEATH:
			_afflict(enemy, StatusEffect.Kind.POISON, 4.0, 0.12, amount)
			if broken:
				_haunt(enemy, amount)


## Удар без новых прикосновений: иначе цепочка не кончится никогда.
func _echo(enemy: Enemy, amount: float) -> void:
	if enemy.is_vulnerable() and not enemy.can_be_absorbed():
		enemy.take_hit(Hit.new(amount, Vector3.ZERO, _context.position()))


func _splash(center: Enemy, at: Vector3, radius: float, amount: float) -> void:
	for enemy in Targeting.in_radius(_context.tree(), at, radius):
		if enemy != center:
			_echo(enemy, amount)


func _jump(from: Enemy, amount: float) -> void:
	var struck: Array[Enemy] = [from]
	for i in 2:
		var next := Targeting.nearest(_context.tree(), struck[-1].center(), JUMP_REACH, struck)
		if next == null:
			return
		Lightning.strike(_context.world(), struck[-1].center(), next.center(), Color(0.7, 0.85, 1))
		_echo(next, amount)
		struck.append(next)


func _shade(enemy: Enemy, amount: float) -> void:
	Slash.flurry(_context.world(), enemy.center(), Color(0.35, 0.1, 0.6), 1.5, 2)
	_echo(enemy, amount)


func _haunt(from: Enemy, amount: float) -> void:
	var skull := Projectile.new()
	skull.shape = Projectile.Shape.SKULL
	skull.color = Color(0.75, 1.0, 0.7)
	skull.matter = Matter.Kind.DEATH
	skull.size = 0.35
	skull.velocity = Vector3.UP * 9.0
	skull.homing = 7.0
	skull.lifetime = 3.0
	skull.target_mask = Layers.ENEMIES
	skull.impact = func(_point: Vector3, collider: Object) -> void:
		if collider is Enemy:
			_echo(collider, amount)
	skull.launch(_context.world(), from.center() + Vector3.UP * (from.data.height * 0.6 + 0.5))


func _afflict(
	enemy: Enemy, kind: StatusEffect.Kind, seconds: float, strength: float, amount: float
) -> void:
	var effect := StatusEffect.new()
	effect.kind = kind
	effect.duration = seconds
	effect.strength = strength
	enemy.status.apply(effect, amount)
