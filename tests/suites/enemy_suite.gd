extends TestSuite
## Каждый враг доходит, бьёт, слабеет и поглощается.


func run() -> void:
	for data in spawner.roster:
		await _reaches_player(data)
	for data in spawner.roster:
		await _can_be_absorbed(data)


func _reaches_player(data: EnemyData) -> void:
	heal_player()
	spawner.spawn(data, Vector3(54, 0.1, 27))
	check("%s: нашёл и ударил героя" % data.title, await wait_until(is_player_hurt, 60.0))
	clear_enemies()
	await wait(0.1)


func _can_be_absorbed(data: EnemyData) -> void:
	heal_player()
	var health_before := player.health.maximum
	var enemy := spawner.spawn(data, front(2.4))
	await wait(0.1)
	player.absorber.start()
	check("%s: здорового поглотить нельзя" % data.title, not player.absorber.is_absorbing())
	for i in 60:
		if enemy.can_be_absorbed():
			break
		heal_player()
		enemy.global_position = front(1.8 + data.radius)
		player.melee.attack()
		await wait(0.1)
		if i == 1:
			await shot("2_enemy_%s" % data.id)
		await wait(0.3)
	check("%s: ослаб от когтей" % data.title, enemy.can_be_absorbed())
	enemy.global_position = front(1.8 + data.radius)
	player.health.restore(50.0)
	player.absorber.start()
	await wait(1.0)
	check("%s: поглощение лечит" % data.title, player.health.current > 50.0)
	if data.bonus_health > 0.0:
		check("%s: растёт запас здоровья" % data.title, player.health.maximum > health_before)
	if not data.abilities.is_empty():
		var learned := data.abilities.any(
			func(ability: AbilityData) -> bool: return player.abilities.knows(ability.id)
		)
		check("%s: отдал способность" % data.title, learned)
	clear_enemies()
