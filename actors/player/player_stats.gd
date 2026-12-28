class_name PlayerStats
extends Node
## Базовые характеристики. Растут от использования: бьёшь когтями, крепнут когти.
## К росту внутри забега прибавляются постоянные улучшения из профиля.

signal leveled(kind: Kind, level: int)

enum Kind { CLAWS, VITALITY, AGILITY, SORCERY }

const TITLES := {
	Kind.CLAWS: "Когти",
	Kind.VITALITY: "Живучесть",
	Kind.AGILITY: "Ловкость",
	Kind.SORCERY: "Колдовство",
}
const COLORS := {
	Kind.CLAWS: Color(1.0, 0.3, 0.3),
	Kind.VITALITY: Color(0.4, 1.0, 0.45),
	Kind.AGILITY: Color(0.35, 0.8, 1.0),
	Kind.SORCERY: Color(0.75, 0.45, 1.0),
}
const MAX_LEVEL := 50
const HEALTH_PER_LEVEL := 8.0
## Во сколько раз сильнее удар в открытую жилу.
const CRITICAL_SCALE := 3.0

@export var first_step := 12.0
@export var step_growth := 1.16

var _levels: Dictionary[Kind, int] = {}
var _experience: Dictionary[Kind, float] = {}

@onready var _player: Player = owner


func _init() -> void:
	for kind: Kind in Kind.values():
		_levels[kind] = 0
		_experience[kind] = 0.0


func level(kind: Kind) -> int:
	return _levels[kind]


## Доля пути до следующего уровня.
func progress(kind: Kind) -> float:
	return _experience[kind] / _step(kind)


func train(kind: Kind, amount: float) -> void:
	if _levels[kind] >= MAX_LEVEL:
		return
	_experience[kind] += amount
	while _experience[kind] >= _step(kind) and _levels[kind] < MAX_LEVEL:
		_experience[kind] -= _step(kind)
		_levels[kind] += 1
		if kind == Kind.VITALITY:
			_player.health.raise_maximum(HEALTH_PER_LEVEL)
		leveled.emit(kind, _levels[kind])


func claw_scale() -> float:
	return 1.0 + _levels[Kind.CLAWS] * 0.12 + Profile.bonus(UpgradeData.Effect.CLAWS)


## Когти удлиняются, но медленно.
func claw_reach() -> float:
	return minf(_levels[Kind.CLAWS] * 0.04, 1.2)


func speed_scale() -> float:
	return 1.0 + minf(_levels[Kind.AGILITY] * 0.015, 0.45) + Profile.bonus(UpgradeData.Effect.SPEED)


func jump_scale() -> float:
	return 1.0 + minf(_levels[Kind.AGILITY] * 0.008, 0.25)


func spell_scale() -> float:
	return 1.0 + _levels[Kind.SORCERY] * 0.06 + Profile.bonus(UpgradeData.Effect.SPELLS)


## Удар вампира по врагу. Босс и открытая жила получают больше.
func blow(enemy: Enemy, amount: float, push: Vector3, from: Vector3) -> Hit:
	if enemy is Boss:
		amount *= 1.0 + Profile.bonus(UpgradeData.Effect.BOSS_HUNTER)
	var is_critical := randf() < Profile.bonus(UpgradeData.Effect.CRITICAL)
	var hit := Hit.new(amount * (CRITICAL_SCALE if is_critical else 1.0), push, from)
	hit.is_critical = is_critical
	return hit


## Во сколько раз быстрее перезаряжаются способности.
func recharge_scale() -> float:
	return (
		1.0 + minf(_levels[Kind.SORCERY] * 0.012, 0.4) + Profile.bonus(UpgradeData.Effect.RECHARGE)
	)


func _step(kind: Kind) -> float:
	return first_step * pow(step_growth, _levels[kind])
