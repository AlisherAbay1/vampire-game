extends TestSuite
## Жажда крови, рост характеристик и покупки между забегами.


func run() -> void:
	_check_thirst()
	await _check_stats()
	_check_shop()
	await _check_settings()
	await _check_banking()


func _check_thirst() -> void:
	var thirst := player.thirst
	thirst.feed(1000.0)
	var sated := player.buffs.damage_scale()
	thirst.feed(-80.0)
	var hungry := player.buffs.damage_scale()
	check("сытый сильнее голодного", sated > 1.0 and hungry < 1.0)
	thirst.feed(-15.0)
	check("на грани начинается ярость", thirst.mood == BloodThirst.Mood.FRENZY)
	check("в ярости сильнее всего", player.buffs.damage_scale() > sated)
	thirst.feed(10.0)
	check("пара капель ярость не снимает", thirst.mood == BloodThirst.Mood.FRENZY)
	thirst.feed(40.0)
	check("напившись, успокаивается", thirst.mood == BloodThirst.Mood.CALM)


func _check_stats() -> void:
	player.global_position = Vector3(18, 0.1, 18)
	var before := player.melee.claw_damage()
	for i in 14:
		clear_enemies()
		var enemy := spawner.spawn(enemy_data("brute"), front(1.8))
		await wait(0.05)
		Input.action_press(&"attack")
		await wait(0.4)
		Input.action_release(&"attack")
		enemy.queue_free()
	check("когти растут от ударов", player.stats.level(PlayerStats.Kind.CLAWS) >= 1)
	check("и бьют сильнее", player.melee.claw_damage() > before)
	var health := player.health.maximum
	player.stats.train(PlayerStats.Kind.VITALITY, 1000.0)
	check("живучесть добавляет здоровья", player.health.maximum > health + 20.0)
	clear_enemies()


func _check_shop() -> void:
	var claws: UpgradeData = Profile.upgrades()[0]
	Profile.blood = 0
	check("без крови не купить", not Profile.buy(claws))
	Profile.blood = 1000
	var before := player.melee.claw_damage()
	check("за кровь можно", Profile.buy(claws) and Profile.blood == 1000 - claws.cost(0))
	check("покупка усиливает когти", player.melee.claw_damage() > before)
	check("следующий уровень дороже", claws.cost(1) > claws.cost(0))
	Profile.load_from(TestRunner.TEST_PROFILE)
	check("покупка сохраняется", Profile.level_of(claws) == 1)


func _check_settings() -> void:
	Profile.set_setting("music", 0.31)
	var file := ConfigFile.new()
	file.load(TestRunner.TEST_PROFILE)
	check("ползунок не пишет файл на каждый шаг", file.get_value("settings", "music") != 0.31)
	await tree.create_timer(Profile.SAVE_DELAY + 0.2).timeout
	file.load(TestRunner.TEST_PROFILE)
	check("но настройка сохраняется", file.get_value("settings", "music") == 0.31)


func _check_banking() -> void:
	var enemy := spawner.spawn(enemy_data("thug"), front(3.0))
	await wait(0.1)
	hit(enemy, 9999.0)
	hit(enemy, 9999.0)
	check("за врага дают кровь", session.blood > 0)
	var stock := Profile.blood
	session.finish()
	session.finish()
	check("добыча попадает в копилку один раз", Profile.blood == stock + session.blood)
	check("рекорд записан", Profile.records[Router.location.id] == session.kills)
