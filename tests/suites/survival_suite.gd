extends TestSuite
## Как вампир переживает беды: яд и огонь, гибель с купленным воскрешением, закрытое окно.


func run() -> void:
	_mild_statuses()
	await _statuses()
	await _slowness()
	await _revival()
	_closing()
	# Остальным наборам покупки не нужны.
	runner.forget_profile()


## Яд и огонь врага забирают меньше, чем сам удар: иначе один укус смертелен.
func _mild_statuses() -> void:
	for file in ResourceLoader.list_directory("res://actors/enemies/data/"):
		var data: EnemyData = load("res://actors/enemies/data/" + file)
		_are_mild(data.title, data.attacks)
	for location in LocationData.all():
		for boss in location.bosses:
			for stage in boss.stages:
				_are_mild(stage.title, stage.attacks)
			_are_mild("%s: коронные приёмы" % boss.id, boss.signatures)
			_are_mild("%s: мастерство" % boss.id, boss.masteries)


func _are_mild(title: String, attacks: Array[EnemyAttack]) -> void:
	for attack in attacks:
		for effect in attack.statuses:
			if effect.is_damaging():
				var share := effect.strength * effect.duration
				check("%s: яд слабее удара (%.2f)" % [title, share], share < 1.1)


func _statuses() -> void:
	for kind: StatusEffect.Kind in [
		StatusEffect.Kind.BURN, StatusEffect.Kind.POISON, StatusEffect.Kind.BLEED
	]:
		player.status.clear()
		heal_player()
		player.take_hit(Hit.new(10.0).with_statuses([_effect(kind, 1.0, 3.0)]))
		var after_hit := player.health.current
		var label: Label = tree.current_scene.get_node("Hud/Status")
		check("%s видно на экране" % StatusEffect.TITLES[kind], label.visible)
		await wait(1.5)
		var lost := after_hit - player.health.current
		check("%s ранит вампира: %.1f" % [StatusEffect.TITLES[kind], lost], lost > 4.0)
	player.status.clear()
	heal_player()


func _slowness() -> void:
	player.global_position = Vector3(18, 0.1, 18)
	await wait(0.2)
	var free := await _walked()
	player.take_hit(Hit.new(1.0).with_statuses([_effect(StatusEffect.Kind.SLOW, 0.5, 5.0)]))
	var slowed := await _walked()
	check("замедленный идёт медленнее: %.1f и %.1f м" % [slowed, free], slowed < free * 0.7)
	player.status.clear()


func _walked() -> float:
	var start := player.global_position
	Input.action_press(&"move_back")
	await wait(0.6)
	Input.action_release(&"move_back")
	await wait(0.2)
	return player.global_position.distance_to(start)


func _revival() -> void:
	Profile.blood = 100000
	var bought := false
	for upgrade in Profile.upgrades():
		if upgrade.effect == UpgradeData.Effect.REVIVES:
			bought = Profile.buy(upgrade)
	check("воскрешение куплено", bought)
	Router.start_run(Router.location)
	await wait(0.6)
	bind_scene()
	director.active = false
	clear_enemies()
	var deaths := []
	player.died.connect(func() -> void: deaths.append(true))
	kill_player()
	await wait(0.5)
	check("купленное воскрешение поднимает", not player.is_dead())
	check("о гибели при этом не объявляют", deaths.is_empty() and not tree.paused)
	check("встаёт с полным здоровьем", player.health.current >= player.health.maximum - 1.0)
	await _crowd_after_revival()
	session.blood = 70
	var stock := Profile.blood
	kill_player()
	await wait(0.5)
	check("второй раз вампир погибает", player.is_dead() and deaths.size() == 1)
	check("кровь после воскрешения не теряется", Profile.blood == stock + 70)


## Толпа, которая убила вампира, не должна добить его сразу после воскрешения.
func _crowd_after_revival() -> void:
	var lives: Label = tree.current_scene.get_node("Hud/Lives")
	check("потраченная жизнь пропала с экрана", not lives.visible)
	var crowd: Array[Enemy] = []
	for i in 8:
		crowd.append(spawner.spawn(enemy_data("butcher"), front(2.5) + Vector3(i - 3.5, 0, 0)))
	player.take_hit(Hit.new(100000.0))
	await wait(SecondLife.SHELTER - 1.5)
	check(
		"после воскрешения толпа не достаёт", player.health.current >= player.health.maximum - 1.0
	)
	for enemy in crowd:
		if is_instance_valid(enemy):
			enemy.queue_free()
	player.second_life.left = 1
	check("оставшиеся жизни видно на экране", lives.visible and "1" in lives.text)
	player.second_life.left = 0
	await wait(2.0)


func _closing() -> void:
	session._finished = false
	session.blood += 40
	var stock := Profile.blood
	session.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check("закрытое окно не съедает добычу", Profile.blood == stock + 40)


func _effect(kind: StatusEffect.Kind, strength: float, duration: float) -> StatusEffect:
	var effect := StatusEffect.new()
	effect.kind = kind
	effect.strength = strength
	effect.duration = duration
	return effect
