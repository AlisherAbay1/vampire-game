extends TestSuite
## Каждый босс проходит все стадии с разными обликами.


func run() -> void:
	make_player_immortal()
	player.global_position = arena()
	for data in bosses():
		await _fight(data)


func bosses() -> Array[BossData]:
	return director.bosses


## Просторное место для боя.
func arena() -> Vector3:
	return Vector3(18, 0.1, 30)


func _fight(data: BossData) -> void:
	var boss := spawner.spawn_boss(data, front(7.0))
	var models := {}
	for stage in data.stages.size():
		models[data.stages[stage].model] = true
		await _stage(boss, stage)
	check("%s: у стадий разные модели" % data.id, models.size() == data.stages.size())
	check("%s: в конце можно поглотить" % data.id, boss.can_be_absorbed())
	boss.global_position = front(3.0)
	player.absorber.start()
	await wait(1.0)
	check("%s: повержен" % data.id, session.boss == null)
	clear_enemies()
	await wait(0.3)


func _stage(boss: Boss, stage: int) -> void:
	heal_player()
	boss.global_position = front(7.0 + stage)
	await wait(2.0)
	var dressed := boss.data == boss.boss_data.stages[stage]
	check("%s: стадия %d" % [boss.data.title, stage + 1], boss.stage == stage and dressed)
	boss.global_position = front(6.5 + stage * 1.5)
	boss.model.rotation.y = player.rotation.y + PI
	boss.velocity = Vector3.ZERO
	boss.states.transition(&"Chase")
	await wait(0.35)
	await shot("4_%s_%d" % [boss.boss_data.id, stage + 1])
	check("%s: бьёт героя" % boss.data.title, await wait_until(is_player_hurt, 15.0))
	for attack in boss.data.attacks:
		boss.states.transition(&"Windup", {"attack": attack})
		await wait(attack.windup + 1.2)
	boss.states.transition(&"Chase")
	hit(boss, 999999.0)
	if stage < boss.stage_count() - 1:
		check("%s: не слабеет раньше срока" % boss.data.title, not boss.can_be_absorbed())
		await wait(2.6)
