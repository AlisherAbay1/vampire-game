extends TestSuite
## Каждая способность из abilities/data наносит урон и перезаряжается.


func run() -> void:
	make_player_immortal()
	for file in ResourceLoader.list_directory("res://abilities/data/"):
		if file.ends_with(".tres"):
			await _works(load("res://abilities/data/" + file))
	_levels_up()
	await _point_blank()
	await _minion_climbs()


func _works(data: AbilityData) -> void:
	await reset_stage(Vector3(0, 0.1, 6))
	player.abilities.loadout.fill(&"")
	player.abilities.owned.clear()
	player.abilities.learn(data)
	player.abilities.select_id(data.id)
	var enemy := spawner.spawn(enemy_data("golem"), front(4.0))
	await wait(0.1)
	var before := enemy.health.current
	check("%s: применяется" % data.title, player.caster.cast_selected())
	check("%s: повторно сразу нельзя" % data.title, not player.caster.cast_selected())
	if not player.melee.weapon.is_claws():
		await wait(0.4)
		enemy.global_position = front(3.0)
		player.melee.attack()
	await wait(0.16)
	await shot("3_ability_%s" % data.id)
	var hurt := func() -> bool: return enemy.health.current < before
	var work := data.deliveries[0] as WorkDelivery
	var patience := work.duration + 1.0 if work else 4.0
	check("%s: наносит урон" % data.title, await wait_until(hurt, patience))
	var ability := player.abilities.current()
	for delivery in data.deliveries:
		if delivery is DashDelivery and delivery.count > 1:
			await wait(delivery.count * (delivery.time + 0.1))
	await wait(ability.active_left + 0.1)
	if data.active_time() > 0.0:
		var full := absf(ability.cooldown_left - data.cooldown) < 0.3
		check("%s: перезарядка после окончания" % data.title, full)
	player.melee.drop()
	check("%s: столкновения на месте" % data.title, player.collision_mask == 5)
	clear_enemies()
	await wait(0.3)


## Вплотную снаряд летит туда, куда смотрит вампир, а не назад из-за спины врага.
func _point_blank() -> void:
	await reset_stage(Vector3(0, 0.1, 6))
	master(["fire"])
	var line := player.head.launch_line(0.5)
	check("снаряд летит по взгляду", line[1].dot(player.head.direction()) > 0.9)
	var enemy := spawner.spawn(enemy_data("thug"), front(1.0))
	await wait(0.1)
	enemy.global_position = front(1.0)
	line = player.head.launch_line(0.5)
	check("и вплотную к врагу тоже", line[1].dot(player.head.direction()) > 0.9)
	var before := enemy.health.current
	player.caster.cast_selected()
	var hurt := func() -> bool: return enemy.health.current < before
	check("в упор способность ранит", await wait_until(hurt, 1.0))
	clear_enemies()


## Тень бьёт только тех, до кого дотянулась, даже если враг высоко.
func _minion_climbs() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var enemy := spawner.spawn(enemy_data("golem"), front(4.0))
	enemy.set_physics_process(false)
	enemy.global_position.y = 9.0
	var gaps := []
	var minion := ShadowMinion.new()
	minion.form = enemy_data("thug")
	minion.position = front(4.0)
	minion.master = player
	minion.strike = func(victim: Enemy) -> void: gaps.append(victim.gap_to(minion.global_position))
	player.get_parent().add_child(minion)
	await wait(0.5)
	check("снизу тень не достаёт", gaps.is_empty())
	await wait(2.0)
	check("она поднимается и бьёт", not gaps.is_empty() and gaps.max() <= ShadowMinion.REACH)
	minion.queue_free()
	clear_enemies()


func _levels_up() -> void:
	var fire := player.abilities.learn(ability_data("fire"))
	var before := fire.level
	fire.train(fire.next_step())
	check("способность растёт от применения", fire.level == before + 1)
	var calls := []
	player.abilities.matured.connect(func(ability: AbilityInstance) -> void: calls.append(ability))
	for i in AbilityData.LEVELS_PER_RANK + 10:
		player.abilities.learn(ability_data("fire"))
	check("уровень растёт до предела", fire.is_mature() and fire.level == fire.data.level_cap())
	check("о готовности к слиянию сообщают один раз", calls == [fire])
