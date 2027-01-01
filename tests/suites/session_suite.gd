extends TestSuite
## Ход партии: расписание боссов, толпа, поражение и перезапуск.


func run() -> void:
	make_player_immortal()
	_check_pace()
	await _check_boss_countdown()
	await _check_crowd()

	kill_player()
	await wait(0.6)
	check("герой может погибнуть", player.is_dead())
	await shot("6_death")
	await press(KEY_R)
	await wait(0.5)
	bind_scene()
	check("R начинает заново", not player.is_dead() and player.abilities.owned.is_empty())
	await _check_absent_player()


## Игрок свернул окно. Забег не должен идти без него, даже если начался уже после этого.
func _check_absent_player() -> void:
	look_away(true)
	check("без игрока забег встаёт на паузу", tree.paused)
	Router.restart()
	await wait(0.5)
	bind_scene()
	var menu: PauseMenu = tree.current_scene.get_node("Menu/PauseMenu")
	check("начатый без него тоже ждёт", tree.paused and menu.visible)
	check("и мышь свободна", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	look_away(false)
	check("сам он не продолжится", tree.paused)
	await press(KEY_ESCAPE)
	check("Esc возвращает в бой", not tree.paused and not menu.visible)
	Router.restart()
	await wait(0.5)
	bind_scene()
	check("при игроке забег начинается сразу", not tree.paused)


## Чем дальше зашёл вампир, тем гуще толпа, крупнее стаи и короче передышки.
func _check_pace() -> void:
	var pace := HuntPace.new()
	var dice := RandomNumberGenerator.new()
	var long_ago := 3600.0
	var limits: Array[int] = []
	for kills: int in [0, 100, 300, 800]:
		limits.append(pace.limit(kills, long_ago))
	check("толпа растёт с победами: %s" % [limits], limits[0] == pace.max_count)
	for i in range(1, limits.size()):
		check("толпа %d гуще прошлой" % i, limits[i] > limits[i - 1] + 5)
	check("вначале враги выходят по одному", pace.pack_size(0, dice) == 1)
	var packs := range(60).map(func(_i: int) -> int: return pace.pack_size(800, dice))
	check("в разгар охоты выходят стаями", packs.max() >= 6)
	check("передышки короче", pace.interval(800) < pace.interval(0))
	pace.capacity = 0.3
	check("слабый компьютер получает толпу реже", pace.limit(800, long_ago) < limits[3])
	pace.capacity = 1.0
	check("и полную, когда справляется", pace.limit(800, long_ago) == limits[3])


## До босса считаются только победы без босса, и каждый раз их нужно больше.
func _check_boss_countdown() -> void:
	director.active = true
	director.pace.start_count = 0
	director.pace.max_count = 0
	director.pace.late_count = 0
	director.pace.count_with_boss = -1
	director.pace.late_count_with_boss = -1
	await _defeat(session.kills_per_boss - 1)
	check("босс не выходит раньше срока", session.boss == null)
	await _defeat(1)
	await wait(0.2)
	check("босс выходит в срок", session.boss != null)
	await _defeat(30)
	check("во время боя отсчёт стоит", session.kills_to_boss() == 0)
	session.boss.defeat(true)
	clear_enemies()
	var next := session.kills_per_boss + session.kills_step
	check("после боя полный новый срок", session.kills_to_boss() == next)
	await _defeat(next - 1)
	check("второй босс ждёт дольше", session.boss == null)
	await _defeat(1)
	await wait(0.2)
	check("второй босс вышел", session.boss != null)
	session.boss = null
	clear_enemies()


func _defeat(count: int) -> void:
	for i in count:
		var victim := spawner.spawn(enemy_data("thug"), Vector3(54, 0.1, 27))
		hit(victim, 1e6)
		hit(victim, 1e6)
	await wait(0.1)


func _check_crowd() -> void:
	director.pace.start_count = 16
	director.pace.max_count = 24
	director.pace.spawn_interval = 0.1
	director.pace.late_interval = 0.1
	await wait(11.0)
	check("толпа собралась", tree.get_nodes_in_group(&"enemies").size() >= 12)
	await shot("5_crowd")
