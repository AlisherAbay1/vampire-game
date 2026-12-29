extends TestSuite
## Плавность поздней игры: толпа и эффекты держатся в своих запасах, а игра сама сбавляет
## красоту, когда компьютер не успевает. Здесь считаются вещи, а не секунды: время на чужой
## машине прыгает, а лишние куски и частицы видны на любой.

const PLACE := Vector3(18, 0.1, 30)
const CROWD := 40


func run() -> void:
	make_player_immortal()
	_creatures_are_light()
	_place_casts_simple_shadows()
	await _distant_creature_is_simple()
	await _effects_share_a_budget()
	await _close_smoke_is_thin()
	await _nothing_explodes_behind()
	await _crowd_behind_keeps_coming()
	_helpers_stay_away_from_a_full_place()
	_picture_yields_to_the_card()
	_effects_yield_to_the_processor()


## Каждый кусок модели видеокарта рисует отдельно, а в толпе их сотни.
func _creatures_are_light() -> void:
	var heavy: Array[String] = []
	var folders := ["res://actors/enemies/data/", "res://actors/enemies/servants/"]
	for folder: String in folders:
		for file in ResourceLoader.list_directory(folder):
			if not file.ends_with(".tres"):
				continue
			var figure: Node = (load(folder + file) as EnemyData).model.instantiate()
			var body: MeshInstance3D = figure.find_child("Body", true, false)
			var far: MeshInstance3D = figure.find_child("Far", true, false)
			if far == null or body.mesh.get_surface_count() > 1 or _triangles(far.mesh) > 4000:
				heavy.append(file)
			figure.free()
	check("каждая тварь это один кусок и простая фигура издали %s" % [heavy], heavy.is_empty())


