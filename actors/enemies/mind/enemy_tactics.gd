class_name EnemyTactics
extends Node
## Где врагу быть прямо сейчас: бежать к жертве, обходить её, ждать своей очереди, держать
## расстояние или спасаться. Как именно двигаться, знает EnemyMover, что знает толпа, хранит
## PackMind, а что враг любит и чего боится, написано в его нраве (Temper).

enum Plan {
	## К жертве самой короткой дорогой.
	RUSH,
	## Чужими улицами ей за спину.
	FLANK,
	## Вокруг жертвы, пока бьют другие.
	CIRCLE,
	## На своём расстоянии, вбок между выстрелами.
	KEEP,
	## Прочь, лицом к жертве.
	BACK,
	FLEE,
}

const THINK_TIME := 0.24
## Доля обычной скорости.
const HASTE: Dictionary[Plan, float] = {
	Plan.CIRCLE: 0.6, Plan.KEEP: 0.55, Plan.BACK: 0.7, Plan.FLEE: 1.15
}
## Кому и так не тесно, тот то прохаживается, то стоит и смотрит.
const IDLE_HASTE := 0.35
const IDLE_SHARE := 0.4
## Выбрав сторону, держится её хотя бы столько секунд, чтобы не метаться.
const SIDE_TIME := 1.6
## Осторожный пятится от вампира вполовину медленнее, чем подходит: его можно догнать.
const WARINESS := 0.5
## На столько дальше своего удара стоит тот, кто ждёт очереди.
const RING_GAP := 0.6
const RING_SPREAD := 1.6
## Столько секунд есть у получившего очередь, чтобы добежать и ударить.
const LUNGE_TIME := 1.5
const LUNGE_HASTE := 1.25
## Очередь не дали: спросит снова через столько секунд.
const ASK_AGAIN := 0.12
## После удара место в очереди ещё мгновение занято: удары не сливаются в один.
const AFTERGLOW := 0.12
const ANGER_TIME := 1.2
## Дальше этого отходить незачем.
const SAFE := 11.0
const CAUTION_TIME := 2.2
## Отходит не дольше этого, потом столько же секунд стоит: бегущего спиной вперёд можно поймать.
const LONGEST_BACK := 2.2
const FLANK_FROM := 14.0
const FLANK_TO := 52.0
## Убегающего обходят и вблизи: догонять по прямой бесполезно.
const CUT_OFF_FROM := 7.0
const FLANK_TIME := 11.0
const FLANK_REST := 9.0
const FLANK_TRIES := 8
## Вампир ушёл от места обхода дальше этого, и обход потерял смысл.
const FLANK_LOST := 26.0
## Вблизи, видя жертву, идёт прямо, без поиска дороги. Упёрся, значит, дорога всё-таки нужна.
const STRAIGHT := 11.0
const BUMP_TIME := 1.5
const DODGE_SPEED := 13.0
const DODGE_REST := 5.5
const FRIGHT_MIN := 1.6
const FRIGHT_MAX := 2.8
const FRIGHT_REST := 11.0
## Вокруг дома, на крышу которого не забраться, стоят вот так далеко друг от друга и от стен.
const SIEGE_RING := 9.0
const SIEGE_SPREAD := 6.0
## Ниже этого жертва не на крыше, а на ступеньках или в прыжке.
const ROOF := 4.5
## Хитрость глупой толпы в начале охоты.
const SIMPLEST := 0.5

var plan := Plan.RUSH

var _think_left := randf() * THINK_TIME
## С какой стороны обходит жертву, 1 или -1.
var _side := 1.0 if randf() < 0.5 else -1.0
var _side_left := 0.0
## У каждого своё место в ожидании, чтобы толпа не стояла ровным кругом.
var _share := randf()
var _is_settled := true
var _is_strolling := false
var _bump_left := 0.0
var _back_left := 0.0
var _back_time := 0.0
var _anger_left := 0.0
var _fright_left := 0.0
var _fright_rest := 0.0
var _dodge_rest := randf() * 2.0
var _was_cautious := false
var _way_round := Vector3.ZERO
var _flank_left := 0.0
var _flank_rest := 0.0
var _flank_tries := 0

