extends TestSuite
## Надёжность: сохранение, плавность картинки, страховки и ошибки, найденные ревью.

const TRUE_PROFILE := TestRunner.TEST_PROFILE


## Смотрит в самом конце кадра, когда всё уже встало на свои места.
class Watcher:
	extends Node

	var look: Callable

	func _init() -> void:
		process_priority = 100

	func _process(_delta: float) -> void:
		look.call()


func run() -> void:
	_saves_survive()
	_boss_loot_is_banked()
	await _slow_motion_holds()
	await _view_is_smooth()
	await _nobody_falls_forever()
	await _early_jump_counts()
	await _stages_change_map()
	await _monster_bolts_fly_straight()
	await _sight_is_fresh()
	await _fires_flicker_apart()


## Файл испорчен или пропал посреди записи: прогресс берётся из запасного.
func _saves_survive() -> void:
	for blood: int in [500, 777]:
		Profile.blood = blood
		Profile.save()
	Profile.load_from(TRUE_PROFILE)
	check("сохранение читается обратно", Profile.blood == 777)
	var file := FileAccess.open(TRUE_PROFILE, FileAccess.WRITE)
	file.store_string("[run]\nblood=7")
	file.close()
	file = FileAccess.open(TRUE_PROFILE, FileAccess.WRITE)
	file.store_string("[run]\nlevels=Dictionary[Stri")
	file.close()
	Profile.load_from(TRUE_PROFILE)
	check("испорченный файл не обнуляет прогресс", Profile.blood == 500)
	Profile.save()
	DirAccess.remove_absolute(TRUE_PROFILE)
	Profile.save()
	DirAccess.rename_absolute(TRUE_PROFILE, TRUE_PROFILE + Profile.BACKUP)
	Profile.load_from(TRUE_PROFILE)
	check("пропавший файл тоже", Profile.blood == 500)
	Profile.save()


func _boss_loot_is_banked() -> void:
	var stock := Profile.blood
	var boss := spawner.spawn_boss(director.bosses[0], front(12.0))
	boss.defeat(true)
	var loot := session.blood
	check("добыча за босса сразу в копилке", loot > 0 and Profile.blood == stock + loot)
	session.finish()
	check("и второй раз не считается", Profile.blood == stock + loot)
	session._finished = false
	boss.queue_free()


## Второе замедление не обрывается, когда кончается первое.
func _slow_motion_holds() -> void:
	var feedback: CombatFeedback = tree.current_scene.get_node("Feedback/Combat")
	feedback._slow_down(0.35, 0.6)
	await _frames(20)
	feedback._slow_down(0.25, 1.2)
	await _frames(25)
	check("новое замедление держится", is_equal_approx(Engine.time_scale, 0.25))
	var real_steps := Engine.physics_ticks_per_second * Engine.time_scale
	check("и мир движется плавно: %d шагов в секунду" % real_steps, absf(real_steps - 60.0) < 1.0)
	await _frames(60)
	check("потом время идёт как обычно", is_equal_approx(Engine.time_scale, 1.0))
	check("и физика тоже", Engine.physics_ticks_per_second == 60)


## Монитор быстрее физики: камера и враги не должны стоять по нескольку кадров и прыгать.
func _view_is_smooth() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var enemy := spawner.spawn(enemy_data("thug"), front(14.0))
	enemy.health.setup(1e6)
	Engine.physics_ticks_per_second = 25
	Input.action_press(&"move_back")
	await wait(1.0)
	var eyes: Array[Vector3] = []
	var figures: Array[Vector3] = []
	var watcher := Watcher.new()
	watcher.look = func() -> void:
		eyes.append(player.head.global_position)
		figures.append(enemy.model._figure.global_position)
	tree.root.add_child(watcher)
	await _frames(40)
	watcher.free()
	Input.action_release(&"move_back")
	Engine.physics_ticks_per_second = 60
	check("камера плывёт ровно: рывок %.2f" % _jerk(eyes), _jerk(eyes) < 1.3)
	check("враги тоже: рывок %.2f" % _jerk(figures), _jerk(figures) < 1.6)
	var aim := player.head.eyes()
	var truth := player.global_position + Vector3.UP * PlayerHead.EYES
	check("а прицел считается от настоящих глаз", aim.distance_to(truth) < 0.1)
	clear_enemies()


