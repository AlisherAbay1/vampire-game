extends Node
## Профиль игрока, который переживает смерть: кровь, улучшения, рекорды и настройки.

signal changed

## Ползунок тянут долго, файл пишется один раз, когда его отпустят.
const SAVE_DELAY := 0.5
const UPGRADES_PATH := "res://progression/upgrades/"

## Собранная кровь, ею платят за улучшения.
var blood := 0
var levels: Dictionary[StringName, int] = {}
## Место -> больше всего побед за один забег.
var records: Dictionary[StringName, int] = {}
var settings := {"music": 0.7, "effects": 0.9, "sensitivity": 1.0, "sharpness": 1.0}

var _path := "user://profile.cfg"
var _upgrades: Array[UpgradeData] = []
## Прибавки спрашивают много раз за кадр, поэтому они посчитаны заранее.
var _bonuses: Dictionary[UpgradeData.Effect, float] = {}
var _saving: Timer


func _ready() -> void:
	_saving = Timer.new()
	_saving.one_shot = true
	_saving.wait_time = SAVE_DELAY
	_saving.process_mode = Node.PROCESS_MODE_ALWAYS
	_saving.timeout.connect(save)
	add_child(_saving)
	load_from(_path)


func upgrades() -> Array[UpgradeData]:
	if _upgrades.is_empty():
		for file in ResourceLoader.list_directory(UPGRADES_PATH):
			_upgrades.append(load(UPGRADES_PATH + file))
	return _upgrades


func level_of(upgrade: UpgradeData) -> int:
	return levels.get(upgrade.id, 0)


## Суммарная прибавка от всех купленных улучшений этого вида.
func bonus(effect: UpgradeData.Effect) -> float:
	return _bonuses.get(effect, 0.0)


func can_buy(upgrade: UpgradeData) -> bool:
	var level := level_of(upgrade)
	return level < upgrade.max_level and blood >= upgrade.cost(level)


func buy(upgrade: UpgradeData) -> bool:
	if not can_buy(upgrade):
		return false
	var level := level_of(upgrade)
	blood -= upgrade.cost(level)
	levels[upgrade.id] = level + 1
	_count_bonuses()
	save()
	return true


## Итог забега: кровь в копилку и рекорд места.
func finish_run(place: StringName, earned: int, kills: int) -> void:
	blood += earned
	records[place] = maxi(records.get(place, 0), kills)
	save()


## Меняет настройку сразу, а на диск кладёт чуть позже.
func set_setting(key: String, value: float) -> void:
	settings[key] = value
	changed.emit()
	_saving.start()


func save() -> void:
	_saving.stop()
	var file := ConfigFile.new()
	file.set_value("run", "blood", blood)
	file.set_value("run", "levels", levels)
	file.set_value("run", "records", records)
	for key: String in settings:
		file.set_value("settings", key, settings[key])
	file.save(_path)
	changed.emit()


## Читает другой файл профиля. Проверки так не трогают сохранение игрока.
func load_from(path: String) -> void:
	_path = path
	var file := ConfigFile.new()
	file.load(path)
	blood = file.get_value("run", "blood", 0)
	levels.assign(file.get_value("run", "levels", {}))
	records.assign(file.get_value("run", "records", {}))
	_count_bonuses()
	for key: String in settings:
		settings[key] = file.get_value("settings", key, settings[key])
	changed.emit()


func _exit_tree() -> void:
	if not _saving.is_stopped():
		save()


func _count_bonuses() -> void:
	_bonuses.clear()
	for upgrade in upgrades():
		var gain := upgrade.amount * level_of(upgrade)
		_bonuses[upgrade.effect] = _bonuses.get(upgrade.effect, 0.0) + gain
