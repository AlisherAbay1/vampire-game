extends TestSuite
## Сила босса: её отдаёт только он сам, она растёт с его рангом, у каждой своя механика,
## а слияние с обычной силой её не портит.

const PLACE := Vector3(18, 0.1, 30)


func run() -> void:
	make_player_immortal()
	_every_boss_has_its_own()
	_fusion_keeps_the_temper()
	await _boss_gives_it_up()
	await _every_trophy_hurts()
	await _field_grows_on_graves()
	await _threads_share_pain()
	await _nest_grows_on_graves()
	await _sun_follows_the_gaze()
	await _guard_comes_back()
	await _shade_finishes_the_dying()
	await _loop_rewinds()
	await _cut_ignores_walls()
	await _lives_inside_a_sword()


func _bosses() -> Array[BossData]:
	var found: Array[BossData] = []
	for location in LocationData.all():
		for data in location.bosses:
			if data not in found:
				found.append(data)
	return found


func _trophies() -> Array[AbilityData]:
	var found: Array[AbilityData] = []
	for data in _bosses():
		found.append(data.trophy)
	return found


func _every_boss_has_its_own() -> void:
	var ids: Dictionary[StringName, bool] = {}
	var works: Dictionary[Script, bool] = {}
	for data in _bosses():
		check("%s отдаёт свою силу" % data.id, data.trophy != null and data.trophy.is_trophy)
		ids[data.trophy.id] = true
		works[(data.trophy.deliveries[0] as WorkDelivery).work] = true
	check("сила у каждого босса своя", ids.size() == _bosses().size())
	check("и механика тоже", works.size() == ids.size())
	var thieves: Array[String] = []
	for location in LocationData.all():
		for enemy in location.roster:
			if enemy.abilities.any(func(a: AbilityData) -> bool: return a.is_trophy):
				thieves.append(enemy.title)
	check("у обычных врагов её нет %s" % [thieves], thieves.is_empty())
	var inventory := AbilityInventory.new()
	inventory.learn_random(200)
	var lucky := _trophies().any(func(a: AbilityData) -> bool: return inventory.knows(a.id))
	check("случайно её не вспомнить", not lucky)
	inventory.free()


func _fusion_keeps_the_temper() -> void:
	var fire := ability_data("fire")
	for trophy in _trophies():
		var fused := AbilityFusion.combine(fire, trophy, FusionPath.default())
		var work := fused.deliveries[0] as WorkDelivery
		check(
			"«%s» осталось собой" % fused.title,
			work.work == (trophy.deliveries[0] as WorkDelivery).work and fused.is_trophy
		)
		check("и несёт обе природы", fused.touches.size() == 2 or trophy.element == fire.element)


func _boss_gives_it_up() -> void:
	for rank: int in [0, 3]:
		await reset_stage(PLACE)
		var data: BossData = place("city").bosses[0]
		var boss := spawn_first_boss(data, front(4.0))
		boss.rank = rank
		await wait(0.1)
		for i in 2:
			boss.next_stage()
		boss.states.transition(&"Weakened")
		await wait(0.1)
		var known := player.abilities.level_of(data.trophy.id)
		boss.global_position = front(2.5)
		player.absorber.start()
		await wait(1.0)
		var gained := player.abilities.level_of(data.trophy.id) - known
		check("босс ранга %d отдал свою силу, +%d" % [rank + 1, gained], gained == 3 + rank * 2)
		if rank == 0:
			await shot("trophy_banner")
	var inventory := player.abilities
	var slot := inventory.loadout.find(&"harvest")
	check("она под рукой", slot >= 0)
	_a_full_belt_makes_room()
	clear_enemies()


func _a_full_belt_makes_room() -> void:
	var inventory := AbilityInventory.new()
	for id: String in ["fire", "frost", "blood", "slam", "dash", "sword", "lightning"]:
		inventory.learn(ability_data(id), 5)
	inventory.owned[&"dash"].level = 2
	inventory.learn(ability_data("world_cut"), 3)
	check("полный пояс уступает место силе босса", inventory.loadout[4] == &"world_cut")
	inventory.free()


func _every_trophy_hurts() -> void:
	for trophy in _trophies():
		await reset_stage(PLACE)
		var crowd: Array[Enemy] = []
		for side: float in [-2.0, 0.0, 2.0]:
			crowd.append(_statue(front(7.0) + Vector3(side, 0, 0)))
		_cast(trophy)
		var time := (trophy.deliveries[0] as WorkDelivery).duration
		await wait(time + 0.6)
		var dealt := 0.0
		for enemy in crowd:
			dealt += enemy.health.maximum - enemy.health.current
		var whole := trophy.damage * 2.5
		check("«%s» бьёт сильно (%d)" % [trophy.title, dealt], dealt > whole)
		check("«%s» уходит сама" % trophy.title, _works().is_empty())
		_sweep()


func _field_grows_on_graves() -> void:
	await reset_stage(PLACE)
	_cast(ability_data("harvest"))
	await wait(0.6)
	var field: HarvestWork = _works()[0]
	var before := field._stalks.size()
	await _slay_near(field.global_position)
	check("погибший прорастает стеблем", field._stalks.size() == before + 1)
	_sweep()


