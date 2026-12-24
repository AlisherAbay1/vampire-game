class_name Hud
extends CanvasLayer
## Интерфейс в бою: связывает виджеты с игроком и партией.

@export var player: Player
@export var session: GameSession

@onready var _health: HealthBar = $Health
@onready var _abilities: AbilityBar = $Abilities
@onready var _score: Label = $Score
@onready var _hint: Label = $Hint
@onready var _controls: Label = $Controls
@onready var _flash: ColorRect = $Flash
@onready var _hits: HitIndicator = $Hits
@onready var _overlay: ColorRect = $Overlay
@onready var _overlay_text: Label = $Overlay/Text


func _ready() -> void:
	_health.bind(player.health)
	_abilities.bind(player.abilities)
	player.abilities.gained.connect(_on_ability_gained)
	player.damaged.connect(_on_damaged)
	player.died.connect(_on_died)
	session.score_changed.connect(_refresh_score)
	EventBus.boss_appeared.connect(_announce_boss.bind("На охоту выходит %s"))
	EventBus.boss_stage_changed.connect(_announce_boss.bind("%s!"))
	_refresh_score()
	create_tween().tween_property(_controls, "modulate:a", 0.0, 2.0).set_delay(14.0)


func _process(_delta: float) -> void:
	var target: Enemy = null if player.is_dead() else player.absorber.find_target()
	_hint.visible = target != null
	if target:
		_hint.text = "E: поглотить босса" if target is Boss else "E: поглотить"


func show_pause(paused: bool) -> void:
	_overlay.visible = paused
	_overlay_text.text = "Пауза\n\nЩёлкни мышью, чтобы продолжить"


func _refresh_score() -> void:
	_score.text = (
		"Побеждено: %d    Поглощено: %d    До босса: %d"
		% [session.kills, session.absorbed, session.kills_to_boss()]
	)


func _on_ability_gained(ability: AbilityInstance) -> void:
	var message := "Новая сила: %s" % ability.data.title
	if ability.level > 1:
		message = "%s: уровень %d" % [ability.data.title, ability.level]
	EventBus.notice.emit(message, ability.data.color)


func _announce_boss(boss: Boss, format: String) -> void:
	EventBus.notice.emit(format % boss.data.title, boss.data.color)


func _on_damaged(angle: float) -> void:
	_hits.add(angle)
	_flash.color.a = 0.25
	create_tween().tween_property(_flash, "color:a", 0.0, 0.4)


func _on_died() -> void:
	_overlay_text.text = (
		"Вампир повержен\n\nПобеждено: %d    Поглощено: %d\n\nR: начать заново"
		% [session.kills, session.absorbed]
	)
	_overlay.show()
