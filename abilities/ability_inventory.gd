class_name AbilityInventory
extends Node
## Изученные способности и то, что лежит в ячейках быстрого доступа.

signal changed
signal gained(ability: AbilityInstance)
signal fused

const SLOTS := 7
const LIBRARY := "res://abilities/data/"

var owned: Dictionary[StringName, AbilityInstance] = {}
## Идентификаторы в ячейках, пустая строка означает пустую ячейку.
var loadout: Array[StringName] = []
var selected := 0
## Скорость перезарядки, её задаёт владелец.
var recharge := 1.0


func _init() -> void:
	loadout.resize(SLOTS)
	loadout.fill(&"")


func _physics_process(delta: float) -> void:
	for ability: AbilityInstance in owned.values():
		ability.tick(delta, recharge)


## Новая способность занимает свободную ячейку, уже известная растёт в уровне.
func learn(data: AbilityData) -> AbilityInstance:
	var ability: AbilityInstance = owned.get(data.id)
	if ability:
		ability.level_up()
	else:
		ability = AbilityInstance.new(data)
		owned[data.id] = ability
		_equip(data.id)
	gained.emit(ability)
	changed.emit()
	return ability


## Вспоминает случайные способности, которых ещё нет.
func learn_random(count: int) -> void:
	var files := Array(ResourceLoader.list_directory(LIBRARY))
	files.shuffle()
	for file: String in files:
		if count <= 0:
			return
		var ability: AbilityData = load(LIBRARY + file)
		if not knows(ability.id):
			learn(ability)
			count -= 1


## Кладёт способность в ячейку. Если она уже лежит в другой, они меняются местами.
func assign(id: StringName, slot: int) -> void:
	var previous := loadout.find(id)
	if previous >= 0:
		loadout[previous] = loadout[slot]
	loadout[slot] = id
	changed.emit()


## Сливаются любые две разные способности, в том числе уже слитые.
func can_fuse(first: StringName, second: StringName) -> bool:
	return first != second and knows(first) and knows(second)


## Что получится из этой пары. Если обычная способность уже входит в слияние,
## она не меняет его, а кормит: уровни складываются.
func preview_fusion(first: StringName, second: StringName) -> AbilityInstance:
	if not can_fuse(first, second):
		return null
	var a := owned[first]
	var b := owned[second]
	if _is_part(b, a):
		return AbilityInstance.new(a.data, a.level + b.level)
	if _is_part(a, b):
		return AbilityInstance.new(b.data, a.level + b.level)
	return AbilityInstance.new(AbilityFusion.combine(a.data, b.data), maxi(a.level, b.level))


## Сливает две способности в одну. Исходные исчезают.
func fuse(first: StringName, second: StringName) -> AbilityInstance:
	var result := preview_fusion(first, second)
	if result == null:
		return null
	var twin: AbilityInstance = owned.get(result.data.id)
	if twin and twin != owned[first] and twin != owned[second]:
		result.level = mini(result.level + twin.level, AbilityData.MAX_LEVEL)
	for id: StringName in [first, second]:
		owned.erase(id)
		var slot := loadout.find(id)
		if slot >= 0:
			loadout[slot] = &""
	owned[result.data.id] = result
	_equip(result.data.id)
	select_id(result.data.id)
	gained.emit(result)
	fused.emit()
	changed.emit()
	return result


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


func _is_part(ability: AbilityInstance, whole: AbilityInstance) -> bool:
	return not ability.data.is_fusion and ability.data.id in whole.data.parts


func _equip(id: StringName) -> void:
	var free := loadout.find(&"")
	if free < 0 or id in loadout:
		return
	loadout[free] = id
	if in_slot(selected) == null:
		selected = free
