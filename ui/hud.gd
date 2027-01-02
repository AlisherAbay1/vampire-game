class_name Hud
extends CanvasLayer
## Интерфейс в бою: связывает виджеты с игроком и партией.

@export var player: Player
@export var session: GameSession
@export var conquest: Conquest

@onready var _health: HealthBar = $Health
@onready var _abilities: AbilityBar = $Abilities
@onready var _score: Label = $Score
@onready var _hint: Label = $Hint
@onready var _controls: Label = $Controls
@onready var _blood: BloodOverlay = $Blood
@onready var _hits: HitIndicator = $Hits
@onready var _thirst: ThirstBar = $Thirst
@onready var _stats: StatsPanel = $Stats
@onready var _status: StatusLabel = $Status
@onready var _lives: Label = $Lives
@onready var _bat: Label = $Bat
@onready var _rite: Label = $Rite
@onready var _trophy: TrophyBanner = $Trophy
@onready var _conquest: ConquestPanel = $Conquest
@onready var _markers: SealMarkers = $Markers


func _ready() -> void:
	_health.bind(player.health)
	player.absorber.fed.connect(_health.show_gain)
	player.fortitude.shield_changed.connect(_health.show_shield)
	_blood.bind(player)
	_abilities.bind(player.abilities)
	player.abilities.gained.connect(_on_ability_gained)
	player.abilities.matured.connect(_on_ability_matured)
	player.damaged.connect(_on_damaged)
	_thirst.bind(player.thirst)
	_status.bind(player.status)
	_stats.bind(player.stats)
	player.second_life.changed.connect(_show_lives)
	_show_lives(player.second_life.left)
	player.stats.leveled.connect(_on_stat_leveled)
	player.thirst.mood_changed.connect(_on_mood_changed)
	session.score_changed.connect(_refresh_score)
	_conquest.bind(conquest, session)
	_markers.bind(conquest, player)
	conquest.claimed.connect(_on_claimed)
	EventBus.boss_appeared.connect(_announce_boss.bind("На охоту выходит %s"))
	EventBus.boss_stage_changed.connect(_announce_boss.bind("%s!"))
	_refresh_score()
	create_tween().tween_property(_controls, "modulate:a", 0.0, 2.0).set_delay(14.0)


func _process(_delta: float) -> void:
	var target: Enemy = null if player.is_dead() else player.absorber.find_target()
	_hint.visible = target != null
	if target:
		_hint.text = "E: поглотить босса" if target is Boss else "E: поглотить"
	_bat.text = "     ".join([_evasion_state(), _bat_state()] + player.last_drop.state())
	_show_rite()


func _show_lives(left: int) -> void:
	_lives.visible = left > 0
	_lives.text = "Вторых жизней: %d" % left


func _refresh_score() -> void:
	var countdown := "До босса: %d" % session.kills_to_boss()
	if session.is_boss_fight():
		countdown = "Босс рядом"
	elif session.is_boss_waiting():
		countdown = "Босс ждёт"
	_score.text = (
		"Кровь: %s    Побеждено: %s    Поглощено: %s    %s"
		% [
			Amount.brief(session.blood),
			Amount.brief(session.kills),
			Amount.brief(session.absorbed),
			countdown,
		]
	)


func _on_ability_gained(ability: AbilityInstance) -> void:
	if ability.data.is_trophy and not ability.data.is_fusion:
		_trophy.display(ability)
		return
	var message := "Новая сила: %s" % ability.data.title
	if ability.level > 1:
		message = "%s: уровень %d" % [ability.data.title, ability.level]
	EventBus.notice.emit(message, ability.data.color)


func _on_claimed(district: District) -> void:
	var boon := district.data.boon
	var story := "До конца ночи: %s" % boon.summary
	_trophy.announce("%s: район твой" % district.data.title, boon.title, story, Seal.BLOOD)


func _on_ability_matured(ability: AbilityInstance) -> void:
	EventBus.notice.emit("%s: готова к слиянию (Tab)" % ability.data.title, ability.data.color)


## Подсказка обряда: кого поднимет R и сколько осталось времени.
func _show_rite() -> void:
	var necromancer := player.necromancer
	var thralls := necromancer.servants().size()
	_rite.visible = necromancer.is_rite_open() or thralls > 0
	if not necromancer.is_rite_open():
		_rite.text = "Слуги: %d" % thralls
		return
	var soul := necromancer.find_soul()
	var action := "R: воскресить «%s»" % soul.data.title if soul else "Рядом нет павших"
	_rite.text = "%s\nОбряд: %.1f с    Слуги: %d" % [action, necromancer.rite_left, thralls]


func _announce_boss(boss: Boss, format: String) -> void:
	EventBus.notice.emit(format % boss.data.title, boss.data.color)


func _on_damaged(angle: float) -> void:
	_hits.add(angle)


func _on_stat_leveled(kind: PlayerStats.Kind, level: int) -> void:
	EventBus.notice.emit(
		"%s: уровень %d" % [PlayerStats.TITLES[kind], level], PlayerStats.COLORS[kind]
	)


func _on_mood_changed(mood: BloodThirst.Mood) -> void:
	if mood == BloodThirst.Mood.FRENZY:
		EventBus.notice.emit("Ярость! Напейся крови", BloodThirst.COLORS[mood])


func _evasion_state() -> String:
	var charges := player.evasion.charges()
	if charges == 0:
		return "Уклонение через %.1f с" % player.evasion.rest_left
	return "Ctrl: уклонение" if charges == 1 else "Ctrl: уклонение, запас %d" % charges


func _bat_state() -> String:
	if player.motor.is_bat():
		return "F: снова стать собой"
	if player.motor.bat_cooldown_left > 0.0:
		return "Летучая мышь через %d с" % ceili(player.motor.bat_cooldown_left)
	return "F: летучая мышь"
