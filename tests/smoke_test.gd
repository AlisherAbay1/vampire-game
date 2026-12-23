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
	for type in [&"thug", &"pyro", &"runner", &"brute"]:
		player.health = player.max_health
		var enemy = spawner.spawn(type, Vector3(54, 0.1, 27))
		var waited := 0.0
		while player.health >= player.max_health and waited < 60.0:
			await _wait(0.25)
			waited += 0.25
		_check("%s нашёл и ударил героя" % type, player.health < player.max_health)
		enemy.queue_free()
		await _wait(0.1)
	player.health = player.max_health

	# Поглощение каждой силы когтями
	for type in [&"pyro", &"runner", &"brute"]:
		var enemy = spawner.spawn(type, _front(player, 2.0))
		await _wait(0.1)
		player.start_absorb()
		_check("здорового врага (%s) поглотить нельзя" % type, player._absorbing == null)
		for i in 20:
			if enemy.can_be_absorbed():
				break
			enemy.global_position = _front(player, 1.8)
			player.claw()
			await _wait(0.4)
		_check("%s ослаб от когтей" % type, enemy.can_be_absorbed())
		enemy.global_position = _front(player, 1.8)
		player.health = 50.0
		var power: StringName = enemy.power
		player.start_absorb()
		await _wait(0.4)
		await _shot("2_absorb_%s" % type)
		await _wait(0.7)
		_check("получена сила %s" % power, player.powers.get(power, 0) == 1)
		_check("поглощение лечит", player.health > 50.0)

	# Каждая сила наносит урон
	for id in [&"fire", &"dash", &"slam"]:
		var target = spawner.spawn(&"brute", _front(player, 4.0))
		await _wait(0.1)
		var before: float = target.health
		player.select_power(id)
		player.use_selected_power()
		await _wait(0.12)
		await _shot("3_power_%s" % id)
		await _wait(0.6)
		_check("сила %s наносит урон" % id, target.health < before)
		target.queue_free()
		await _wait(0.2)
	_check("после рывка столкновения вернулись", player.collision_mask == 5)

	# Повторное поглощение повышает уровень
	player.gain_power(&"fire")
	_check("сила растёт", player.powers[&"fire"] == 2)

	# Обычная игра: толпа нападает
	spawner.active = true
	spawner.start_count = 16
	spawner.spawn_interval = 0.1
	player.max_health = 100000.0
	player.health = 100000.0
	await _wait(9.0)
	_check("толпа собралась", get_nodes_in_group("enemies").size() >= 12)
	await _shot("4_crowd")

	player.take_damage(1000000.0)
	await _wait(0.6)
	_check("герой может погибнуть", player.is_dead)
	await _shot("5_death")
	await _press(KEY_R)
	await _wait(0.5)
	var fresh = current_scene.get_node("Player")
	_check("R начинает заново", not fresh.is_dead and fresh.health == fresh.max_health and fresh.powers.is_empty())

	print("ИТОГ: ", "всё работает" if _failed == 0 else "провалено проверок: %d" % _failed)
	quit(1 if _failed > 0 else 0)


func _front(player: Node3D, distance: float) -> Vector3:
	return player.global_position + player._camera_forward() * distance + Vector3.UP * 0.1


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


func _shot(file: String) -> void:
	if _shots == "":
		return
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false
	root.get_texture().get_image().save_png(_shots.path_join(file + ".png"))
