class_name FusionReaction
extends Resource
## Реакция двух стихий: добавляет слиянию то, чего не было ни в одной из частей.

const DIRECTORY := "res://abilities/fusion/reactions/"

static var _all: Array[FusionReaction] = []

@export var first := AbilityData.Element.FIRE
@export var second := AbilityData.Element.WATER
@export var title := ""
@export var description := ""
## Сила стратегии считается от урона всего слияния.
@export var delivery: AbilityDelivery
@export var statuses: Array[StatusEffect] = []


## Реакция этой пары или null, если стихия одна и та же.
static func between(a: AbilityData.Element, b: AbilityData.Element) -> FusionReaction:
	for reaction in all():
		if reaction._fits(a, b):
			return reaction
	return null


static func all() -> Array[FusionReaction]:
	if _all.is_empty():
		for file in ResourceLoader.list_directory(DIRECTORY):
			_all.append(load(DIRECTORY + file))
	return _all


func _fits(a: AbilityData.Element, b: AbilityData.Element) -> bool:
	return (a == first and b == second) or (a == second and b == first)