@onready var _body: Enemy = owner
@onready var _mind: PackMind = _body.spawner.mind


## Охотится ли на вампира с умом. Слуги, боссы, прикованные и те, кого отвлекла приманка,
## дерутся просто.
func is_hunting() -> bool:
	return (
		_temper() != null
		and _body.target is Player
		and not _body.allegiance.fights_monsters()
		and not _body.data.is_rooted()
	)


## Можно ли ударить сейчас. Бьют по очереди, зато остальные не стоят зря.
func may_strike(attack: EnemyAttack) -> bool:
	if not is_hunting() or _body.is_quarry:
		return true
	if plan == Plan.FLEE or plan == Plan.FLANK:
		return false
	if not attack.is_harmful():
		return true
	var time := attack.windup + attack.aftermath() + AFTERGLOW
	if _mind.take_turn(_body, _turn_for(attack), time, _anger_left > 0.0):
		return true
	_body.attack_cooldown = ASK_AGAIN
	return false


## Враг ударил: место в очереди свободно, а осторожный отходит.
func on_struck(attack: EnemyAttack) -> void:
	if not is_hunting() or not attack.is_harmful():
		return
	_mind.take_turn(_body, _turn_for(attack), attack.aftermath() + AFTERGLOW)
	if attack.is_close() and attack.followup == null:
		_back_left = _temper().retreat * _wit()


func on_hurt() -> void:
	_anger_left = ANGER_TIME
	var temper := _temper()
	if temper and not _was_cautious and _body.health.share() < temper.caution:
		_was_cautious = true
		_back_left = CAUTION_TIME


## Увидел страшное. awe: во сколько раз оно страшнее обычного.
func frighten(awe: float) -> void:
	if _fright_rest > 0.0 or not is_hunting() or _body.is_quarry:
		return
	if randf() < _temper().fear * awe:
		_fright_rest = FRIGHT_REST
		_fright_left = randf_range(FRIGHT_MIN, FRIGHT_MAX)
		_think_left = 0.0
		EventBus.enemy_frightened.emit(_body)


## Отскакивает от летящего. way: куда летит, aside: насколько враг в стороне от этого пути.
func sidestep(way: Vector3, aside: Vector3) -> bool:
	if _dodge_rest > 0.0 or not is_hunting() or _body.status.is_immobilized():
		return false
	if not _body.states.is_in(&"Chase") or randf() > _temper().dodging * _wit():
		return false
	_dodge_rest = DODGE_REST
	var out := way.cross(Vector3.UP).normalized()
	_body.mover.dash(out * (DODGE_SPEED if aside.dot(out) > 0.0 else -DODGE_SPEED))
	Fx.dust(_body.get_parent(), _body.global_position, _body.data.radius * 2.0, Blast.DUST)
	return true


## Как сместится жертва за секунду, по мнению врага. Догадка бывает и неверной.
func foresight() -> Vector3:
	if not is_hunting():
		return Vector3.ZERO
	return _mind.prey_motion() * _temper().lead * _wit() * randf_range(0.5, 1.0)


## Один шаг без удара. Вызывает Chase.
func move(distance: float, delta: float) -> void:
	_wane(delta)
	if not is_hunting() or _is_aloft():
		_go_straight(distance, delta)
		return
	_think_left -= delta
	if _think_left <= 0.0:
		_think_left = THINK_TIME
		plan = _choose(distance)
	match plan:
		Plan.RUSH:
			_rush(distance, delta)
		Plan.FLANK:
			_body.mover.travel(_way_round, delta)
		_:
			_sidle(distance, delta)


# --- Решения ---


