extends TestSuite
## Каждая способность из abilities/data наносит урон и перезаряжается.


func run() -> void:
	make_player_immortal()
	for file in ResourceLoader.list_directory("res://abilities/data/"):
		if file.ends_with(".tres"):
			await _works(load("res://abilities/data/" + file))
	_levels_up()


func _works(data: AbilityData) -> void:
	await _reset_stage()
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
	check("%s: наносит урон" % data.title, await wait_until(hurt, 4.0))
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


func _levels_up() -> void:
	for i in AbilityData.MAX_LEVEL + 10:
		player.abilities.learn(ability_data("fire"))
	check("уровень растёт до предела", player.abilities.level_of(&"fire") == AbilityData.MAX_LEVEL)


## Способности строят стены и уносят героя: каждая начинает с чистого места.
func _reset_stage() -> void:
	for child in player.get_parent().get_children():
		if child is Structure:
			child.queue_free()
	player.global_position = Vector3(0, 0.1, 6)
	player.velocity = Vector3.ZERO
	await wait(0.1)
