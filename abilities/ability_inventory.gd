class_name AbilityInventory
extends Node
## Изученные способности и то, что лежит в ячейках быстрого доступа.

signal changed
signal gained(ability: AbilityInstance)

const SLOTS := 7

var owned: Dictionary[StringName, AbilityInstance] = {}
## Идентификаторы в ячейках, пустая строка означает пустую ячейку.
var loadout: Array[StringName] = []
var selected := 0


func _init() -> void:
	loadout.resize(SLOTS)
	loadout.fill(&"")


func _physics_process(delta: float) -> void:
	for ability: AbilityInstance in owned.values():
		ability.tick(delta)


## Новая способность занимает свободную ячейку, уже известная растёт в уровне.
func learn(data: AbilityData) -> AbilityInstance:
	var ability: AbilityInstance = owned.get(data.id)
	if ability:
		ability.level_up()
	else:
		ability = AbilityInstance.new(data)
		owned[data.id] = ability
		var free := loadout.find(&"")
		if free >= 0:
			loadout[free] = data.id
			if in_slot(selected) == null:
				selected = free
	gained.emit(ability)
	changed.emit()
	return ability


func knows(id: StringName) -> bool:
	return owned.has(id)


func level_of(id: StringName) -> int:
	return owned[id].level if owned.has(id) else 0


func in_slot(slot: int) -> AbilityInstance:
	return owned.get(loadout[slot])


func current() -> AbilityInstance:
	return in_slot(selected)


func select(slot: int) -> void:
	if in_slot(slot):
		selected = slot
		changed.emit()


func select_id(id: StringName) -> void:
	select(maxi(loadout.find(id), 0))


## Переходит к соседней занятой ячейке.
func cycle(step: int) -> void:
	for i in range(1, SLOTS + 1):
		var slot := posmod(selected + step * i, SLOTS)
		if in_slot(slot):
			select(slot)
			return