func _choose(distance: float) -> Plan:
	if _fright_left > 0.0:
		return Plan.FLEE
	if _is_besieging():
		return Plan.CIRCLE if _body.senses.to_target().length() < _ring() + 3.0 else Plan.RUSH
	if plan == Plan.FLANK and not _is_round(distance):
		return Plan.FLANK
	if _back_left > 0.0 and distance < SAFE:
		return Plan.BACK
	_choose_side()
	if _temper().fights_afar():
		return _choose_afar(distance)
	return _choose_close(distance)


func _choose_afar(distance: float) -> Plan:
	if distance > _comfort() or not _body.senses.sees_target():
		return _approach(distance)
	if distance < _temper().near and _back_time < LONGEST_BACK:
		return Plan.BACK
	return Plan.KEEP


func _choose_close(distance: float) -> Plan:
	if distance > _ring() + 1.5 or not _body.senses.sees_target():
		return _approach(distance)
	var close := PackMind.Turn.CLOSE
	if _body.is_quarry or _mind.has_turn(_body, close):
		return Plan.RUSH
	if _body.attack_cooldown < THINK_TIME:
		if _mind.take_turn(_body, close, LUNGE_TIME, _anger_left > 0.0):
			return Plan.RUSH
	return Plan.CIRCLE


## Издали кто-то идёт прямо, а кто-то в обход.
func _approach(distance: float) -> Plan:
	var nearest := CUT_OFF_FROM if _mind.is_prey_running() else FLANK_FROM
	if distance < nearest or distance > FLANK_TO or _flank_rest > 0.0:
		return Plan.RUSH
	if _flank_tries == 0 and randf() > _temper().flanking * _wit():
		_flank_rest = FLANK_REST
		return Plan.RUSH
	# Решился, но разведчик занят: спросит в следующий раз.
	_flank_tries += 1
	if not _mind.can_scout():
		return Plan.RUSH
	_way_round = _mind.find_way_round(_body)
	if _way_round != Vector3.INF:
		_flank_left = FLANK_TIME
		return Plan.FLANK
	if _flank_tries >= FLANK_TRIES:
		_end_flank()
	return Plan.RUSH


## Кончился ли обход: дошёл, опоздал или уже столкнулся с жертвой.
func _is_round(distance: float) -> bool:
	var is_over := (
		_flank_left <= 0.0
		or distance < _ring() + 1.5
		or _body.global_position.distance_to(_way_round) < 3.0
		or _mind.destination().distance_to(_way_round) > FLANK_LOST
	)
	if is_over:
		_end_flank()
	return is_over


func _end_flank() -> void:
	_flank_rest = FLANK_REST
	_flank_tries = 0


## Обходит туда, где своих меньше, а тот, кто прячется, туда, где их больше.
func _choose_side() -> void:
	if _side_left > 0.0:
		return
	var here := _body.global_position
	var side := _mind.emptier_side(here)
	if _temper().hides:
		side = -side
	elif side == 0.0 and _mind.is_crowded(here):
		side = _side
	_side_left = SIDE_TIME * randf_range(0.6, 1.0)
	_is_settled = side == 0.0
	_is_strolling = randf() < IDLE_SHARE
	if side != 0.0:
		_side = side


# --- Движение ---


## Просто идёт и ждёт на месте, когда достаёт: так дерутся боссы и слуги.
func _go_straight(distance: float, delta: float) -> void:
	if _body.senses.in_attack_range(distance):
		_body.face(_body.senses.to_target(), delta * 10.0)
		_body.mover.hover()
	else:
		_body.mover.approach(delta)


func _rush(distance: float, delta: float) -> void:
	var to := _body.senses.to_target()
	if distance <= _reach() * 0.8 and _body.senses.sees_target():
		_body.face(to, delta * 10.0)
		_body.mover.hover()
	elif distance < STRAIGHT and _bump_left <= 0.0 and _body.senses.sees_target():
		var is_lunging := _mind.has_turn(_body, PackMind.Turn.CLOSE)
		_body.face(to, delta * 8.0)
		_body.mover.step(to.normalized(), LUNGE_HASTE if is_lunging else 1.0, delta)
		if _body.is_on_wall():
			_bump_left = BUMP_TIME
	elif _is_target_on_roof():
		_body.mover.approach(delta)
	else:
		_body.mover.travel(_mind.meeting_point(distance), delta)