func _triangles(mesh: Mesh) -> int:
	var arrays := mesh.surface_get_arrays(0)
	return (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3


func _place_casts_simple_shadows() -> void:
	var round_ones := city.find_children("*", "MultiMeshInstance3D", true, false).filter(
		func(node: MultiMeshInstance3D) -> bool:
			var ball := node.multimesh.mesh as SphereMesh
			return ball and ball.radial_segments > 12 and node.cast_shadow != 0
	)
	check("подробные детали места теней не отбрасывают", round_ones.is_empty())


func _distant_creature_is_simple() -> void:
	await reset_stage(PLACE)
	var close := _statue(front(4.0))
	var distant := _statue(front(34.0))
	await wait(0.2)
	check("вблизи видна подробная фигура", _is_detailed(close))
	check("издали простая", not _is_detailed(distant))
	var body: MeshInstance3D = close.model.find_child("Body", true, false)
	check("тень отбрасывает простая фигура", body.cast_shadow == 0)
	close.model.fall(0.05)
	await wait(0.5)
	var far: MeshInstance3D = close.model.find_child("Far", true, false)
	check("сгорает одна фигура, а не две", body.visible and not far.visible)
	distant.global_position = front(6.0)
	await wait(0.3)
	check("подошла и снова подробная", _is_detailed(distant))
	clear_enemies()


func _is_detailed(enemy: Enemy) -> bool:
	var body: MeshInstance3D = enemy.model.find_child("Body", true, false)
	var far: MeshInstance3D = enemy.model.find_child("Far", true, false)
	var is_shade := far.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	return body.visible and (is_shade or not far.visible)


func _effects_share_a_budget() -> void:
	await reset_stage(PLACE)
	await wait_until(func() -> bool: return FxBudget._motes == 0, 5.0)
	var rest := FxBudget._motes
	var first := FxBudget.share(player.get_parent(), front(8.0))
	for i in 150:
		var at := front(8.0) + Vector3(i % 9 - 4, 1, 0)
		Blast.play(player.get_parent(), at, i % 6, Color.RED, Color.YELLOW, 3.0)
	var peak := FxBudget._motes - rest
	check("первому эффекту можно всё", is_equal_approx(first, 1.0))
	check("150 взрывов держатся в запасе: частиц %d" % peak, peak < FxBudget.PACKED * 1.4)
	check("экран закрашен не больше %.1f раз" % FxBudget._layers, FxBudget._layers < 16.0)
	check("но видны и последние", FxBudget.share(player.get_parent(), front(8.0)) > 0.1)
	await wait(4.0)
	check("запас освобождается: осталось %d" % FxBudget._motes, FxBudget._motes <= rest)


## Клубы в упор закрыли бы экран десятки раз, а взрыв поодаль остаётся целым.
func _close_smoke_is_thin() -> void:
	await reset_stage(PLACE)
	await wait_until(func() -> bool: return FxBudget._motes == 0, 5.0)
	var before := FxBudget._layers
	Puffs.flames(player.get_parent(), front(2.0), Color.RED, Color.YELLOW, 6.0, 0.5)
	var spent := FxBudget._layers - before
	check("пламя у глаз это не больше трёх слоёв: %.1f" % spent, spent <= FxBudget.THICK + 0.1)
	before = FxBudget._motes
	Puffs.flames(player.get_parent(), front(8.0), Color.RED, Color.YELLOW, 3.0, 0.5)
	check("пламя в восьми метрах не урезано", FxBudget._motes - before >= 24)


func _nothing_explodes_behind() -> void:
	await reset_stage(PLACE)
	var before := FxBudget._motes
	Blast.play(player.get_parent(), front(-9.0), Matter.Kind.FIRE, Color.RED, Color.YELLOW, 3.0)
	check("взрыв за спиной не тратит частиц", FxBudget._motes == before)


## Кто за спиной, шагает реже, но не медленнее и в ту же сторону.
func _crowd_behind_keeps_coming() -> void:
	await reset_stage(PLACE)
	var crowd: Array[Enemy] = []
	for i in 8:
		var enemy := spawner.spawn(enemy_data("thug"), front(-16.0) + Vector3(i % 4 - 2, 0, i / 4))
		enemy.health.setup(1e6)
		crowd.append(enemy)
	await wait(4.5)
	var late := crowd.filter(
		func(enemy: Enemy) -> bool:
			return enemy.global_position.distance_to(player.global_position) > 7.0
	)
	check("из-за спины дошли все (отстали %d)" % late.size(), late.is_empty())
	clear_enemies()


func _helpers_stay_away_from_a_full_place() -> void:
	var call := SummonAttack.new()
	call.crowd_limit = 1000
	var leader := _statue(front(12.0))
	check("подмогу зовут, пока врагов немного", call.is_wanted(leader))
	for i in SummonAttack.EVERYWHERE:
		_statue(front(20.0) + Vector3(i % 10, 0, i / 10))
	check("в полном месте никого не зовут", not call.is_wanted(leader))
	clear_enemies()


func _picture_yields_to_the_card() -> void:
	var guard := _guard()
	var view := tree.root.get_viewport()
	var sharp := view.scaling_3d_scale
	guard.judge(0.030, 0.027)
	check("видеокарта не успевает: картинка грубее", view.scaling_3d_scale < sharp)
	check("а эффекты целы", is_equal_approx(FxBudget.capacity, 1.0))
	for i in 20:
		guard.judge(0.030, 0.027)
	check("но не грубее половины", view.scaling_3d_scale > 0.5)
	for i in 200:
		guard.judge(0.016, 0.004)
	check("успевает снова: картинка как прежде", is_equal_approx(view.scaling_3d_scale, sharp))
	for i in 200:
		guard.judge(0.016, 0.004)
	guard.judge(0.030, 0.027)
	for i in 200:
		guard.judge(0.016, 0.012)
	check("без запаса красота не возвращается, чтобы не прыгать", view.scaling_3d_scale < sharp)
	_forget(guard)


func _effects_yield_to_the_processor() -> void:
	var guard := _guard()
	var long_ago := 3600.0
	var full := director.pace.limit(800, long_ago)
	for i in 10:
		guard.judge(0.030, 0.006)
	check("процессор не успевает: эффекты скромнее", FxBudget.capacity < 0.5)
	check("и толпа реже", director.pace.limit(800, long_ago) < full)
	for i in 60:
		guard.judge(0.016, 0.006)
	check("успевает снова: эффекты целы", is_equal_approx(FxBudget.capacity, 1.0))
	check("и толпа полная", director.pace.limit(800, long_ago) == full)
	_forget(guard)


func _guard() -> Steadiness:
	return tree.current_scene.get_node("Steadiness")


## Следующим проверкам нужна полная красота.
func _forget(guard: Steadiness) -> void:
	Steadiness._capacity = 1.0
	Steadiness._coarseness = 0
	guard._apply()


## Враг, который только стоит.
func _statue(at: Vector3) -> Enemy:
	var enemy := spawner.spawn(enemy_data("thug"), at)
	enemy.health.setup(1e6)
	enemy.data = enemy.data.duplicate()
	enemy.data.speed = 0.0
	enemy.data.attacks = []
	return enemy
