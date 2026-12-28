class_name AbilityInventory
extends Node
## Изученные способности и то, что лежит в ячейках быстрого доступа.

signal changed
signal gained(ability: AbilityInstance)
signal fused
## Способность доросла до слияния.
signal matured(ability: AbilityInstance)

const SLOTS := 7
const LIBRARY := "res://abilities/data/"

var owned: Dictionary[StringName, AbilityInstance] = {}
## Идентификаторы в ячейках, пустая строка означает пустую ячейку.
var loadout: Array[StringName] = []
var selected := 0
## Скорость перезарядки, её задаёт владелец.
var recharge := 1.0
## На сколько уровней выше первого начинает каждая новая способность.
var head_start := 0


func _init() -> void:
	loadout.resize(SLOTS)
	loadout.fill(&"")


func _physics_process(delta: float) -> void:
	for ability: AbilityInstance in owned.values():
		ability.tick(delta, recharge)


## Новая способность занимает свободную ячейку, уже известная вырастает на levels уровней.
func learn(data: AbilityData, levels := 1) -> AbilityInstance:
	var ability: AbilityInstance = owned.get(data.id)
	if ability:
		var grew := not ability.is_mature()
		ability.level_up(levels)
		if grew and ability.is_mature():
			matured.emit(ability)
	else:
		ability = AbilityInstance.new(data, levels + head_start)
		_own(ability)
	gained.emit(ability)
	changed.emit()
	return ability


## Вспоминает случайные способности, которых ещё нет: обычные или силы боссов.
func learn_random(count: int, trophies := false, levels := 1) -> void:
	var files := Array(ResourceLoader.list_directory(LIBRARY))
	files.shuffle()
	for file: String in files:
		if count <= 0:
			return
		var ability: AbilityData = load(LIBRARY + file)
		if not knows(ability.id) and ability.is_trophy == trophies:
			learn(ability, levels)
			count -= 1


## Кладёт способность в ячейку. Если она уже лежит в другой, они меняются местами.
func assign(id: StringName, slot: int) -> void:
	var previous := loadout.find(id)
	if previous >= 0:
		loadout[previous] = loadout[slot]
	loadout[slot] = id
	changed.emit()


## Каждая способность в ячейке получает немного опыта, даже если ею не били.
func train_equipped(amount: float) -> void:
	for id in loadout:
		if knows(id):
			owned[id].train(amount)


## Сливаются любые две разные способности, доросшие до предела, в том числе уже слитые.
## Часть, которая уже входит в слияние, может кормить его на любом уровне.
func can_fuse(first: StringName, second: StringName) -> bool:
	if first == second or not (knows(first) and knows(second)):
		return false
	var a := owned[first]
	var b := owned[second]
	if feeds(first, second):
		return not (a if a.data.is_fusion else b).is_mature()
	return a.is_mature() and b.is_mature()


## Одна из них уже входит в другую: новой способности не выйдет, только уровни.
func feeds(first: StringName, second: StringName) -> bool:
	return _is_part(owned[first], owned[second]) or _is_part(owned[second], owned[first])


## Что получится из этой пары на этом пути, даже если сливать её ещё рано.
func preview_fusion(
	first: StringName, second: StringName, path := FusionPath.default()
) -> AbilityInstance:
	if first == second or not (knows(first) and knows(second)):
		return null
	var a := owned[first]
	var b := owned[second]
	if _is_part(b, a):
		return AbilityInstance.new(a.data, a.level + b.level)
	if _is_part(a, b):
		return AbilityInstance.new(b.data, a.level + b.level)
	return AbilityInstance.new(AbilityFusion.combine(a.data, b.data, path), maxi(a.level, b.level))


## Сливает две способности в одну. Исходные исчезают.
func fuse(first: StringName, second: StringName, path := FusionPath.default()) -> AbilityInstance:
	if not can_fuse(first, second):
		return null
	var result := preview_fusion(first, second, path)
	var twin: AbilityInstance = owned.get(result.data.id)
	if twin and twin != owned[first] and twin != owned[second]:
		result.level = mini(result.level + twin.level, result.data.level_cap())
	for id: StringName in [first, second]:
		owned.erase(id)
		var slot := loadout.find(id)
		if slot >= 0:
			loadout[slot] = &""
	_own(result)
	if result.data.id not in loadout:
		# Все ячейки заняты: слияние важнее того, что сейчас в руке.
		loadout[selected] = result.data.id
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


func _own(ability: AbilityInstance) -> void:
	owned[ability.data.id] = ability
	ability.leveled.connect(_on_leveled)
	_equip(ability.data.id)


func _on_leveled(ability: AbilityInstance) -> void:
	if ability.is_mature():
		matured.emit(ability)
	changed.emit()


func _equip(id: StringName) -> void:
	var free := loadout.find(&"")
	if free < 0 and id not in loadout and owned[id].data.is_trophy:
		# Сила босса важнее самой слабой из тех, что под рукой.
		free = _weakest_slot()
		loadout[free] = &""
	if free < 0 or id in loadout:
		return
	loadout[free] = id
	if in_slot(selected) == null:
		selected = free


func _weakest_slot() -> int:
	var weakest := 0
	for slot in SLOTS:
		if in_slot(slot).level < in_slot(weakest).level:
			weakest = slot
	return weakest
