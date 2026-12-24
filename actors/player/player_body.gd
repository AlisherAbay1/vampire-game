class_name PlayerBody
extends Node
## Временные превращения тела и силы, которые вырываются с ударами.
## Облики складываются, поэтому остальные спрашивают здесь, каков вампир сейчас.

signal changed

## Доля урона силы, которая вырывается с последним ударом серии.
const FINISHER_SHARE := 0.5
const EXTRA_BLOW_SHARE := 0.45
const EXTRA_BLOW_DELAY := 0.09
## Такой путь великан проходит за шаг.
const STRIDE := 3.4
const SOAR_SPEED := 8.0
const GLIDE_SHARE := 0.3


## Облик, который держится на вампире.
class Worn:
	var form: BodyForm
	var essences: Array[AbilityData] = []
	var context: CastContext
	var time_left := 0.0


## Сила, которая ждёт завершающего удара.
class Channel:
	var delivery: AbilityDelivery
	var context: CastContext
	var time_left := 0.0


var _worn: Array[Worn] = []
var _channels: Array[Channel] = []
var _walked := 0.0

@onready var _player: Player = owner


func _physics_process(delta: float) -> void:
	for worn in _worn:
		worn.time_left -= delta
	for channel in _channels:
		channel.time_left -= delta
	_channels = _channels.filter(func(channel: Channel) -> bool: return channel.time_left > 0.0)
	var left := _worn.filter(func(worn: Worn) -> bool: return worn.time_left > 0.0)
	if left.size() != _worn.size():
		_worn = left
		changed.emit()
	_stomp(delta)


func take_form(
	form: BodyForm, essences: Array[AbilityData], context: CastContext, seconds: float
) -> void:
	_worn = _worn.filter(func(worn: Worn) -> bool: return worn.form != form)
	var worn := Worn.new()
	worn.form = form
	worn.essences = essences
	worn.context = context
	worn.time_left = seconds
	_worn.append(worn)
	_player.buffs.apply(form.id, seconds, form.speed, form.damage)
	if form.wings:
		Guardian.surround(_player, Guardian.Kind.DEMON, seconds, context.color(), context.accent())
	changed.emit()


## Груз силы вырывается сразу, а потом с последним ударом каждой серии.
func channel(delivery: AbilityDelivery, context: CastContext, seconds: float) -> void:
	if delivery.payload.is_empty():
		return
	_channels = _channels.filter(
		func(known: Channel) -> bool: return known.context.ability != context.ability
	)
	var added := Channel.new()
	added.delivery = delivery
	added.context = context
	added.time_left = seconds
	_channels.append(added)
	for part in delivery.payload:
		part.cast(context.again(part))


func has_form(id: StringName) -> bool:
	return _worn.any(func(worn: Worn) -> bool: return worn.form.id == id)


func forms() -> Array[BodyForm]:
	var result: Array[BodyForm] = []
	for worn in _worn:
		result.append(worn.form)
	return result


## Всё прошло: вампир снова в своём теле.
func revert() -> void:
	_worn.clear()
	_channels.clear()
	changed.emit()


# --- Каков вампир сейчас ---


func height() -> float:
	return _product(&"height")


func jump() -> float:
	return _product(&"jump")


func hurt() -> float:
	return _product(&"hurt")


func reach() -> float:
	return _product(&"reach")


func haste() -> float:
	return _product(&"haste")


func dodges() -> bool:
	return _worn.any(func(worn: Worn) -> bool: return randf() < worn.form.dodge)


func has_wings() -> bool:
	return _worn.any(func(worn: Worn) -> bool: return worn.form.wings)


func extra_pairs() -> int:
	var pairs := 0
	for worn in _worn:
		pairs += worn.form.extra_pairs
	return pairs


## Насколько дальше обычного вытягиваются руки.
func stretch() -> float:
	var longest := 0.0
	for worn in _worn:
		longest = maxf(longest, worn.form.stretch)
	return longest


## Чем вампир бьёт без оружия. Последнее превращение важнее.
func claws(usual: WeaponData) -> WeaponData:
	var result := usual
	for worn in _worn:
		if worn.form.claws:
			result = worn.form.claws
	return result


## Чем покрыта кожа, null значит, что она обычная. Чужая природа важнее собственной.
func coat() -> ShaderMaterial:
	var result: ShaderMaterial = null
	var foreign := false
	for worn in _worn:
		var form := worn.form
		if not worn.essences.is_empty():
			result = MatterCoat.material(worn.essences[0], worn.essences[-1])
			foreign = true
		elif form.coat != Matter.Kind.AUTO and not foreign:
			result = MatterCoat.painted(form.coat, form.coat_color, form.coat_accent)
	if result:
		result.set_shader_parameter(&"detail", MatterCoat.NEAR_DETAIL)
	return result


## Крылья держат в воздухе: вверх, пока зажат прыжок, иначе плавно вниз.
func glide(rising: bool, delta: float) -> void:
	var wanted := SOAR_SPEED if rising else maxf(_player.velocity.y, -4.0)
	if rising or _player.velocity.y < -4.0:
		_player.velocity.y = move_toward(_player.velocity.y, wanted, delta * 40.0)


## Лишние руки бьют следом за главной.
func repeat_blow(blow: Callable) -> void:
	for i in extra_pairs():
		var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_interval(EXTRA_BLOW_DELAY * (i + 1))
		tween.tween_callback(blow.bind(EXTRA_BLOW_SHARE))


func _product(property: StringName) -> float:
	var result := 1.0
	for worn in _worn:
		result *= worn.form.get(property)
	return result


## Завершающий удар серии выпускает всё, что вложено в оружие и тело.
func release() -> void:
	for channel in _channels:
		for part in channel.delivery.payload:
			part.cast(channel.context.again(part, FINISHER_SHARE))


func _stomp(delta: float) -> void:
	if not _player.is_on_floor():
		return
	_walked += Vector2(_player.velocity.x, _player.velocity.z).length() * delta
	if _walked < STRIDE:
		return
	_walked = 0.0
	_shake_ground(1.0)


## Прыжок великана бьёт сильнее шага.
func land(fall_speed: float) -> void:
	_shake_ground(clampf(fall_speed * 0.16, 1.0, 2.5))


func _shake_ground(force: float) -> void:
	for worn in _worn:
		var form := worn.form
		if form.stomp_radius <= 0.0:
			continue
		var at := _player.global_position
		var radius := form.stomp_radius * sqrt(force)
		Fx.dust(_player.get_parent(), at, radius * 0.5, Blast.DUST)
		Fx.shockwave(_player.get_parent(), at, worn.context.color(), radius)
		_player.head.shake(0.12 * force)
		worn.context.strike_area(at, radius, form.stomp_share * force, 7.0)
