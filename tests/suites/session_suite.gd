extends TestSuite
## Ход партии: расписание боссов, толпа, поражение и перезапуск.


func run() -> void:
	make_player_immortal()
	director.active = true
	director.start_count = 0
	director.max_count = 0
	while session.kills < session.kills_per_boss:
		if session.boss:
			check("босс не выходит раньше срока", false)
			break
		var victim := spawner.spawn(enemy_data("thug"), Vector3(54, 0.1, 27))
		hit(victim, 9999.0)
		hit(victim, 9999.0)
	await wait(0.2)
	check("босс выходит в срок", session.boss != null)
	check("до следующего полный срок", session.kills_to_boss() == session.kills_per_boss)
	if session.boss:
		session.boss = null
	clear_enemies()

	director.start_count = 16
	director.max_count = 24
	director.spawn_interval = 0.1
	await wait(11.0)
	check("толпа собралась", tree.get_nodes_in_group(&"enemies").size() >= 12)
	await shot("5_crowd")

	player.take_hit(Hit.new(1000000.0))
	await wait(0.6)
	check("герой может погибнуть", player.is_dead())
	await shot("6_death")
	await press(KEY_R)
	await wait(0.5)
	bind_scene()
	check("R начинает заново", not player.is_dead() and player.abilities.owned.is_empty())
