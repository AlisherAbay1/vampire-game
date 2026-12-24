class_name BloodThirst
extends Node
## Жажда крови. Сытый вампир сильнее, голодный слабеет, а на грани впадает в ярость.

signal changed(value: float)
signal mood_changed(mood: Mood)

enum Mood { SATED, CALM, HUNGRY, FRENZY }

const MAXIMUM := 100.0
const BUFF := &"thirst"
const TITLES := {
	Mood.SATED: "Сытость", Mood.CALM: "Жажда", Mood.HUNGRY: "Голод", Mood.FRENZY: "Ярость"
}
const COLORS := {
	Mood.SATED: Color(1.0, 0.15, 0.25),
	Mood.CALM: Color(0.75, 0.1, 0.2),
	Mood.HUNGRY: Color(0.5, 0.35, 0.4),
	Mood.FRENZY: Color(1.0, 0.45, 0.05),
}
## Настроение -> [скорость, урон].
const EFFECTS := {
	Mood.SATED: [1.1, 1.25],
	Mood.CALM: [1.0, 1.0],
	Mood.HUNGRY: [0.92, 0.8],
	Mood.FRENZY: [1.3, 1.8]
}

@export var drain_per_second := 1.0
@export var sated_from := 65.0
@export var hungry_below := 30.0
@export var frenzy_below := 10.0
## Сытый вампир лечится, а ярость сжигает его самого.
@export var sated_healing := 1.5
@export var frenzy_burning := 2.5

var value := 70.0
var mood := Mood.CALM
var active := false

@onready var _player: Player = owner


## Вызывает игрок, когда готовы все его компоненты.
func start() -> void:
	active = true
	_update_mood(true)


func _physics_process(delta: float) -> void:
	if not active or _player.is_dead():
		return
	_set_value(
		value - drain_per_second * (1.0 - Profile.bonus(UpgradeData.Effect.SLOW_THIRST)) * delta
	)
	if mood == Mood.SATED:
		_player.health.heal(sated_healing * delta)
	elif mood == Mood.FRENZY and _player.health.current > 5.0:
		_player.health.damage(frenzy_burning * delta)


func feed(amount: float) -> void:
	_set_value(value + amount)


func share() -> float:
	return value / MAXIMUM


func _set_value(new_value: float) -> void:
	value = clampf(new_value, 0.0, MAXIMUM)
	changed.emit(value)
	_update_mood()


func _update_mood(force := false) -> void:
	var new_mood := Mood.CALM
	if value >= sated_from:
		new_mood = Mood.SATED
	elif value < frenzy_below:
		new_mood = Mood.FRENZY
	elif value < hungry_below:
		new_mood = Mood.HUNGRY
	# Ярость не отпускает, пока вампир не напьётся как следует.
	if mood == Mood.FRENZY and value < hungry_below:
		new_mood = Mood.FRENZY
	if new_mood == mood and not force:
		return
	mood = new_mood
	_player.buffs.apply(BUFF, INF, EFFECTS[mood][0], EFFECTS[mood][1])
	mood_changed.emit(mood)
