class_name Allegiance
extends Node
## На чьей стороне существо и с кем оно дерётся. Враги идут на вампира и его слуг,
## воскрешённые слуги и околдованные бросаются на врагов.

const THRALLS := &"allies"
const THRALL_AURA := Color(0.25, 1.0, 0.5)
## Призванный зверь и так ни на кого не похож, кромка его цвета не забивает.
const CALLED_SHADE := 0.75
const CHARM_AURA := Color(1.0, 0.1, 0.35)
const LOOK_TIME := 0.5
const SIGHT := 38.0
## Ослабленных слуги оставляют хозяину и берутся за них последними.
const WEAK_PENALTY := 15.0
## Околдованный бьёт своих сильнее, чем бил бы вампира: у монстров больше здоровья.
const CHARMED_POWER := 3.0
## Приманка кажется врагам во столько раз ближе, чем есть.
const LURE := 0.25
## Отстав сильнее, слуга возникает рядом с хозяином.
const LEASH := 32.0

var is_thrall := false
## Злит врагов: они бросаются на него раньше, чем на вампира.
var is_lure := false
## Сколько секунд слуга ещё прослужит.
var time_left := INF
var power := 1.0

var _look_left := 0.0

@onready var _body: Enemy = owner


## Поднимает существо на службу вампиру.
func enthrall(seconds: float, strength: float) -> void:
	is_thrall = true
	time_left = seconds
	power = strength
	_body.remove_from_group(&"enemies")
	_body.add_to_group(THRALLS)
	_body.collision_layer = Layers.ALLIES
	_body.collision_mask = Layers.WORLD | Layers.ENEMIES | Layers.ALLIES
	_body.drop_habits()
	_body.model.set_aura(aura())
	_look_left = 0.0


func update(delta: float) -> void:
	if is_thrall:
		time_left -= delta
		if time_left <= 0.0 and _body.is_alive():
			_body.perish()
	_look_left -= delta
	if _look_left <= 0.0 or not _is_fit(_body.target):
		_look_left = LOOK_TIME
		_body.target = _nearest_monster() if fights_monsters() else _nearest_prey()
		if is_escorting():
			_keep_up()


func is_charmed() -> bool:
	return _body.status.has(StatusEffect.Kind.CHARM)


func fights_monsters() -> bool:
	return is_thrall or is_charmed()


## Рядом нет врагов, слуга просто идёт за хозяином.
func is_escorting() -> bool:
	return fights_monsters() and _body.target is Player


## Служит до конца ночи, а не отмеренный срок.
func is_eternal() -> bool:
	return is_thrall and time_left == INF


func damage_scale() -> float:
	return power * (CHARMED_POWER if is_charmed() else 1.0)


## Слои тех, в кого летят снаряды существа.
func foe_mask() -> int:
	return Layers.ENEMIES if fights_monsters() else Layers.PLAYER | Layers.ALLIES


func aura() -> Color:
	if is_thrall:
		return THRALL_AURA.darkened(CALLED_SHADE) if _body.data.is_called else THRALL_AURA
	return CHARM_AURA if is_charmed() else Color.TRANSPARENT


func _keep_up() -> void:
	var master := _master()
	if _body.data.is_rooted() or _body.global_position.distance_to(master.global_position) < LEASH:
		return
	var place := master.global_position + master.global_basis.z * 3.0
	_body.global_position = Surface.below(_body.get_world_3d(), place) + Vector3.UP * 0.1
	_body.rise_from_ground()


func _is_fit(target: Variant) -> bool:
	return is_instance_valid(target) and not target.is_dead()


func _nearest_monster() -> Actor:
	var best: Actor = null
	var best_score := SIGHT
	for enemy in Targeting.all(get_tree()):
		if enemy == _body or enemy.is_dead():
			continue
		var score := enemy.global_position.distance_to(_body.global_position)
		if enemy.can_be_absorbed():
			score += WEAK_PENALTY
		if score < best_score:
			best = enemy
			best_score = score
	return best if best else _master()


## Вампир или слуга, который заметно ближе него.
func _nearest_prey() -> Actor:
	var best: Actor = _master()
	var best_score := best.global_position.distance_to(_body.global_position) * 0.8
	for thrall in Targeting.thralls(get_tree()):
		var score := thrall.global_position.distance_to(_body.global_position)
		if thrall.allegiance.is_lure:
			score *= LURE
		if score < best_score and not thrall.is_dead():
			best = thrall
			best_score = score
	return best


func _master() -> Player:
	return _body.spawner.player
