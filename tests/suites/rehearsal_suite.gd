extends TestSuite
## Репетиция эффектов: играет один раз, ничего не засчитывает и открывает чистый забег.

var _cast_now := ""
var _on_stage: Dictionary[GeometryInstance3D, bool] = {}
var _strangers: Dictionary[String, bool] = {}
var _checked: Dictionary[int, bool] = {}


func run() -> void:
	var blood := Profile.blood
	check("сначала репетиция нужна", Rehearsal.is_needed(place("city")))
	Rehearsal.enter(tree, place("city"))
	check("на репетиции эффекты молчат", Sound.hushed)
	var stage: Rehearsal = tree.root.get_child(-1)
	Rehearsal.enter(tree, place("snow"))
	check("второе нажатие не начинает вторую", tree.root.get_child(-1) == stage)
	await stage.finished
	bind_scene()
	check("второй раз она не нужна", not Rehearsal.is_needed(place("city")))
	check("в другом месте свои боссы, их ещё надо показать", Rehearsal.is_needed(place("snow")))
	check("звук вернулся", not Sound.hushed)
	check("забег начинается с нуля", session.kills == 0 and session.blood == 0)
	check("репетиция не приносит кровь", Profile.blood == blood)
	check("вампир цел и смертен", player.health.maximum < 1000.0 and not is_player_hurt())
	check("новые силы не остались", player.abilities.owned.is_empty())
	check("чужих тварей на улице нет", tree.get_nodes_in_group(&"thralls").is_empty())
	check(
		"эффекты убраны",
		tree.current_scene.find_children("*", "Projectile", true, false).is_empty()
	)
	check("из каждого вида материалов остался один", Wardrobe.size() > 10 and Wardrobe.size() < 150)
	await wait(1.0)
	check("занавес ушёл", not is_instance_valid(stage))
	check("время идёт как обычно", is_equal_approx(Engine.time_scale, 1.0))
	await _nothing_new_in_battle()
	Rehearsal.enter(tree, place("city"))
	await wait(0.6)
	bind_scene()
	check("дальше забег открывается сразу", not Sound.hushed and session.kills == 0)
	await _can_be_cut_short()


## Всё, во что одеты эффекты в бою, видеокарта уже видела на репетиции.
## Смотрим в каждом кадре: лента одевается на лету, а враг вспыхивает от раны.
func _nothing_new_in_battle() -> void:
	director.active = false
	make_player_immortal()
	tree.node_added.connect(_watch)
	tree.node_removed.connect(_let_go)
	tree.process_frame.connect(_inspect_all)
	var program: Array[AbilityData] = []
	for file in ResourceLoader.list_directory("res://abilities/data/"):
		program.append(ability_data(file.get_basename()))
	program.append_array(_one_of_each_work())
	for ability in program:
		_cast_now = ability.title
		await reset_stage(Vector3(18, 0.1, 18))
		spawner.spawn(enemy_data("thug"), front(5.0)).health.setup(INF)
		player.caster.cast(AbilityInstance.new(ability))
		player.melee.attack()
		await wait(0.3)
	await _conquer_everything()
	await wait(2.0)
	tree.node_added.disconnect(_watch)
	tree.node_removed.disconnect(_let_go)
	tree.process_frame.disconnect(_inspect_all)
	var few := _strangers.keys().slice(0, 3)
	check("в бою нет незнакомых материалов: %s" % [few], _strangers.is_empty())


## Испытания печатей, обряд у престола и сам владыка во всех обликах.
func _conquer_everything() -> void:
	await reset_stage(Vector3(0, 0.1, 18))
	for district in conquest.districts:
		_cast_now = district.data.title
		conquest.challenge(district)
		await wait(0.5)
		conquest.take(district)
		await wait(0.3)
	_cast_now = "владыка"
	conquest._call_overlord()
	await wait(Conquest.DESCENT_TIME + 0.5)
	var overlord := conquest.overlord
	for stage in overlord.stage_count():
		var dawn := overlord.boss_data.signatures[stage]
		overlord.states.transition(&"Windup", {"attack": dawn})
		await wait(5.0)
		overlord.health.restore(1.0)
		overlord.exhaust()
		await wait(3.0)


## Новую повадку слияния легко забыть показать на репетиции.
func _one_of_each_work() -> Array[AbilityData]:
	var shown: Array[AbilityData] = []
	var works: Dictionary[Script, bool] = {}
	for pair: Array in Rehearsal.WORKS:
		var fusion := AbilityFusion.combine(
			ability_data(pair[0]), ability_data(pair[1]), FusionPath.default()
		)
		works[(fusion.deliveries[0] as WorkDelivery).work] = true
		shown.append(fusion)
	var missed := FusionManner.all().filter(
		func(manner: FusionManner) -> bool: return manner.delivery.work not in works
	)
	check("на репетиции показаны все повадки слияний: %s" % [missed], missed.is_empty())
	return shown


func _watch(node: Node) -> void:
	if node is GeometryInstance3D:
		_on_stage[node as GeometryInstance3D] = true


func _let_go(node: Node) -> void:
	if node is GeometryInstance3D and _on_stage.erase(node):
		_inspect(node)


func _inspect_all() -> void:
	for shown in _on_stage:
		_inspect(shown)


func _inspect(shown: GeometryInstance3D) -> void:
	for material in Wardrobe.materials(shown):
		if _checked.has(material.get_instance_id()):
			continue
		_checked[material.get_instance_id()] = true
		if not Wardrobe.knows(material):
			_strangers["%s: %s" % [_cast_now, shown.name]] = true


## Esc сворачивает репетицию, и забег начинается как обычно.
func _can_be_cut_short() -> void:
	Rehearsal.enter(tree, place("snow"))
	await wait(0.2)
	await press(KEY_ESCAPE)
	var is_over := func() -> bool: return not Sound.hushed
	check("Esc сворачивает репетицию", await wait_until(is_over, 1.0))
	bind_scene()
	check("и забег идёт", not tree.paused and Router.location == place("snow"))
	check("второй раз её не навязывают", not Rehearsal.is_needed(place("snow")))
	await wait(1.0)
	await _plays_without_the_player()


## Игрок ушёл, пока место грузилось: репетиция идёт своим чередом, а забег ждёт его на паузе.
func _plays_without_the_player() -> void:
	look_away(true)
	Rehearsal.enter(tree, place("hell"))
	var stage: Rehearsal = tree.root.get_child(-1)
	await wait(0.5)
	check("репетиция идёт и без игрока", not tree.paused and Sound.hushed)
	await press(KEY_ESCAPE)
	var is_over := func() -> bool: return not Sound.hushed
	check("и доходит до конца", await wait_until(is_over, 1.0))
	check("забег после неё ждёт на паузе", tree.paused)
	await wait(1.0)
	check("занавес меню не закрывает", not is_instance_valid(stage))
	look_away(false)
	await press(KEY_ESCAPE)
	check("игрок вернулся и продолжил", not tree.paused)
