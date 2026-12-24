extends TestSuite
## Каждый враг доходит до героя и пользуется всеми своими атаками.


func run() -> void:
	for data in spawner.roster:
		await _reaches_player(data)
	await _splits()


func _reaches_player(data: EnemyData) -> void:
	heal_player()
	spawner.spawn(data, Vector3(54, 0.1, 27))
	check("%s: нашёл и ударил героя" % data.title, await wait_until(is_player_hurt, 60.0))
	clear_enemies()
	for attack in data.attacks:
		heal_player()
		var enemy := spawner.spawn(data, front(maxf(attack.min_distance, 1.2 + data.radius)))
		await wait(0.1)
		enemy.states.transition(&"Windup", {"attack": attack})
		if attack is not SummonAttack:
			var kind: String = attack.get_script().get_global_name()
			check("%s: %s попадает" % [data.title, kind], await wait_until(is_player_hurt, 4.0))
		clear_enemies()
	await wait(0.1)


func _splits() -> void:
	var data := enemy_data("slime")
	var slime := spawner.spawn(data, front(6.0))
	await wait(0.1)
	hit(slime, 9999.0)
	hit(slime, 9999.0)
	await wait(0.3)
	var pieces := tree.get_nodes_in_group(&"enemies").filter(
		func(enemy: Enemy) -> bool: return enemy.data == data.split_into
	)
	check("убитый слизень распадается", pieces.size() == data.split_count)
	clear_enemies()
