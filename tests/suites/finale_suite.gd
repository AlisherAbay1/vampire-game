extends TestSuite
## Дары, престол, владыка, победа и то, что от неё остаётся.


func run() -> void:
	conquest.active = true
	_check_boons()
	make_player_immortal()
	await _check_throne()
	await _check_shade()
	await _check_victory()
	await _check_after()


func _check_boons() -> void:
	var before := player.health.maximum
	Profile.bless(UpgradeData.Effect.HEALTH, 80.0)
	check("дар здоровья действует сразу", player.health.maximum == before + 80.0)
	var lives := player.second_life.left
	Profile.bless(UpgradeData.Effect.REVIVES, 1.0)
	check("дар жизни тоже", player.second_life.left == lives + 1)
	var claws := player.stats.claw_scale()
	Profile.bless(UpgradeData.Effect.CLAWS, 0.5)
	check("дар когтей тоже", is_equal_approx(player.stats.claw_scale(), claws + 0.5))
	for place in LocationData.all():
		var boons := place.districts.map(
			func(one: DistrictData) -> StringName: return one.boon.title
		)
		var kinds := place.districts.map(func(one: DistrictData) -> int: return one.trial)
		check("%s: дары не повторяются" % place.title, _unique(boons) == boons.size())
		check("%s: испытания не повторяются" % place.title, _unique(kinds) == kinds.size())


func _unique(values: Array) -> int:
	var seen := {}
	for value: Variant in values:
		seen[value] = true
	return seen.size()


func _check_throne() -> void:
	player.global_position = Vector3(0, 0.1, 30)
	for district in conquest.districts:
		check("престол ещё закрыт", conquest.phase == Conquest.Phase.SEALS)
		conquest.take(district)
	await wait(0.2)
	check("пять печатей открывают престол", conquest.phase == Conquest.Phase.THRONE)
	check("он виден", conquest.throne.visible)
	session._to_boss = 1
	director.active = true
	director.pace.start_count = 0
	director.pace.max_count = 0
	director.pace.late_count = 0
	var victim := spawner.spawn(enemy_data("thug"), Vector3(54, 0.1, 27))
	victim.defeat(false)
	victim.queue_free()
	await wait(0.5)
	check("обычный босс уже не выйдет", session.boss == null)
	director.active = false
	player.global_position = conquest.throne.global_position + Vector3.UP * 0.1
	await wait(Conquest.WAKE_TIME + 0.3)
	check("владыка услышал", conquest.phase == Conquest.Phase.FINALE)
	player.global_position = Vector3(0, 0.1, 18)
	player.rotation.y = 0.0
	await wait(Conquest.DESCENT_TIME + 0.5)
	check("и спустился", is_instance_valid(conquest.overlord) and session.boss == conquest.overlord)
	check("он крепче первых боссов", conquest.overlord.rank >= EnemySpawner.OVERLORD_RANK)
	await shot("finale_overlord")


## Рассвет сжигает стоящего на свету и не трогает того, кто в тени глыбы.
func _check_shade() -> void:
	var overlord := conquest.overlord
	overlord.set_physics_process(false)
	var dawn := conquest.overlord.boss_data.signatures[0] as DawnAttack
	player.global_position = Vector3(0, 0.1, 18)
	heal_player()
	overlord.target = player
	dawn.prepare(overlord)
	var slabs := _slabs()
	check("глыбы поднялись: %d" % slabs.size(), slabs.size() == dawn.slabs)
	await wait(dawn.windup * 0.75)
	await shot("finale_dawn")
	var world := player.get_world_3d()
	var way := Sunrise.current(tree).way
	check("есть и открытое место", await _step_into_light(way))
	dawn.strike(overlord)
	check("и обжигает", is_player_hurt())
	heal_player()
	await wait(1.0)
	check("солнце погасло", Sunrise.current(tree) == null)
	var away := Vector3(-way.x, 0.0, -way.z).normalized()
	player.global_position = slabs[0].global_position + away * 3.0
	player.global_position.y = 0.1
	await wait(0.1)
	check("за глыбой тень", not Sunrise.sees(world, way, player))
	await _check_next_sunrise(way)
	overlord.set_physics_process(true)