## Шаги без дороги, лицом к жертве.
func _sidle(distance: float, delta: float) -> void:
	var away := -_body.senses.to_target().normalized()
	var along := Vector3(-away.z, 0, away.x) * _side
	var haste: float = HASTE[plan]
	var way := along
	match plan:
		Plan.CIRCLE:
			if _is_besieging():
				distance = _body.senses.to_target().length()
			var outward := clampf((_ring() - distance) / 1.5, -1.0, _caution())
			if _is_settled and absf(outward) < 0.4:
				haste = IDLE_HASTE if _is_strolling else 0.0
			way = along + away * outward * 1.5
		Plan.KEEP:
			var middle := (_temper().near + _comfort()) * 0.5
			way = along + away * clampf((middle - distance) / 3.0, -1.0, 1.0)
		Plan.BACK:
			way = away + along * 0.5
			_back_time += delta * 2.0
		Plan.FLEE:
			way = away + along * 0.3
	way = way.limit_length(1.0)
	_body.face(way if plan == Plan.FLEE else -away, delta * 8.0)
	_body.mover.step(way, haste, delta)
	if _body.is_on_wall() and _side_left <= 0.0:
		# Стена: обойдёт с другой стороны и не передумает сразу же.
		_side = -_side
		_side_left = 1.2


func _wane(delta: float) -> void:
	_side_left -= delta
	_bump_left -= delta
	_back_left -= delta
	_back_time = maxf(_back_time - delta, 0.0)
	_anger_left -= delta
	_fright_left -= delta
	_fright_rest -= delta
	_dodge_rest -= delta
	_flank_left -= delta
	_flank_rest -= delta


# --- Сведения ---


func _temper() -> Temper:
	return _body.data.temper


## Глупая толпа в начале охоты хитрит вдвое реже.
func _wit() -> float:
	return lerpf(SIMPLEST, 1.0, _mind.cunning)


## Насколько охотно пятится, дожидаясь очереди.
func _caution() -> float:
	if _is_besieging():
		return 1.0
	return WARINESS if _temper().is_wary else 0.0


static func _turn_for(attack: EnemyAttack) -> PackMind.Turn:
	return PackMind.Turn.CLOSE if attack.is_close() else PackMind.Turn.RANGED


## Насколько далеко враг достаёт вблизи.
func _reach() -> float:
	var reach := 1.5 + _body.data.radius
	for attack in _body.data.attacks:
		if attack.is_close():
			reach = maxf(reach, attack.max_distance)
	return reach


## Где стоит тот, кто ждёт очереди.
func _ring() -> float:
	if _is_besieging():
		return SIEGE_RING + SIEGE_SPREAD * _share
	return _reach() + RING_GAP + RING_SPREAD * _share


## Самое большое расстояние, с которого стрелку удобно бить.
func _comfort() -> float:
	var longest := 0.0
	for attack in _body.data.attacks:
		if attack.is_harmful():
			longest = maxf(longest, attack.max_distance)
	return minf(_temper().far, longest * 0.9)


func _is_target_on_roof() -> bool:
	return _body.target.global_position.y - _body.global_position.y > ROOF


## Жертва на крыше, а забраться туда нечем: лучше разойтись вокруг дома, чем толпиться под ним.
func _is_besieging() -> bool:
	return _is_target_on_roof() and _body.data.travel == EnemyData.Travel.GROUND


## Сам на стене или на крыше: там не до обходов.
func _is_aloft() -> bool:
	return not _body.mover.airborne and not _body.mover.is_near_ground()