func _threads_share_pain() -> void:
	await reset_stage(PLACE)
	var one := _statue(front(6.0))
	var other := _statue(front(9.0) + Vector3(3, 0, 0))
	_cast(ability_data("blood_threads"))
	await wait(0.6)
	var before := other.health.current
	one.take_hit(Hit.new(2000.0))
	await wait(0.3)
	var echo := before - other.health.current
	check("связанный чувствует чужую рану (%d)" % echo, echo > 600.0)
	_sweep()


func _nest_grows_on_graves() -> void:
	await reset_stage(PLACE)
	_cast(ability_data("hydra_nest"))
	await wait(0.4)
	var nest: HydraNestWork = _works()[0]
	var before := nest._heads.size()
	await _slay_near(nest.global_position)
	check("вместо одной смерти две головы", nest._heads.size() == before + 2)
	_sweep()


func _sun_follows_the_gaze() -> void:
	await reset_stage(PLACE)
	_cast(ability_data("sun_gaze"))
	await wait(0.4)
	var sun: SunGazeWork = _works()[0]
	player.rotation.y += PI
	await wait(3.5)
	var to := sun.global_position - player.global_position
	check("столб света идёт за взглядом", to.dot(player.look_forward()) > 0.0)
	_sweep()


func _guard_comes_back() -> void:
	await reset_stage(PLACE)
	_cast(ability_data("ice_guard"))
	var farthest := 0.0
	var last := 0.0
	for i in 43:
		await wait(0.1)
		if _works().is_empty():
			break
		var guard: IceGuardWork = _works()[0]
		for rider in guard._riders:
			if is_instance_valid(rider.body):
				last = guard.global_position.distance_to(rider.body.global_position)
				farthest = maxf(farthest, last)
	check("всадники уходят далеко (%.0f)" % farthest, farthest > 15.0)
	check("и возвращаются (%.0f)" % last, last < farthest * 0.6)
	_sweep()


func _shade_finishes_the_dying() -> void:
	await reset_stage(PLACE)
	var dying := _statue(front(6.0))
	dying.health.setup(1200.0)
	dying.health.restore(360.0)
	_cast(ability_data("reaper_shade"))
	await wait(1.2)
	var is_reaped := not is_instance_valid(dying) or dying.is_dead() or dying.can_be_absorbed()
	check("почти мёртвого жнёт с одного взмаха", is_reaped)
	_sweep()


func _loop_rewinds() -> void:
	await reset_stage(PLACE)
	var enemy := _statue(front(6.0))
	var home := enemy.global_position
	var fire := player.abilities.learn(ability_data("fire"))
	_cast(ability_data("time_loop"))
	await wait(0.4)
	enemy.take_hit(Hit.new(5000.0))
	enemy.global_position = home + Vector3(5, 0, 0)
	fire.cooldown_left = 90.0
	player.health.restore(player.health.maximum * 0.6)
	await wait(5.9)
	var lost := enemy.health.maximum - enemy.health.current
	check("рана повторилась (%d)" % lost, lost > 8500.0)
	check("враг снова там, где стоял", enemy.global_position.distance_to(home) < 2.0)
	check("перезарядка сброшена", fire.is_ready())
	check("здоровье вернулось", player.health.share() > 0.95)
	_sweep()


func _cut_ignores_walls() -> void:
	await reset_stage(PLACE)
	var hidden := _statue(front(12.0))
	_cast(ability_data("stone_wall"))
	await wait(0.8)
	var before := hidden.health.current
	_cast(ability_data("world_cut"))
	await wait(1.2)
	check("разрез достаёт за стеной", hidden.health.current < before - 600.0)
	_sweep()


## Любую силу босса можно вложить в меч: она выходит из него малой и не ломается.
func _lives_inside_a_sword() -> void:
	for trophy in _trophies():
		await reset_stage(PLACE)
		_statue(front(3.0))
		var sword := AbilityFusion.combine(ability_data("sword"), trophy, FusionPath.default())
		_cast(sword)
		await wait(0.2)
		var was_seen := false
		for i in player.melee.weapon.combo.size() * 9:
			player.melee.attack()
			await wait(0.1)
			was_seen = was_seen or not _works().is_empty()
		check("«%s» выходит из меча" % sword.title, was_seen)
		_sweep()


func _slay_near(at: Vector3) -> void:
	var data: EnemyData = enemy_data("thug").duplicate()
	data.speed = 0.0
	var victim := spawner.spawn(data, at + Vector3(1.0, 0.2, 0))
	victim.set_physics_process(false)
	victim.defeat(false)
	victim.queue_free()
	await wait(0.1)


func _cast(data: AbilityData) -> void:
	player.caster.cast(AbilityInstance.new(data))


func _statue(at: Vector3) -> Enemy:
	var data: EnemyData = enemy_data("knight").duplicate()
	data.speed = 0.0
	data.attacks = []
	var enemy := spawner.spawn(data, at)
	enemy.health.setup(500000.0)
	return enemy


func _works() -> Array[Node]:
	return tree.current_scene.get_children().filter(
		func(node: Node) -> bool: return node is Working and not node.is_queued_for_deletion()
	)


func _sweep() -> void:
	clear_enemies()
	player.melee.drop()
	for node in tree.current_scene.get_children():
		if node is Working or node is Projectile or node is Structure:
			node.queue_free()