## Второй восход серии выбирает другую сторону: прежняя тень больше не спасает.
func _check_next_sunrise(way: Vector3) -> void:
	var overlord := conquest.overlord
	var first := overlord.boss_data.signatures[1] as DawnAttack
	var dawn := first.followup as DawnAttack
	check("у рассвета есть второй восход", dawn != null)
	dawn.prepare(overlord)
	var next := Sunrise.current(tree).way
	check("он с другой стороны", next.angle_to(way) > 0.1)
	check("и прежняя тень от него не спасает", Sunrise.sees(player.get_world_3d(), next, player))
	check("глыбы стоят", not _slabs().is_empty())
	var away := Vector3(-next.x, 0.0, -next.z).normalized()
	player.global_position = _slabs()[0].global_position + away * 3.0
	player.global_position.y = 0.1
	await wait(0.1)
	dawn.strike(overlord)
	check("в тени не жжёт", not is_player_hurt())
	await wait(first.stand)
	check("глыбы уходят в землю", _slabs().is_empty())


## Тень от глыбы могла упасть прямо на вампира: ищет рядом место, куда светит солнце.
func _step_into_light(way: Vector3) -> bool:
	for i in 12:
		player.global_position = Vector3(0, 0.1, 18) + Vector3.RIGHT.rotated(Vector3.UP, i) * 3.0
		await wait(0.1)
		if Sunrise.sees(player.get_world_3d(), way, player):
			return true
	return false


func _slabs() -> Array[Node]:
	return player.get_parent().get_children().filter(
		func(node: Node) -> bool: return node is Structure and not node._sinking
	)


func _check_victory() -> void:
	var overlord := conquest.overlord
	for stage in overlord.stage_count():
		check("стадия %d" % (stage + 1), overlord.stage == stage)
		overlord.health.restore(1.0)
		overlord.exhaust()
		player.global_position = overlord.global_position + Vector3(0, 0.1, 14)
		await wait(2.6)
		await shot("finale_stage_%d" % (stage + 1))
	check("силы кончились, его можно выпить", overlord.can_be_absorbed())
	var earned := session.blood
	overlord.start_absorption()
	overlord.finish_absorption()
	await wait(0.2)
	check("земля взята", conquest.phase == Conquest.Phase.WON)
	check("за неё дали кровь", session.blood > earned + Conquest.LAND_LOOT - 1)
	check(
		"профиль помнит", Profile.conquests.get(Router.location.id, 0) == 1 and Profile.lands() == 1
	)
	var menu: PauseMenu = tree.current_scene.get_node("Menu/PauseMenu")
	check("итог не мешает торжеству", not menu.visible)
	await wait_until(func() -> bool: return menu.visible, Conquest.TRIUMPH_TIME + 1.0)
	check("затем он на экране, мир замер", menu.visible and tree.paused)
	await shot("finale_victory")
	await press(KEY_ESCAPE)
	check("и можно охотиться дальше", not tree.paused and not menu.visible)
	check("обычные боссы вернулись", not session.is_boss_held)


## Земля остаётся навсегда, а дары только до утра.
func _check_after() -> void:
	session.finish()
	Profile.load_from(Profile._path)
	check("после перезапуска земля на месте", Profile.lands() == 1)
	check("и платит дань", Profile.bonus(UpgradeData.Effect.RICH_BLOOD) >= Profile.TRIBUTE)
	Router.restart()
	await wait(0.5)
	bind_scene()
	check("новая ночь начинается без даров", Profile.bonus(UpgradeData.Effect.CLAWS) == 0.0)
	check("и с целыми печатями", conquest.taken() == 0 and conquest.phase == Conquest.Phase.SEALS)
	conquest.active = false
	director.active = false
	var overlord := spawner.spawn_overlord(Router.location.overlord, front(12.0), Profile.lands())
	check("следующий владыка сильнее", overlord.rank == EnemySpawner.OVERLORD_RANK + 1)
	check("и знает повадку", overlord.traits.size() == 1)
	kill_player()
	await wait(0.3)
	check("погибшему победу не объявят", conquest.phase == Conquest.Phase.SEALS)
