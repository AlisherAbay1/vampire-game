class_name TestRunner
extends Node
## Прогоняет проверки на настоящей игровой сцене:
##   godot --headless --fixed-fps 60 --path . res://tests/test_runner.tscn
## Параметры после "--": --suite=ИМЯ,ИМЯ запускает только эти наборы, --shots=ПАПКА сохраняет кадры.
## Код выхода 0, если всё прошло.

const SUITES: Array[Script] = [
	preload("res://tests/suites/movement_suite.gd"),
	preload("res://tests/suites/world_suite.gd"),
	preload("res://tests/suites/smooth_suite.gd"),
	preload("res://tests/suites/snow_suite.gd"),
	preload("res://tests/suites/hell_suite.gd"),
	preload("res://tests/suites/desert_suite.gd"),
	preload("res://tests/suites/farm_suite.gd"),
	preload("res://tests/suites/port_suite.gd"),
	preload("res://tests/suites/grove_suite.gd"),
	preload("res://tests/suites/roof_suite.gd"),
	preload("res://tests/suites/progression_suite.gd"),
	preload("res://tests/suites/survival_suite.gd"),
	preload("res://tests/suites/enemy_suite.gd"),
	preload("res://tests/suites/snow_enemy_suite.gd"),
	preload("res://tests/suites/hell_enemy_suite.gd"),
	preload("res://tests/suites/attack_suite.gd"),
	preload("res://tests/suites/habit_suite.gd"),
	preload("res://tests/suites/mind_suite.gd"),
	preload("res://tests/suites/absorption_suite.gd"),
	preload("res://tests/suites/ability_suite.gd"),
	preload("res://tests/suites/fusion_suite.gd"),
	preload("res://tests/suites/manner_suite.gd"),
	preload("res://tests/suites/forge_suite.gd"),
	preload("res://tests/suites/transformation_suite.gd"),
	preload("res://tests/suites/necromancy_suite.gd"),
	preload("res://tests/suites/rehearsal_suite.gd"),
	preload("res://tests/suites/boss_suite.gd"),
	preload("res://tests/suites/boss_power_suite.gd"),
	preload("res://tests/suites/fairness_suite.gd"),
	preload("res://tests/suites/rank_suite.gd"),
	preload("res://tests/suites/trophy_suite.gd"),
	preload("res://tests/suites/snow_boss_suite.gd"),
	preload("res://tests/suites/hell_boss_suite.gd"),
	preload("res://tests/suites/session_suite.gd"),
	preload("res://tests/suites/conquest_suite.gd"),
	preload("res://tests/suites/finale_suite.gd"),
	preload("res://tests/suites/reliability_suite.gd"),
	preload("res://tests/suites/layout_suite.gd"),
	preload("res://tests/suites/arms_suite.gd"),
	preload("res://tests/suites/sound_suite.gd"),
]

## Проверки не трогают сохранение игрока. Файл не записывается, пока его не попросят.
const TEST_PROFILE := "user://test_profile.cfg"

var _failed := 0
var _passed := 0
var _shots := ""
var _only: PackedStringArray = []


func _ready() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shots="):
			_shots = argument.trim_prefix("--shots=")
		if argument.begins_with("--suite="):
			_only = argument.trim_prefix("--suite=").split(",")
	# Рисуем только сами кадры, иначе без видеокарты проверка идёт очень долго.
	RenderingServer.render_loop_enabled = false
	_run.call_deferred()


func _run() -> void:
	forget_profile()
	# Перестаём быть текущей сценой, чтобы пережить её смену.
	get_tree().current_scene = null
	for script in SUITES:
		var suite_name := script.resource_path.get_file().trim_suffix("_suite.gd")
		if _only and suite_name not in _only:
			continue
		print("== ", suite_name)
		var suite: TestSuite = script.new()
		await _load_game(suite.location())
		suite.setup(self)
		await suite.run()
	print("ИТОГ: пройдено %d, провалено %d" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 or _passed == 0 else 0)


## Чистый профиль. Запасную копию тоже надо убрать, иначе игра честно вернёт из неё покупки.
func forget_profile() -> void:
	for ending: String in ["", Profile.BACKUP, Profile.BROKEN]:
		DirAccess.remove_absolute(TEST_PROFILE + ending)
	Profile.load_from(TEST_PROFILE)


func check(what: String, ok: bool) -> void:
	print("[ok] " if ok else "[ОШИБКА] ", what)
	if ok:
		_passed += 1
	else:
		_failed += 1


func wait(seconds: float) -> void:
	for i in ceili(seconds * Engine.physics_ticks_per_second):
		await get_tree().physics_frame


func shot(file: String) -> void:
	if _shots == "":
		return
	RenderingServer.render_loop_enabled = true
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	get_viewport().get_texture().get_image().save_png(_shots.path_join(file + ".png"))


func _load_game(place: LocationData) -> void:
	seed(1)
	get_tree().paused = false
	Profile.load_from(TEST_PROFILE)
	Router.start_run(place)
	await wait(0.6)
