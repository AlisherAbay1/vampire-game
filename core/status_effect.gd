class_name StatusEffect
extends Resource
## Описание эффекта, который попадание накладывает на цель.

enum Kind { BURN, POISON, BLEED, FREEZE, STUN, SLOW, MIRE, CHARM }

const COLORS := {
	Kind.BURN: Color(1.0, 0.4, 0.05),
	Kind.POISON: Color(0.5, 1.0, 0.15),
	Kind.BLEED: Color(0.9, 0.05, 0.1),
	Kind.FREEZE: Color(0.55, 0.85, 1.0),
	Kind.STUN: Color(1.0, 0.9, 0.4),
	Kind.SLOW: Color(0.6, 0.5, 1.0),
	Kind.MIRE: Color(0.45, 0.35, 0.2),
	Kind.CHARM: Color(1.0, 0.1, 0.35),
}

const TITLES := {
	Kind.BURN: "Горение",
	Kind.POISON: "Яд",
	Kind.BLEED: "Кровотечение",
	Kind.FREEZE: "Заморозка",
	Kind.STUN: "Оглушение",
	Kind.SLOW: "Замедление",
	Kind.MIRE: "Трясина",
	Kind.CHARM: "Очарование",
}

@export var kind := Kind.BURN
@export var duration := 3.0
## Для горения, яда и кровотечения: доля урона попадания в секунду.
## Для замедления и трясины: на сколько падает скорость, от 0 до 1.
@export var strength := 0.2


## Держит ли на месте.
func is_holding() -> bool:
	return kind in [Kind.FREEZE, Kind.STUN]


func is_damaging() -> bool:
	return kind in [Kind.BURN, Kind.POISON, Kind.BLEED]
