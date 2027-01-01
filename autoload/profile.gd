extends Node
## Профиль игрока, который переживает смерть: кровь, улучшения, рекорды и настройки.

signal changed
## Вампир получил дар до конца этой ночи.
signal blessed(effect: UpgradeData.Effect, amount: float)

## Ползунок тянут долго, файл пишется один раз, когда его отпустят.
const SAVE_DELAY := 0.5
const UPGRADES_PATH := "res://progression/upgrades/"
## Прежнее сохранение, оно выручает, если главный файл испорчен.
const BACKUP := ".bak"
const UNFINISHED := ".new"
const BROKEN := ".broken"
## Каждая покорённая земля платит дань: на столько больше крови с любой победы.
const TRIBUTE := 0.1

## Собранная кровь, ею платят за улучшения.
var blood := 0
var levels: Dictionary[StringName, int] = {}
## Место -> больше всего побед за один забег.
var records: Dictionary[StringName, int] = {}
## Место -> сколько раз вампир сверг его владыку.
var conquests: Dictionary[StringName, int] = {}
var settings := {"music": 0.7, "effects": 0.9, "sensitivity": 1.0, "sharpness": 1.0}

var _path := "user://profile.cfg"
var _upgrades: Array[UpgradeData] = []
## Прибавки спрашивают много раз за кадр, поэтому они посчитаны заранее.
var _bonuses: Dictionary[UpgradeData.Effect, float] = {}
## Дары этой ночи. На диск они не попадают.
var _tonight: Dictionary[UpgradeData.Effect, float] = {}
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


## Суммарная прибавка этого вида: всё купленное и дары этой ночи.
func bonus(effect: UpgradeData.Effect) -> float:
	return _bonuses.get(effect, 0.0) + _tonight.get(effect, 0.0)


## Забег начинается: дары прошлой ночи кончились.
func begin_night() -> void:
	_tonight.clear()


## Дар до конца забега.
func bless(effect: UpgradeData.Effect, amount: float) -> void:
	_tonight[effect] = _tonight.get(effect, 0.0) + amount
	blessed.emit(effect, amount)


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


## Добыча забега: кровь в копилку и рекорд места.
func bank(place: StringName, earned: int, kills: int) -> void:
	blood += earned
	records[place] = maxi(records.get(place, 0), kills)
	save()


## Владыка места свергнут.
func conquer(place: StringName) -> void:
	conquests[place] = conquests.get(place, 0) + 1
	_count_bonuses()
	save()


## Сколько земель принадлежит вампиру.
func lands() -> int:
	return conquests.size()


## Меняет настройку сразу, а на диск кладёт чуть позже.
func set_setting(key: String, value: float) -> void:
	settings[key] = value
	changed.emit()
	_saving.start()


## Сбой посреди записи не должен стоить игроку прогресса: сперва новый файл пишется
## целиком рядом, и только потом встаёт на место прежнего.
func save() -> void:
	_saving.stop()
	var file := ConfigFile.new()
	file.set_value("run", "blood", blood)
	file.set_value("run", "levels", levels)
	file.set_value("run", "records", records)
	file.set_value("run", "conquests", conquests)
	for key: String in settings:
		file.set_value("settings", key, settings[key])
	if file.save(_path + UNFINISHED) == OK:
		_replace(_path, _path + BACKUP)
		_replace(_path + UNFINISHED, _path)
	else:
		push_warning("Не удалось сохранить профиль: %s" % _path)
	changed.emit()


## Читает другой файл профиля. Проверки так не трогают сохранение игрока.
func load_from(path: String) -> void:
	_path = path
	var file := _read(path)
	if file == null:
		file = _read(path + BACKUP)
		# Испорченный файл не должен занять место хорошего запасного.
		_replace(path, path + BROKEN)
	if file == null:
		file = ConfigFile.new()
	blood = _value(file, "run", "blood", 0)
	levels.assign(_value(file, "run", "levels", {}))
	records.assign(_value(file, "run", "records", {}))
	conquests.assign(_value(file, "run", "conquests", {}))
	_count_bonuses()
	for key: String in settings:
		settings[key] = _value(file, "settings", key, settings[key])
	changed.emit()


func _exit_tree() -> void:
	if not _saving.is_stopped():
		save()


## Целый файл профиля или null, если его нет или он испорчен.
func _read(path: String) -> ConfigFile:
	var file := ConfigFile.new()
	if not FileAccess.file_exists(path) or file.load(path) != OK:
		return null
	return file if file.has_section_key("run", "blood") else null


## Значение из файла. Чужой тип значит, что файл правили руками: берётся запасное.
func _value(file: ConfigFile, section: String, key: String, fallback: Variant) -> Variant:
	var found: Variant = file.get_value(section, key, fallback)
	return found if typeof(found) == typeof(fallback) else fallback


func _replace(from: String, to: String) -> void:
	if not FileAccess.file_exists(from):
		return
	var error := DirAccess.rename_absolute(from, to)
	if error != OK:
		push_warning("Не удалось переименовать %s: %s" % [from, error_string(error)])


func _count_bonuses() -> void:
	_bonuses.clear()
	for upgrade in upgrades():
		var gain := upgrade.amount * level_of(upgrade)
		_bonuses[upgrade.effect] = _bonuses.get(upgrade.effect, 0.0) + gain
	var effect := UpgradeData.Effect.RICH_BLOOD
	_bonuses[effect] = _bonuses.get(effect, 0.0) + TRIBUTE * lands()
