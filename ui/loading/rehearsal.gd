class_name Rehearsal
extends CanvasLayer
## Генеральная репетиция: до первого забега вампир за занавесом один раз применяет каждую
## способность, а боссы места показывают все свои приёмы. Видеокарта собирает
## шейдеры и сетки эффектов здесь, а не посреди боя.
## После репетиции забег открывается заново, с чистого листа.

signal finished

const SCENE := "res://ui/loading/rehearsal.tscn"
const LIBRARIES: Array[String] = ["res://abilities/data/", "res://abilities/legendary/"]
## Как выглядит чужая природа на оружии, звере и теле.
const BLENDS := [["black_blade", "frost"], ["toad_call", "frost"], ["titan_growth", "fire"]]
const FRAMES_PER_CAST := 3
## Сколько ждать, пока долетят последние снаряды и метеоры.
const CURTAIN_CALL := 100
const EXTRAS := 9
const FADE_TIME := 0.4

## Материал, которым никто не пользуется, теряет собранный шейдер. Поэтому всё,
## что сыграло на репетиции, остаётся в памяти до конца игры.
static var _wardrobe: Dictionary[Resource, bool] = {}
static var _knows_abilities := false
static var _known_places: Array[StringName] = []

var _location: LocationData
var _fresh: Array[Node] = []
var _next_extra := 0

@onready var _cover: Control = $Cover
@onready var _progress: ProgressBar = %Progress
@onready var _title: Label = %Title


static func is_needed(location: LocationData) -> bool:
	return location.id not in _known_places


static func create(location: LocationData) -> Rehearsal:
	var rehearsal: Rehearsal = load(SCENE).instantiate()
	rehearsal._location = location
	return rehearsal


func _ready() -> void:
	_title.text = _location.title
	get_tree().node_added.connect(_on_node_added)
	_play()


func _exit_tree() -> void:
	Sound.hushed = false


func _process(_delta: float) -> void:
	# Материал часто надевают уже после выхода на сцену, поэтому смотрим кадром позже.
	for node in _fresh:
		if is_instance_valid(node):
			_keep_materials(node)
	_fresh.clear()


func _play() -> void:
	Sound.hushed = true
	# Занавес должен успеть нарисоваться до долгой загрузки.
	await _frames(2)
	var program: Array[AbilityData] = [] if _knows_abilities else _load_program()
	Router.start_run(_location)
	await _frames(2)
	var stage := get_tree().current_scene
	_prepare(stage)
	_progress.max_value = program.size() + _count_boss_moves()
	await _perform(stage, program)
	await _show_bosses(stage)
	await _steps(CURTAIN_CALL)
	_knows_abilities = true
	_known_places.append(_location.id)
	Router.start_run(_location)
	await _frames(3)
	Sound.hushed = false
	finished.emit()
	var fade := create_tween()
	fade.tween_property(_cover, "modulate:a", 0.0, FADE_TIME)
	fade.tween_callback(queue_free)


func _load_program() -> Array[AbilityData]:
	var program: Array[AbilityData] = []
	for library in LIBRARIES:
		for file in ResourceLoader.list_directory(library):
			var ability := load(library + file) as AbilityData
			if ability == null:
				continue
			_wardrobe[ability] = true
			# Легендарные собраны из тех же стратегий, их достаточно держать в памяти.
			if library == LIBRARIES[0]:
				program.append(ability)
	for pair: Array in BLENDS:
		var parts := pair.map(
			func(id: String) -> AbilityData: return load(LIBRARIES[0] + id + ".tres")
		)
		program.append(AbilityFusion.combine(parts[0], parts[1], FusionPath.default()))
	return program


## Репетиция не идёт в счёт, не трясёт время и не слушает игрока.
func _prepare(stage: Node) -> void:
	(stage.get_node("Session") as GameSession).discard()
	(stage.get_node("Spawner") as EnemySpawner).active = false
	stage.get_node("Feedback").queue_free()
	stage.get_node("Pause").queue_free()
	var player: Player = stage.get_node("Player")
	player.set_process_unhandled_input(false)
	player.health.setup(INF)


func _perform(stage: Node, program: Array[AbilityData]) -> void:
	var player: Player = stage.get_node("Player")
	var spawner: EnemySpawner = stage.get_node("Spawner")
	var mark := player.global_transform
	for ability in program:
		_call_extra(spawner, player)
		player.global_transform = mark
		player.velocity = Vector3.ZERO
		player.caster.cast(AbilityInstance.new(ability))
		player.melee.attack()
		_progress.value += 1
		await _steps(FRAMES_PER_CAST)


## Все облики и приёмы хозяев места, без замахов и пауз.
func _show_bosses(stage: Node) -> void:
	var player: Player = stage.get_node("Player")
	var spawner: EnemySpawner = stage.get_node("Spawner")
	for data in spawner.bosses:
		var boss := spawner.spawn_boss(data, player.global_position + player.look_forward() * 9.0)
		for i in data.stages.size():
			boss.stage = i
			boss.apply_data(data.stages[i])
			for move in _boss_moves(data, i):
				move.prepare(boss)
				move.strike(boss)
				_progress.value += 1
				await _steps(1)
		boss.queue_free()


func _boss_moves(data: BossData, stage: int) -> Array[EnemyAttack]:
	var moves: Array[EnemyAttack] = data.stages[stage].attacks.duplicate()
	moves.append(data.signatures[stage])
	return moves


func _count_boss_moves() -> int:
	var count := 0
	for data in _location.bosses:
		for i in data.stages.size():
			count += _boss_moves(data, i).size()
	return count


## Перед вампиром всегда стоят те, в кого попадать: по одному из каждого вида.
func _call_extra(spawner: EnemySpawner, player: Player) -> void:
	if get_tree().get_nodes_in_group(&"enemies").size() >= EXTRAS:
		return
	var side := (_next_extra % 5 - 2) * 0.25
	var way := player.look_forward().rotated(Vector3.UP, side)
	var data := spawner.roster[_next_extra % spawner.roster.size()]
	spawner.spawn(data, player.global_position + way * (6.0 + _next_extra % 3 * 2.0))
	_next_extra += 1


func _on_node_added(node: Node) -> void:
	if node is GeometryInstance3D:
		_fresh.append(node)


func _keep_materials(node: Node) -> void:
	var shown := node as GeometryInstance3D
	_keep(shown.material_override)
	_keep(shown.material_overlay)
	var mesh: Mesh = null
	if shown is MeshInstance3D or shown is CPUParticles3D:
		mesh = shown.get(&"mesh")
	elif shown is MultiMeshInstance3D and shown.multimesh:
		mesh = shown.multimesh.mesh
	if mesh:
		for i in mesh.get_surface_count():
			_keep(mesh.surface_get_material(i))


## Свои шейдеры живут вместе со скриптами, а встроенные собираются под каждый набор свойств.
func _keep(material: Material) -> void:
	if material is BaseMaterial3D:
		_wardrobe[material] = true


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _steps(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
