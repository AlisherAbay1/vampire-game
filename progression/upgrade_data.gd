class_name UpgradeData
extends Resource
## Постоянное улучшение, которое покупают за кровь между забегами.

enum Effect {
	CLAWS,
	HEALTH,
	SPEED,
	SPELLS,
	RECHARGE,
	SLOW_THIRST,
	AIR_JUMPS,
	WALL_TIME,
	BAT_TIME,
	LIFE_STEAL,
	START_ABILITIES,
	REVIVES,
	FEAST,
	COMMUNION,
	EVASIONS,
	CRITICAL,
	BLOOD_SHIELD,
	BOSS_HUNTER,
	RICH_BLOOD,
	HEAD_START,
	BOSS_HEART,
	DEAD_LORD,
	LAST_DROP,
	HUNT_FRENZY,
}
## Молодая кровь делает вампира сильнее, древняя даёт то, чего он раньше не умел.
enum Tier { YOUNG, ANCIENT }

@export var id: StringName
@export var title := ""
@export_multiline var description := ""
@export var effect := Effect.CLAWS
@export var tier := Tier.YOUNG
## Сколько даёт один уровень.
@export var amount := 0.1
@export var max_level := 5
@export var base_cost := 50
@export var cost_growth := 1.7


func cost(level: int) -> int:
	return roundi(base_cost * pow(cost_growth, level) / 5.0) * 5