## Во сколько раз самый большой шаг картинки больше среднего.
func _jerk(places: Array[Vector3]) -> float:
	var longest := 0.0
	for i in range(1, places.size()):
		longest = maxf(longest, places[i].distance_to(places[i - 1]))
	return longest / (places[0].distance_to(places[-1]) / (places.size() - 1))


func _nobody_falls_forever() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var enemy := spawner.spawn(enemy_data("thug"), Vector3(20, -20, 20))
	player.global_position.y = -20.0
	await wait(FallGuard.CHECK_TIME + 0.3)
	check("провалившийся вампир снова на улице", player.global_position.y > -1.0)
	check("и враг тоже", enemy.global_position.y > -1.0)
	clear_enemies()


## Прыжок нажат за миг до приземления, прыжки в воздухе кончились.
func _early_jump_counts() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	player.global_position.y = 0.6
	player.velocity.y = -5.0
	var walk: WalkState = player.motor.get_node("Walk")
	walk._air_time = 1.0
	player.motor.jumps_left = 0
	Input.action_press(&"jump")
	await wait(0.04)
	Input.action_release(&"jump")
	var rises := func() -> bool: return player.velocity.y > 4.0
	check("прыжок перед самым приземлением срабатывает", await wait_until(rises, 0.3))
	await wait(1.0)


## Стадия босса может быть меньше прежней: ходить она должна по обычной карте.
func _stages_change_map() -> void:
	var big: EnemyData = null
	for data in director.roster:
		big = data if data.is_big() else big
	var enemy := spawner.spawn(big, front(20.0))
	var agent: NavigationAgent3D = enemy.get_node("Agent")
	var wide := agent.get_navigation_map() == city.navigation.big_map
	var tall := big.duplicate()
	tall.height = CityNavigation.BIG_HEIGHT + 1.0
	enemy.apply_data(tall)
	var giant := agent.get_navigation_map() == city.navigation.giant_map
	enemy.apply_data(enemy_data("thug"))
	var usual := agent.get_navigation_map() == player.get_world_3d().navigation_map
	check("смена размера меняет и карту дорог", wide and giant and usual)
	clear_enemies()
	await wait(0.1)


## Жертва исчезла: снаряд монстра летит прямо, а не сворачивает к другим монстрам.
func _monster_bolts_fly_straight() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	spawner.spawn(enemy_data("thug"), front(8.0) + Vector3.RIGHT * 5.0)
	var bolt := Projectile.new()
	bolt.velocity = player.look_forward() * 12.0
	bolt.homing = 6.0
	bolt.target_mask = Layers.PLAYER
	bolt.impact = func(_point: Vector3, _collider: Object) -> void: pass
	bolt.launch(tree.current_scene, front(1.0) + Vector3.UP * 1.5)
	await wait(0.4)
	var straight := bolt.velocity.normalized().dot(player.look_forward()) > 0.999
	check("снаряд монстра не гонится за монстрами", straight)
	bolt.queue_free()
	clear_enemies()


## Ответ луча зрения помнится недолго: выросшую стену враг замечает почти сразу.
func _sight_is_fresh() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var enemy := spawner.spawn(enemy_data("thug"), front(9.0))
	await wait(0.1)
	var saw := enemy.senses.sees_target()
	var size := Vector3(8, 6, 1)
	Structure.raise(tree.current_scene, front(4.0), 0.0, size, Structure.Kind.STONE, 5.0)
	await wait(0.4)
	check("стена закрывает обзор врагу", saw and not enemy.senses.sees_target())
	clear_enemies()
	await reset_stage(Vector3(18, 0.1, 18))


## Толпа, подожжённая разом, не вспыхивает вся в один кадр.
func _fires_flicker_apart() -> void:
	var burn := StatusEffect.new()
	var frames := {}
	var count := func(_damage: float, _color: Color) -> void:
		frames[Engine.get_physics_frames()] = true
	for i in 12:
		var enemy := spawner.spawn(enemy_data("thug"), front(8.0) + Vector3.RIGHT * (i - 6) * 1.5)
		enemy.health.setup(1e6)
		enemy.status.ticked.connect(count)
		enemy.status.apply(burn, 1.0)
	await wait(StatusComponent.TICK)
	check("огонь на толпе вспыхивает вразнобой: %d кадров" % frames.size(), frames.size() > 5)
	clear_enemies()


func _frames(count: int) -> void:
	for i in count:
		await tree.process_frame
