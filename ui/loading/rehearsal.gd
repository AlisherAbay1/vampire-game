class_name Rehearsal
extends CanvasLayer
## Генеральная репетиция: до первого забега вампир за занавесом один раз применяет каждую
## способность, а боссы места показывают все свои приёмы. Видеокарта собирает
## шейдеры и сетки эффектов здесь, а не посреди боя.
## После репетиции забег открывается заново, с чистого листа.

signal finished

const SCENE := "res://ui/loading/rehearsal.tscn"
const LIBRARY := "res://abilities/data/"
## Легендарные собраны из тех же стратегий, играть их незачем: хватит, что они загружены.
const LEGENDS := "res://abilities/legendary/"
## По одному слиянию каждой повадки: у творений свои шейдеры и сетки.
const WORKS := [
	["fire", "ice_lances"],
	["moon_fang", "lightning"],
	["great_fireball", "gravity"],
	["spiral_sphere", "ice_age"],
	["clay_birds", "meteor"],
	["wind_scythe", "thousand_birds"],
	["bone_spears", "thorn_forest"],
	["dismantle", "three_worlds"],
	["spirit_wave", "frost"],
	["abyss_breath", "lava_lake"],
	["spirit_wave", "thunder_god"],
	["dash", "three_worlds"],
	["water_wheel", "swamp"],
	["blizzard", "thunder_god"],
	["black_flames", "thunder_step"],
	["stone_wall", "grave_hands"],
	["ice_age", "soul_harvest"],
	["meteor", "heavenly_spin"],
	["mirage", "dash"],
	["starburst", "slam"],
	["meteor", "thunder_step"],
	["stone_wall", "meteor"],
	["blade_shrine", "three_worlds"],
]
## Как выглядит чужая природа на оружии, звере, теле и свите.
const BLENDS := [
	["black_blade", "frost"],
	["toad_call", "frost"],
	["titan_growth", "fire"],
	["shadow_army", "clay_birds"],
	["call_of_dead", "ice_age"],
]
## Во сколько раз быстрее обычного идёт время за занавесом.
const PACE := 2.0
const STEPS_PER_CAST := 3
## Сколько ждать, пока долетят последние снаряды и метеоры.
const CURTAIN_CALL := 100
const EXTRAS := 9
## Каждый такой по счёту выходит призрачным: у невидимок своя шкура.
const GHOSTLY := 7
const FADE_TIME := 0.4

static var _library: Array[AbilityData] = []
static var _knows_abilities := false
static var _known_places: Array[StringName] = []
static var _playing: Rehearsal

var _location: LocationData
var _run: Run
## Все, кого сейчас видно, кроме самого города.
var _on_stage: Dictionary[GeometryInstance3D, bool] = {}
var _next_extra := 0
## Игрок не хочет ждать: репетиция сворачивается на ближайшем шаге.
var _is_cut := false

@onready var _cover: Control = $Cover
@onready var _progress: ProgressBar = %Progress
@onready var _title: Label = %Title


static func is_needed(location: LocationData) -> bool:
	return location.id not in _known_places


## Вход в забег из меню: перед первым забегом в этом месте идёт репетиция.
## Второе нажатие, пока занавес не поднялся, ничего не делает.
static func enter(tree: SceneTree, location: LocationData) -> void:
	if is_instance_valid(_playing):
		return
	if not is_needed(location):
		Router.start_run(location)
		return
	_playing = load(SCENE).instantiate()
	_playing._location = location
	tree.root.add_child(_playing)


func _ready() -> void:
	_title.text = _location.title
	get_tree().node_added.connect(_on_node_added)
	get_tree().node_removed.connect(_on_node_removed)
	_play()


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	Sound.hushed = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_is_cut = true
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	# Лента одевается, когда снаряд пролетит немного, а враг вспыхивает от раны,
	# поэтому смотрим на всех в каждом кадре, а не только на выходе.
	for shown in _on_stage:
		Wardrobe.keep_all(shown)


func _play() -> void:
	Sound.hushed = true
	# Занавес должен успеть нарисоваться до долгой загрузки.
	await _frames(2)
	var program: Array[AbilityData] = []
	if not _knows_abilities:
		program = _load_program()
	await _open_run()
	_run.rehearse()
	await _frames(1)
	Engine.time_scale = PACE
	var patterns: Array[WeaponPattern] = []
	if not _knows_abilities:
		patterns = WeaponPattern.all()
	_progress.max_value = program.size() + patterns.size() + _count_boss_moves()
	_progress.max_value += Conquest.TRIALS.size()
	await _show_abilities(program)
	await _show_forged(patterns)
	await _show_bosses()
	await _show_conquest()
	await _steps(CURTAIN_CALL)
	Engine.time_scale = 1.0
	_knows_abilities = true
	_known_places.append(_location.id)
	await _open_run()
	Sound.hushed = false
	finished.emit()
	var fade := create_tween()
	fade.tween_property(_cover, "modulate:a", 0.0, FADE_TIME)
	fade.tween_callback(queue_free)


func _open_run() -> void:
	Router.start_run(_location)
	await _frames(2)
	_run = get_tree().current_scene as Run
	# Город себя уже показал и больше не переодевается.
	for shown in _on_stage.keys():
		if _run.city.is_ancestor_of(shown):
			_on_stage.erase(shown)


