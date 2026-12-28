extends TestSuite
## Передвижение, пауза и навигация.


func run() -> void:
	check("герой стоит на земле", player.is_on_floor())
	check("навигация построена", city.navigation_mesh.get_polygon_count() > 0)
	await shot("1_start")

	var start := player.global_position
	Input.action_press(&"move_back")
	await wait(0.5)
	Input.action_release(&"move_back")
	check("герой ходит", player.global_position.distance_to(start) > 1.5)

	await press(KEY_ESCAPE)
	check("Esc ставит на паузу", tree.paused)
	await press(KEY_ESCAPE)
	check("Esc снимает паузу", not tree.paused)

	await _check_jumps()
	await _check_walls()
	await _check_wall_bat()
	await _check_bat()


func _check_jumps() -> void:
	player.global_position = Vector3(18, 0.1, 18)
	await wait(0.3)
	var top := await _highest(func() -> void: _tap(&"jump"), 1.0)
	await wait(0.5)
	var double := func() -> void:
		_tap(&"jump")
		await wait(0.35)
		_tap(&"jump")
	var higher := await _highest(double, 1.0)
	check("второй прыжок выше первого: %.1f и %.1f м" % [top, higher], higher > top + 1.0)
	await wait(0.6)


func _check_walls() -> void:
	# Жилой дом: взбегаем по стене на крышу.
	var home := _find_wall()
	player.global_position = home.position + home.normal * 0.7 + Vector3.UP * 0.1
	player.rotation.y = atan2(home.normal.x, home.normal.z)
	await wait(0.2)
	Input.action_press(&"move_forward")
	_tap(&"jump")
	var clings := func() -> bool: return player.motor.is_in(&"WallRun")
	check("цепляется за стену", await wait_until(clings, 1.0))
	player.absorber.started.emit()
	check("занявшись жертвой, отпускает стену", player.motor.is_in(&"Walk"))
	check("и цепляется снова", await wait_until(clings, 1.0))
	await wait(0.4)
	await shot("1_wall")
	var on_roof := func() -> bool: return player.is_on_floor() and player.global_position.y > 5.0
	check("взбегает на крышу", await wait_until(on_roof, 4.0))
	Input.action_release(&"move_forward")
	await shot("1_roof")


func _check_wall_bat() -> void:
	var home := _find_wall()
	player.global_position = home.position + home.normal * 0.7 + Vector3.UP * 0.1
	player.rotation.y = atan2(home.normal.x, home.normal.z)
	await wait(0.2)
	Input.action_press(&"move_forward")
	_tap(&"jump")
	await wait_until(func() -> bool: return player.motor.is_in(&"WallRun"), 1.0)
	await press(KEY_F)
	check("F работает и на стене", player.motor.is_bat())
	Input.action_release(&"move_forward")
	await press(KEY_F)
	player.motor.bat_cooldown_left = 0.0


func _check_bat() -> void:
	player.global_position = Vector3(18, 0.1, 18)
	player.rotation.y = 0.0
	player.head.rotation.x = 0.5
	await wait(0.3)
	await press(KEY_F)
	check("F превращает в летучую мышь", player.motor.is_bat())
	Input.action_press(&"move_forward")
	await wait(1.2)
	check("летучая мышь летит вверх", player.global_position.y > 6.0)
	await shot("1_bat")
	Input.action_release(&"move_forward")
	await press(KEY_F)
	check("F возвращает облик", not player.motor.is_bat())
	check("превращение перезаряжается", player.motor.bat_cooldown_left > 0.0)
	player.head.rotation.x = 0.0


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await wait(0.05)
	Input.action_release(action)


func _highest(action: Callable, time: float) -> float:
	var from := player.global_position.y
	var top := from
	action.call()
	for i in int(time * 60.0):
		await wait(0.016)
		top = maxf(top, player.global_position.y)
	return top - from


## Ближайшая к улице высокая стена.
func _find_wall() -> Dictionary:
	for z in range(-80, 80, 3):
		var hit := _look_left(z, 5.0)
		if not hit.is_empty() and absf(hit.normal.y) < 0.1 and _look_left(z, 13.0).is_empty():
			hit.position.y = 0.0
			return hit
	return {}


func _look_left(z: float, height: float) -> Dictionary:
	var from := Vector3(18, height, z)
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.LEFT * 14.0, Layers.WORLD)
	return player.get_world_3d().direct_space_state.intersect_ray(query)
