class_name Conquest
extends Node
## Захват места. В пяти районах горят печати владыки, у каждой своё испытание и свой дар,
## а порядок выбирает игрок. Сломаны все, и владыка спускается к престолу в середине места.
## Кто его свергнет, тому достанется земля.

## Испытание началось или кончилось, район взят, сменилась глава.
signal changed
## Район взят, его дар уже у вампира.
signal claimed(district: District)
## Земля покорена, самое время показать итог.
signal won

enum Phase { SEALS, THRONE, FINALE, WON }

const TRIALS: Dictionary[DistrictData.Kind, GDScript] = {
	DistrictData.Kind.HOLD: preload("res://session/conquest/trials/hold_trial.gd"),
	DistrictData.Kind.NESTS: preload("res://session/conquest/trials/nests_trial.gd"),
	DistrictData.Kind.HUNT: preload("res://session/conquest/trials/hunt_trial.gd"),
	DistrictData.Kind.CHASE: preload("res://session/conquest/trials/chase_trial.gd"),
	DistrictData.Kind.RESCUE: preload("res://session/conquest/trials/rescue_trial.gd"),
	DistrictData.Kind.FEAST: preload("res://session/conquest/trials/feast_trial.gd"),
}
## Печать просыпается, если постоять так близко столько секунд: мимо можно пробежать.
const WAKE_REACH := 5.0
const WAKE_TIME := 0.9
## После неудачи надо отойти настолько, чтобы попробовать снова.
const REARM_REACH := 10.0
## Кто ушёл так далеко и не вернулся, испытание бросил.
const ABANDON_REACH := 90.0
const ABANDON_TIME := 12.0
## Дыхание спустя взятый район: доля здоровья.
const HEALING := 0.35
const LOOT := 40
const LOOT_PER_RANK := 25
const LAND_LOOT := 400
const LAND_LOOT_PER_LAND := 150
## Взятая печать ставит на колени всех вокруг.
const AWE_REACH := 30.0
const TRIAL_PRESSURE := 1.35
## Во взятом районе спокойнее: там источник крови и можно отдышаться.
const HOME_PRESSURE := 0.5
const HOME_REACH := 26.0
## Насколько небо алеет, когда взяты все районы, и насколько светлеет, пока жив владыка.
const DUSK := 0.45
const DAWN := 0.75
## Сколько владыка спускается и сколько длится торжество до итогового окна.
const DESCENT_TIME := 3.2
const TRIUMPH_TIME := 3.5
## Престол стоит там, где вампир начинает забег: в каждом месте здесь просторно.
const THRONE := Vector3(0, 0, 3)

@export var city: City
@export var player: Player
@export var session: GameSession
@export var director: HuntDirector
@export var atmosphere: Atmosphere

## Выключенный захват не начинает испытаний. Нужен проверкам и репетиции.
var active := true
var phase := Phase.SEALS
var districts: Array[District] = []
## Испытание, которое идёт сейчас, и его район.
var trial: Trial
var contested: District
var throne: Seal
var overlord: Boss
var companion: Companion

var _waking := 0.0
var _away := 0.0
var _location: LocationData


func _ready() -> void:
	_location = Router.location
	for data in _location.districts:
		districts.append(District.new(data, _raise_seal(city.crossing(data.crossing))))
	throne = _raise_seal(THRONE)
	throne.visible = false
	EventBus.boss_appeared.connect(_refresh_seals.unbind(1))
	EventBus.boss_stage_changed.connect(_on_stage_changed)
	EventBus.boss_defeated.connect(_on_boss_defeated)


func _physics_process(delta: float) -> void:
	if not active or player.is_dead():
		return
	if trial:
		_watch_deserter(delta)
	elif phase == Phase.SEALS and not session.is_boss_fight():
		_wake_seals(delta)
	elif phase == Phase.THRONE and _is_called(throne, delta):
		_call_overlord()
	director.pressure = _pressure()


func taken() -> int:
	return districts.reduce(
		func(count: int, district: District) -> int: return count + int(district.is_taken), 0
	)


## Сломать печать сразу, не проходя испытания. Так делает победа в нём.
func take(district: District) -> void:
	district.is_taken = true
	_end_trial()
	district.seal.shatter()
	var boon := district.data.boon
	Profile.bless(boon.effect, boon.amount)
	session.gain(LOOT + LOOT_PER_RANK * taken())
	player.health.heal(player.health.maximum * HEALING)
	_strike_awe(district.place(), AWE_REACH)
	EventBus.seal_broken.emit(district.place())
	claimed.emit(district)
	atmosphere.tint(Seal.BLOOD, DUSK * taken() / districts.size())
	if taken() == districts.size():
		_open_throne()
	_refresh_seals()


## Начинает испытание этого района.
func challenge(district: District) -> void:
	contested = district
	trial = TRIALS[district.data.trial].new()
	trial.setup(director, taken(), district.failures)
	trial.position = district.place()
	trial.won.connect(take.bind(district))
	trial.lost.connect(_fail)
	if trial is RescueTrial:
		(trial as RescueTrial).freed.connect(_welcome)
	session.is_boss_held = true
	_away = 0.0
	player.get_parent().add_child(trial)
	EventBus.notice.emit("%s. %s" % [district.data.title, trial.goal()], Seal.GOLD)
	Sound.play(&"trial", district.place())
	_refresh_seals()