func _load_program() -> Array[AbilityData]:
	var program := _load_all(LIBRARY)
	_library = program + _load_all(LEGENDS)
	for pair: Array in WORKS + BLENDS:
		var parts := pair.map(func(id: String) -> AbilityData: return load(LIBRARY + id + ".tres"))
		program.append(AbilityFusion.combine(parts[0], parts[1], FusionPath.default()))
	return program


func _load_all(folder: String) -> Array[AbilityData]:
	var found: Array[AbilityData] = []
	for file in ResourceLoader.list_directory(folder):
		var ability := load(folder + file) as AbilityData
		if ability:
			found.append(ability)
	return found


func _show_abilities(program: Array[AbilityData]) -> void:
	var player := _run.player
	var mark := player.global_transform
	for ability in program:
		if _is_cut:
			return
		_call_extra()
		player.global_transform = mark
		player.velocity = Vector3.ZERO
		player.caster.cast(AbilityInstance.new(ability))
		player.melee.attack()
		_progress.value += 1
		await _steps(STEPS_PER_CAST)


## Каждое выкованное оружие в руке, его взмах и завершающий приём.
func _show_forged(patterns: Array[WeaponPattern]) -> void:
	var player := _run.player
	var mark := player.global_transform
	for pattern in patterns:
		if _is_cut:
			return
		_call_extra()
		player.global_transform = mark
		var context := CastContext.new(player, AbilityInstance.new(_forged()))
		player.melee.equip(_held(pattern), pattern.weapon.combo_time(), context)
		player.melee.attack()
		pattern.technique.cast(context)
		_progress.value += 1
		await _steps(STEPS_PER_CAST)


func _forged() -> AbilityData:
	return AbilityFusion.combine(
		load(LIBRARY + "sword.tres"), load(LIBRARY + "reaper_scythe.tres"), FusionPath.default()
	)


func _held(pattern: WeaponPattern) -> WeaponData:
	var weapon: WeaponData = pattern.weapon.duplicate()
	weapon.halves = [load(LIBRARY + "sword.tres"), load(LIBRARY + "reaper_scythe.tres")]
	return weapon


## Каждое испытание печатей начинается и сразу кончается, последняя печать ломается.
func _show_conquest() -> void:
	var conquest := _run.conquest
	var district := conquest.districts[0]
	var usual := district.data
	for kind: DistrictData.Kind in Conquest.TRIALS:
		if _is_cut:
			break
		district.data = usual.duplicate()
		district.data.trial = kind
		conquest.challenge(district)
		_progress.value += 1
		await _steps(STEPS_PER_CAST)
		conquest.take(district)
		await _steps(STEPS_PER_CAST)
	district.data = usual


## Все облики и приёмы хозяев места, без замахов и пауз.
func _show_bosses() -> void:
	for data in _masters():
		if _is_cut:
			return
		var place := _run.player.global_position + _run.player.look_forward() * 9.0
		var boss := _run.spawner.spawn_boss(data, place)
		for i in data.stages.size():
			# Снаряды способностей ещё летят и могли добить босса раньше срока.
			if _is_cut or not is_instance_valid(boss):
				break
			boss.stage = i
			boss.apply_data(data.stages[i])
			for move in _boss_moves(data, i):
				if not is_instance_valid(boss):
					break
				# Двойник, в которого босс целился, мог исчезнуть кадром раньше.
				boss.target = _run.player
				move.prepare(boss)
				move.strike(boss)
				_progress.value += 1
				await _steps(1)
		if is_instance_valid(boss):
			boss.queue_free()


func _masters() -> Array[BossData]:
	var masters := _location.bosses.duplicate()
	masters.append(_location.overlord)
	return masters


func _boss_moves(data: BossData, stage: int) -> Array[EnemyAttack]:
	var moves: Array[EnemyAttack] = data.stages[stage].attacks.duplicate()
	moves.append(data.signatures[stage])
	# Приёмы мастерства выучат боссы следующих рангов, но увидеть их надо сейчас.
	if stage == 0:
		moves.append_array(data.masteries)
	return moves


func _count_boss_moves() -> int:
	var count := 0
	for data in _masters():
		for i in data.stages.size():
			count += _boss_moves(data, i).size()
	return count


## Перед вампиром всегда стоят те, в кого попадать: по одному из каждого вида.
func _call_extra() -> void:
	if Targeting.all(get_tree()).size() >= EXTRAS:
		return
	var side := (_next_extra % 5 - 2) * 0.25
	var way := _run.player.look_forward().rotated(Vector3.UP, side)
	var data := _location.roster[_next_extra % _location.roster.size()]
	var place := _run.player.global_position + way * (6.0 + _next_extra % 3 * 2.0)
	var extra := _run.spawner.spawn(data, place)
	if _next_extra % GHOSTLY == 0:
		extra.model.fade(0.5)
	_next_extra += 1


func _on_node_added(node: Node) -> void:
	if node is GeometryInstance3D:
		_on_stage[node as GeometryInstance3D] = true


## Кто успел прийти и уйти между кадрами, показывается на прощание.
func _on_node_removed(node: Node) -> void:
	if node is GeometryInstance3D and _on_stage.erase(node):
		Wardrobe.keep_all(node)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _steps(count: int) -> void:
	for i in 0 if _is_cut else count:
		await get_tree().physics_frame
