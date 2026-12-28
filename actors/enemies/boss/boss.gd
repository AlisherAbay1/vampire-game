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
## Столько идеальных уклонений вампира за стадию выбивают босса из сил.
const PATIENCE := 3
## Через сколько секунд после конца коронного приёма он выдыхается.
const BREATH := 1.0
## Насколько вырастает с каждым рангом и сколько рангов это длится.
const GROWTH := 0.05
const GROWING_RANKS := 5
## Сколько уровней даёт сила первого босса и на сколько больше каждый следующий.
const TROPHY_LEVELS := 3
const TROPHY_LEVELS_PER_RANK := 2
## На сколько больше крови в каждом следующем боссе.
const BLOOD_PER_RANK := 0.35

@export var boss_data: BossData

var stage := 0
## Сколько боссов вампир уже встретил до него: столько приёмов мастерства этот и знает.
var rank := 0
var guard := BossGuard.new()
## Повадки, с которыми он пришёл. Назначает EnemySpawner до выхода босса.
var traits: Array[BossTrait] = []

## Сколько коронных приёмов стадия уже показала.
var _signatures_shown := 0
var _frenzy_left := 0.0
var _frenzy_power := 1.0
var _misses := 0
## Когда выдохнется, отрицательное значит, что не собирается.
var _breath_left := -1.0


func _ready() -> void:
	data = boss_data.stages[0]
	super()
	status.control_scale = CONTROL_SCALE
	status.control_rest = CONTROL_REST
	attack_cooldown = 1.0
	model.attack(&"roar", 1.0)
	for habit in traits:
		adopt(habit)
		habit.on_stage()


func _physics_process(delta: float) -> void:
	guard.update(delta)
	_frenzy_left -= delta
	_tire(delta)
	super(delta)


func apply_data(new_data: EnemyData) -> void:
	super(_seasoned(new_data) if rank > 0 else new_data)


func stage_count() -> int:
	return boss_data.stages.size()


func next_stage() -> void:
	stage += 1
	_signatures_shown = 0
	guard.refill()
	_misses = 0
	_breath_left = -1.0
	status.clear()
	apply_data(boss_data.stages[stage])
	model.attack(&"roar", 0.9)
	for habit in traits:
		habit.on_stage()
	EventBus.boss_stage_changed.emit(self)


func is_vulnerable() -> bool:
	return super() and not states.is_in(&"Transform") and not can_be_absorbed()


func weak_share() -> float:
	return 0.0


func soften(amount: float, hit: Hit = null) -> float:
	return guard.soften(super(amount, hit), health.maximum)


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


## Вампир уклонился в последний миг. Несколько таких промахов, и босс открывается.
func miss() -> void:
	_misses += 1
	if _misses >= PATIENCE:
		collapse()


## Силы кончились: выдохнется, как только закончит начатый удар.
func collapse() -> void:
	_misses = 0
	_breath_left = 0.0


## Сила босса заживляет все раны разом.
func nourishment() -> float:
	return INF


## Босс отдаёт не случайную способность, а собственную силу.
func gift(_inventory: AbilityInventory) -> AbilityData:
	return boss_data.trophy


## Чем опытнее босс, тем больше силы в нём накопилось.
func gift_levels() -> int:
	return TROPHY_LEVELS + rank * TROPHY_LEVELS_PER_RANK


func exhaust() -> void:
	status.clear()
	states.transition(&"Transform" if stage < stage_count() - 1 else &"Weakened")


## Босс с рангом крупнее и знает приёмы, которых не было у первого.
func _seasoned(plain: EnemyData) -> EnemyData:
	var better: EnemyData = plain.duplicate()
	better.attacks = plain.attacks + boss_data.masteries.slice(0, rank)
	better.blood *= 1.0 + BLOOD_PER_RANK * rank
	better.model_scale *= 1.0 + GROWTH * mini(rank, GROWING_RANKS)
	return better


## Босс один, и каждый его шаг на счету.
func _may_skip_step() -> bool:
	return false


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
	var act := boss_data.signatures[stage]
	_breath_left = act.windup + act.aftermath() + BREATH
	states.transition(&"Windup", {"attack": act})


## Выдыхается не посреди удара, а когда снова гонится за жертвой.
func _tire(delta: float) -> void:
	if _breath_left < 0.0:
		return
	_breath_left = maxf(_breath_left - delta, 0.0)
	if _breath_left == 0.0 and states.is_in(&"Chase"):
		_breath_left = -1.0
		states.transition(&"Winded")
