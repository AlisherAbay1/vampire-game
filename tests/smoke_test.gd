extends SceneTree
## Проверка основной механики на настоящей сцене:
##   godot --headless --path . -s tests/smoke_test.gd
## Код выхода 0, если всё работает. С ключом "-- --shots=ПАПКА" сохраняет кадры.

var _failed := 0
var _shots := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots = arg.trim_prefix("--shots=")
	# Рисуем только сами кадры, иначе без видеокарты проверка идёт очень долго.
	RenderingServer.render_loop_enabled = false
	_run()


func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await _wait(0.5)
	var main := current_scene
	var player = main.get_node("Player")
	var spawner = main.get_node("Spawner")
	var city = main.get_node("City")
	spawner.active = false
	for enemy in get_nodes_in_group("enemies"):
		enemy.queue_free()
	await _wait(0.5)

	_check("герой стоит на земле", player.is_on_floor())
	_check("навигация построена", city.navigation_mesh.get_polygon_count() > 0)
	await _shot("1_start")

	# Ходьба
	var start: Vector3 = player.global_position
	Input.action_press("move_back")
	await _wait(0.5)
	Input.action_release("move_back")
	_check("герой ходит", player.global_position.distance_to(start) > 1.5)

	# Пауза с клавиатуры
	await _press(KEY_ESCAPE)
	_check("Esc ставит на паузу", paused)
	await _press(KEY_ESCAPE)
	_check("Esc снимает паузу", not paused)

	# Все типы врагов добираются до героя из-за домов и бьют
	for type: StringName in Enemy.TYPES:
		player.health = player.max_health
		var enemy = spawner.spawn(type, Vector3(54, 0.1, 27))
		var waited := 0.0
		while player.health >= player.max_health and waited < 60.0:
			await _wait(0.25)
			waited += 0.25
		_check("%s нашёл и ударил героя" % type, player.health < player.max_health)
		_clear()
		await _wait(0.1)
	player.health = player.max_health

	# Поглощение каждой силы когтями
	for type in [&"pyro", &"runner", &"brute", &"knight", &"golem", &"storm"]:
		var enemy = spawner.spawn(type, _front(player, 2.4))
		await _wait(0.1)
		player.start_absorb()
		_check("здорового врага (%s) поглотить нельзя" % type, player._absorbing == null)
		for i in 60:
			if enemy.can_be_absorbed():
				break
			player.health = player.max_health
			enemy.global_position = _front(player, 1.8 + enemy.radius())
			player.claw()
			await _wait(0.1)
			if i == 1:
				await _shot("1_claw_%s" % type)
			await _wait(0.3)
		_check("%s ослаб от когтей" % type, enemy.can_be_absorbed())
		enemy.global_position = _front(player, 1.8 + enemy.radius())
		player.health = 50.0
		var power: StringName = enemy.power
		player.start_absorb()
		await _wait(0.4)
		if type == &"knight":
			await _shot("2_absorb")
		await _wait(0.7)
		_check("получена сила %s" % power, player.powers.get(power, 0) == 1)
		_check("поглощение лечит", player.health > 50.0)

	# Каждая сила наносит урон
	player.gain_power(&"blood")
	for id in Powers.ORDER:
		player.health = player.max_health
		var target = spawner.spawn(&"golem", _front(player, 4.0))
		await _wait(0.1)
		var before: float = target.health
		player.select_power(id)
		player.use_selected_power()
		if id == &"sword":
			await _wait(0.4)
			target.global_position = _front(player, 3.0)
			player.claw()
		await _wait(0.14)
		await _shot("3_power_%s" % id)
		if id == &"frost":
			_check("лёд замораживает", target._frozen > 0.0)
		await _wait(0.6)
		_check("сила %s наносит урон" % id, target.health < before)
		_clear()
		await _wait(0.2)
	_check("после рывка столкновения вернулись", player.collision_mask == 5)

	# Меч горит 10 секунд, затем столько же перезаряжается
	await _wait(1.0)
	_check("меч ещё горит", player.sword_time > 3.0)
	await _wait(player.sword_time + 0.1)
	_check("меч погас, перезарядка 10 секунд", player.sword_time == 0.0 and absf(player.cooldowns[&"sword"] - 10.0) < 0.3)

	# Повторное поглощение повышает уровень выше прежнего предела
	for i in 30:
		player.gain_power(&"fire")
	_check("сила растёт до 20 уровня", player.powers[&"fire"] == Powers.MAX_LEVEL and Powers.MAX_LEVEL == 20)

	# Зверь увеличивает запас здоровья
	var beast = spawner.spawn(&"beast", _front(player, 2.5))
	await _wait(0.1)
	beast.take_damage(beast.health)
	player.start_absorb()
	await _wait(1.0)
	_check("кровь зверя даёт +10 здоровья", player.max_health == 110.0)

	# Босс выходит на 40-й победе и проходит три стадии
	player.max_health = 100000.0
	player.health = 100000.0
	player.global_position = Vector3(18, 0.1, 30)
	spawner.active = true
	spawner.start_count = 0
	spawner.max_count = 0
	while spawner.kills < 40:
		_check_quiet(spawner.boss == null, "босс вышел раньше срока")
		var victim = spawner.spawn(&"thug", Vector3(54, 0.1, 27))
		victim.take_damage(9999.0)
		victim.take_damage(9999.0)
	await _wait(0.2)
	var boss = spawner.boss
	_check("босс вышел после 40 побед", boss != null)
	var models := {}
	for stage in 3:
		player.health = player.max_health
		boss.global_position = _front(player, 7.0 + stage)
		await _wait(2.0)
		_check("босс, стадия %d: %s" % [stage + 1, boss.title()], boss.stage == stage)
		models[boss.stats.model] = true
		boss.global_position = _front(player, 6.5 + stage * 1.5)
		boss.model.rotation.y = player.rotation.y + PI
		boss.state = Enemy.State.CHASE
		boss.velocity = Vector3.ZERO
		await _wait(0.35)
		await _shot("4_boss_%d" % (stage + 1))
		var waited := 0.0
		while player.health >= player.max_health and waited < 15.0:
			await _wait(0.25)
			waited += 0.25
		_check("босс бьёт героя", player.health < player.max_health)
		for attack in boss.stats.attacks:
			boss._strike(attack)
			await _wait(1.2)
		boss.state = Enemy.State.CHASE
		boss.take_damage(99999.0)
		if stage < 2:
			_check("босс не слабеет раньше третьей стадии", not boss.can_be_absorbed())
			await _wait(2.6)
	_check("у стадий разные модели", models.size() == 3)
	_check("после третьей стадии босса можно поглотить", boss.can_be_absorbed())
	boss.global_position = _front(player, 3.0)
	player.start_absorb()
	await _wait(1.0)
	_check("за босса даётся Кровавая буря", player.powers[&"blood"] == 2 and spawner.boss == null)
	_check("следующий босс ещё через 40 побед", spawner._next_boss == 80)
	_clear()
	await _wait(0.2)

	# Обычная игра: толпа нападает
	spawner.active = true
	spawner.start_count = 16
	spawner.max_count = 24
	spawner.spawn_interval = 0.1
	player.max_health = 100000.0
	player.health = 100000.0
	await _wait(11.0)
	_check("толпа собралась", get_nodes_in_group("enemies").size() >= 12)
	await _shot("5_crowd")

	player.take_damage(1000000.0)
	await _wait(0.6)
	_check("герой может погибнуть", player.is_dead)
	await _shot("6_death")
	await _press(KEY_R)
	await _wait(0.5)
	var fresh = current_scene.get_node("Player")
	_check("R начинает заново", not fresh.is_dead and fresh.health == fresh.max_health and fresh.powers.is_empty())

	print("ИТОГ: ", "всё работает" if _failed == 0 else "провалено проверок: %d" % _failed)
	quit(1 if _failed > 0 else 0)


func _front(player: Node3D, distance: float) -> Vector3:
	return player.global_position + player.look_forward() * distance + Vector3.UP * 0.1


func _press(key: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(0.05)


func _wait(seconds: float) -> void:
	for i in ceili(seconds * Engine.physics_ticks_per_second):
		await physics_frame


func _check(what: String, ok: bool) -> void:
	print("[ok] " if ok else "[ОШИБКА] ", what)
	if not ok:
		_failed += 1


func _check_quiet(ok: bool, problem: String) -> void:
	if not ok:
		_check(problem, false)


func _clear() -> void:
	for enemy in get_nodes_in_group("enemies"):
		enemy.remove_from_group("enemies")
		enemy.queue_free()


func _shot(file: String) -> void:
	if _shots == "":
		return
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(_shots.path_join(file + ".png"))
