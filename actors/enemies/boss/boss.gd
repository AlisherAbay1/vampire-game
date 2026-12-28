class_name Boss
extends Enemy
## Босс. Вместо смерти переходит на следующую стадию.
## После последней его нельзя добить, только поглотить.

const CONTROL_SCALE := 0.3
## Столько секунд после оглушения или заморозки босса нельзя сковать снова.
const CONTROL_REST := 5.0
## При таких долях здоровья стадии босс пускает в ход коронный приём.
const SIGNATURE_SHARES: Array[float] = [0.65, 0.3]
## Во сколько раз короче паузы между ударами: у здорового и у почти побеждённого.
const CALM_TEMPO := 0.8
const FURIOUS_TEMPO := 0.5

@export var boss_data: BossData

var stage := 0

var _guard := BossGuard.new()
## Сколько коронных приёмов стадия уже показала.
var _signatures_shown := 0
var _frenzy_left := 0.0
var _frenzy_power := 1.0


func _ready() -> void:
	data = boss_data.stages[0]
	super()
	status.control_scale = CONTROL_SCALE
	status.control_rest = CONTROL_REST
	attack_cooldown = 1.0
	model.attack(&"roar", 1.0)


func _physics_process(delta: float) -> void:
	_guard.update(delta)
	_frenzy_left -= delta
	super(delta)


func stage_count() -> int:
	return boss_data.stages.size()


func next_stage() -> void:
	stage += 1
	_signatures_shown = 0
	_guard.refill()
	status.clear()
	apply_data(boss_data.stages[stage])
	model.attack(&"roar", 0.9)
	EventBus.boss_stage_changed.emit(self)


func is_vulnerable() -> bool:
	return super() and not states.is_in(&"Transform") and not can_be_absorbed()


func weak_share() -> float:
	return 0.0


func soften(amount: float) -> float:
	return _guard.soften(amount, health.maximum)


## Чем меньше здоровья, тем чаще удары.
func tempo() -> float:
	var pace := lerpf(FURIOUS_TEMPO, CALM_TEMPO, health.share())
	return pace / _frenzy_power if is_frenzied() else pace


func strength() -> float:
	return might * (_frenzy_power if is_frenzied() else 1.0)


func is_frenzied() -> bool:
	return _frenzy_left > 0.0


## На время становится быстрее и бьёт больнее.
func enter_frenzy(seconds: float, power: float) -> void:
	_frenzy_left = seconds
	_frenzy_power = power


func exhaust() -> void:
	status.clear()
	states.transition(&"Transform" if stage < stage_count() - 1 else &"Weakened")


## Цель к этому мигу уже выбрана заново: прежняя могла исчезнуть.
func _react() -> void:
	if _is_signature_due():
		_show_signature()


func _is_signature_due() -> bool:
	return (
		_signatures_shown < SIGNATURE_SHARES.size()
		and stage < boss_data.signatures.size()
		and health.share() <= SIGNATURE_SHARES[_signatures_shown]
		and states.is_in(&"Chase")
		and not target.is_dead()
	)


## Коронный приём нельзя прервать: босс стряхивает с себя всё, что его держало.
func _show_signature() -> void:
	_signatures_shown += 1
	status.clear()
	status.rest()
	states.transition(&"Windup", {"attack": boss_data.signatures[stage]})
