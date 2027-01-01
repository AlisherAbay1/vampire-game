extends TestSuite
## Жажда крови, рост характеристик и покупки между забегами.


func run() -> void:
	_check_thirst()
	await _check_stats()
	_check_shop()
	await _check_ancient_blood()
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


## Древняя кровь не прибавляет чисел, а даёт то, чего вампир раньше не умел.
func _check_ancient_blood() -> void:
	var ancient := Profile.upgrades().filter(
		func(upgrade: UpgradeData) -> bool: return upgrade.tier == UpgradeData.Tier.ANCIENT
	)
	var cheapest := INF
	for upgrade: UpgradeData in ancient:
		cheapest = minf(cheapest, upgrade.cost(0))
	check("древних улучшений много (%d)" % ancient.size(), ancient.size() >= 10)
	check("и они дорогие (от %d)" % cheapest, cheapest >= 400.0)
	await _check_feast()
	await _check_evasions()
	await _check_shield()
	await _check_last_drop()
	_check_blows()
	_check_frenzy()
	_check_head_start()
	Profile.levels.clear()
	Profile._count_bonuses()


## Дарит улучшение, не трогая кошелёк.
func _grant(id: StringName, level: int) -> void:
	Profile.levels = {id: level}
	Profile._count_bonuses()


func _check_feast() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	_grant(&"communion", 2)
	var absorbed := session.absorbed
	var crowd: Array[Enemy] = []
	for side: float in [-1.5, 0.0, 1.5, 3.0]:
		var enemy := spawner.spawn(enemy_data("thug"), front(2.0) + Vector3(side, 0, 0))
		enemy.set_physics_process(false)
		crowd.append(enemy)
	await wait(0.05)
	for enemy in crowd:
		enemy.exhaust()
	player.absorber.start()
	await wait(1.1)
	check("общая чаша выпивает троих разом", session.absorbed == absorbed + 3)
	clear_enemies()
	_grant(&"feast", 4)
	var enemy := spawner.spawn(enemy_data("knight"), front(3.0))
	enemy.set_physics_process(false)
	await wait(0.05)
	enemy.take_hit(Hit.new(enemy.health.maximum * 0.52))
	check("пир палача: враг слабеет раньше", enemy.states.is_in(&"Weakened"))
	clear_enemies()


func _check_evasions() -> void:
	_grant(&"evasions", 2)
	await wait(1.5)
	check("три уклонения в запасе", player.evasion.charges() == 3)
	player.evasion.start()
	await wait(0.4)
	player.evasion.start()
	check("после двух осталось одно", player.evasion.charges() == 1)
	await wait(3.0)
	check("запас возвращается", player.evasion.charges() == 3)


func _check_shield() -> void:
	_grant(&"blood_shield", 2)
	heal_player()
	var health := player.health
	player.fortitude.feed(health.maximum)
	var shield := player.fortitude.shield
	check("лишняя кровь стала щитом (%d)" % shield, is_equal_approx(shield, health.maximum * 0.3))
	player.take_hit(Hit.new(10.0))
	await wait(0.05)
	check("щит принял рану на себя", health.share() == 1.0 and player.fortitude.shield < shield)
	player.fortitude.shield = 0.0


func _check_last_drop() -> void:
	_grant(&"last_drop", 1)
	heal_player()
	var enemy := spawner.spawn(enemy_data("golem"), front(3.0))
	await wait(0.05)
	player.health.damage(player.health.maximum * 0.8)
	await wait(0.05)
	check("последняя капля вернула часть ран", player.health.share() > 0.5)
	check("ранила толпу", enemy.health.current < enemy.health.maximum)
	check("и ушла отдыхать", player.last_drop.rest_left > 90.0)
	player.last_drop.rest_left = 0.0
	clear_enemies()
	heal_player()


func _check_blows() -> void:
	_grant(&"critical", 5)
	var enemy := spawner.spawn(enemy_data("thug"), front(3.0))
	var lucky := 0
	for i in 400:
		var blow := player.stats.blow(enemy, 10.0, Vector3.ZERO, Vector3.ZERO)
		lucky += int(blow.is_critical and is_equal_approx(blow.amount, 30.0))
	check("жила открывается примерно в 30%% ударов (%d)" % lucky, lucky > 80 and lucky < 160)
	_grant(&"boss_hunter", 4)
	var boss := spawn_first_boss(place("city").bosses[0], front(8.0))
	var plain := player.stats.blow(enemy, 100.0, Vector3.ZERO, Vector3.ZERO).amount
	var hunted := player.stats.blow(boss, 100.0, Vector3.ZERO, Vector3.ZERO).amount
	check("охотник бьёт боссов больнее", plain == 100.0 and is_equal_approx(hunted, 160.0))
	check("и берёт с них больше", is_equal_approx(session._greed(boss), 1.6))
	_check_hunter_everywhere(boss)
	clear_enemies()


## Охота на боссов действует на всё, чем вампир ранит сам, а не только на когти и заклинания.
func _check_hunter_everywhere(boss: Boss) -> void:
	boss.global_position = player.global_position + Vector3.FORWARD
	var steel := AbilityData.new()
	steel.touches = [AbilityData.Element.STEEL]
	var bat: BatState = player.get_node("Motor/Bat")
	var bite := func() -> void:
		bat._bitten.clear()
		bat._bite()
	var ways := {
		"укус мыши": bite,
		"последняя капля": player.last_drop._erupt,
		"вторая жизнь": player.second_life._scatter,
		"стихия слияния": func() -> void: ElementTouch.new(player, steel).land(boss, 100.0, false),
	}
	for way: String in ways:
		_grant(&"boss_hunter", 0)
		var plain := _amount_of(ways[way])
		_grant(&"boss_hunter", 4)
		var hunted := _amount_of(ways[way])
		check("охотник: %s больнее" % way, plain > 0.0 and is_equal_approx(hunted, plain * 1.6))


## Сколько урона несёт боссу удар, который наносит это действие.
func _amount_of(action: Callable) -> float:
	var amounts: Array[float] = []
	var note := func(enemy: Enemy, blow: Hit) -> void:
		if enemy is Boss:
			amounts.append(blow.amount)
	EventBus.enemy_hurt.connect(note)
	action.call()
	EventBus.enemy_hurt.disconnect(note)
	return amounts[0] if not amounts.is_empty() else 0.0


func _check_frenzy() -> void:
	_grant(&"hunt_frenzy", 4)
	player.buffs.remove(HuntFrenzy.BUFF)
	var enemy := spawner.spawn(enemy_data("thug"), front(3.0))
	var before := player.buffs.speed_scale()
	for i in 22:
		EventBus.enemy_defeated.emit(enemy, false)
	check("череда побед даёт азарт", player.buffs.speed_scale() > before * 1.2)
	player.buffs.remove(HuntFrenzy.BUFF)
	clear_enemies()


func _check_head_start() -> void:
	_grant(&"head_start", 3)
	player.abilities.owned.clear()
	player.abilities.loadout.fill(&"")
	player._remember_past_lives()
	check("зрелый дар", player.abilities.learn(ability_data("fire")).level == 7)
	_grant(&"boss_heart", 2)
	player.abilities.owned.clear()
	player.abilities.loadout.fill(&"")
	player._remember_past_lives()
	var heart: AbilityInstance = player.abilities.owned.values()[0]
	check("сердце босса", heart.data.is_trophy and heart.level == 6)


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