func _raise_seal(at: Vector3) -> Seal:
	var seal := Seal.create(at)
	add_child(seal)
	return seal


func _wake_seals(delta: float) -> void:
	for district in districts:
		if district.is_taken:
			continue
		if district.is_spent:
			district.is_spent = _gap_to(district.seal) < REARM_REACH
		elif _gap_to(district.seal) < WAKE_REACH:
			if _is_called(district.seal, delta):
				challenge(district)
			return
	_waking = 0.0


## Вампир достаточно постоял у печати.
func _is_called(seal: Seal, delta: float) -> bool:
	_waking = _waking + delta if _gap_to(seal) < WAKE_REACH else 0.0
	if _waking < WAKE_TIME:
		return false
	_waking = 0.0
	return true


func _gap_to(seal: Seal) -> float:
	return seal.global_position.distance_to(player.global_position)


func _watch_deserter(delta: float) -> void:
	_away = _away + delta if _gap_to(contested.seal) > ABANDON_REACH else 0.0
	if _away > ABANDON_TIME:
		_fail("Ты ушёл слишком далеко")


func _fail(why: String) -> void:
	contested.failures += 1
	contested.is_spent = true
	EventBus.notice.emit("%s. Отойди от печати и попробуй снова" % why, Seal.GOLD)
	Sound.play(&"trial_lost")
	_end_trial()
	_refresh_seals()


func _end_trial() -> void:
	if trial:
		trial.dismiss()
	trial = null
	contested = null
	session.is_boss_held = phase == Phase.THRONE


func _pressure() -> float:
	if trial:
		return TRIAL_PRESSURE
	var is_home := districts.any(
		func(district: District) -> bool:
			return district.is_taken and _gap_to(district.seal) < HOME_REACH
	)
	return HOME_PRESSURE if is_home else 1.0


func _refresh_seals() -> void:
	for district in districts:
		if district.is_taken:
			continue
		if district == contested:
			district.seal.mood = Seal.Mood.BUSY
		elif trial or session.is_boss_fight():
			district.seal.mood = Seal.Mood.ASLEEP
		else:
			district.seal.mood = Seal.Mood.WAITING
	changed.emit()


func _welcome(at: Vector3) -> void:
	companion = Companion.create(player, session, at)
	add_child(companion)


## Все, кто видел чудо, падают на колени: их можно выпить.
func _strike_awe(at: Vector3, reach: float) -> void:
	for enemy in Targeting.in_radius(get_tree(), at, reach):
		if enemy is not Boss and enemy.is_vulnerable() and not enemy.data.is_rooted():
			enemy.exhaust()


func _open_throne() -> void:
	phase = Phase.THRONE
	# Последняя печать могла сломаться, пока за углом ждал обычный босс: он уже не выйдет.
	session.is_boss_held = true
	throne.visible = true
	EventBus.notice.emit("Печати сломаны. Владыка ждёт у престола", Seal.GOLD)


## Небо раскрывается, и спустя несколько секунд владыка уже здесь.
func _call_overlord() -> void:
	phase = Phase.FINALE
	throne.mood = Seal.Mood.BUSY
	changed.emit()
	EventBus.notice.emit("Небо светлеет: он идёт", Seal.GOLD)
	Sound.play(&"trial")
	atmosphere.tint(Seal.GOLD, DAWN * 0.5, DESCENT_TIME)
	var world := player.get_parent()
	for i in 3:
		Fx.runes(world, throne.global_position, Seal.GOLD, Color.WHITE, 6.0 + 3.0 * i, DESCENT_TIME)
	var descent := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	descent.tween_callback(_bring_overlord).set_delay(DESCENT_TIME)


func _bring_overlord() -> void:
	throne.visible = false
	Fx.pillar(player.get_parent(), throne.global_position, Seal.GOLD, Color.WHITE, 5.0, 60.0)
	Fx.shockwave(player.get_parent(), throne.global_position, Seal.GOLD, 24.0)
	overlord = director.spawner.spawn_overlord(
		_location.overlord, throne.global_position, Profile.lands()
	)
	changed.emit()


## С каждым обликом владыки рассвет ближе.
func _on_stage_changed(boss: Boss) -> void:
	if boss == overlord:
		atmosphere.tint(Seal.GOLD, DAWN * (boss.stage + 1.0) / boss.stage_count())


func _on_boss_defeated(boss: Boss) -> void:
	if phase == Phase.FINALE and boss == overlord:
		_conquer()
	else:
		_refresh_seals()


func _conquer() -> void:
	phase = Phase.WON
	session.gain(LAND_LOOT + LAND_LOOT_PER_LAND * Profile.lands())
	Profile.conquer(_location.id)
	session.is_boss_held = false
	throne.visible = true
	throne.shatter()
	atmosphere.tint(Seal.BLOOD, DUSK)
	_strike_awe(player.global_position, INF)
	EventBus.land_taken.emit()
	changed.emit()
	var triumph := create_tween()
	triumph.tween_callback(_announce_victory).set_delay(TRIUMPH_TIME)


## Погибший в миг торжества землю уже взял, но итог увидит обычный.
func _announce_victory() -> void:
	if not player.is_dead():
		won.emit()
