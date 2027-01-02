extends TestSuite
## Каждого врага можно ослабить и поглотить, и вся книга способностей достижима.

const PLACES := ["city", "snow", "hell", "desert", "farm", "port", "grove"]


func run() -> void:
	_every_ability_is_reachable()
	for data in _bestiary():
		await _can_be_absorbed(data)


func _every_ability_is_reachable() -> void:
	var owners := _bestiary()
	var trophies: Array[AbilityData] = []
	for id: String in PLACES:
		for boss in place(id).bosses:
			trophies.append(boss.trophy)
	for file in ResourceLoader.list_directory("res://abilities/data/"):
		var ability: AbilityData = load("res://abilities/data/" + file)
		var found := owners.any(func(data: EnemyData) -> bool: return ability in data.abilities)
		check("%s: есть у кого забрать" % ability.title, found or ability in trophies)


## Все, кто встречается хотя бы в одной локации.
func _bestiary() -> Array[EnemyData]:
	var found: Array[EnemyData] = []
	for id: String in PLACES:
		for data in place(id).roster:
			if data not in found:
				found.append(data)
	return found


func _can_be_absorbed(data: EnemyData) -> void:
	heal_player()
	var health_before := player.health.maximum
	var enemy := spawner.spawn(data, front(2.4))
	await wait(0.1)
	player.absorber.start()
	check("%s: здорового поглотить нельзя" % data.title, not player.absorber.is_absorbing())
	for i in 60:
		if enemy.can_be_absorbed():
			break
		heal_player()
		enemy.global_position = front(1.8 + data.radius)
		player.melee.attack()
		await wait(0.1)
		if i == 1:
			await shot("2_enemy_%s" % data.id)
		await wait(0.3)
	check("%s: ослаб от когтей" % data.title, enemy.can_be_absorbed())
	enemy.global_position = front(1.8 + data.radius)
	_dismiss_minions(enemy)
	# Яд от последнего укуса не должен спорить с лечением.
	player.status.clear()
	player.health.setup(1000.0)
	health_before = player.health.maximum
	player.health.restore(50.0)
	var due := enemy.nourishment() + data.bonus_health
	# Здоровье берём в миг последнего глотка: после него вампира уже могут ранить снаряды
	# двойников, выпущенные, пока хозяин был жив.
	var fed_to := [0.0]
	var note := func(_amount: float) -> void: fed_to[0] = player.health.current
	player.absorber.fed.connect(note)
	player.absorber.start()
	await wait(1.0)
	player.absorber.fed.disconnect(note)
	var gained: float = fed_to[0] - 50.0
	check("%s: лечит по силе, на %d" % [data.title, gained], gained >= due and gained < due + 6.0)
	if data.bonus_health > 0.0:
		check("%s: растёт запас здоровья" % data.title, player.health.maximum > health_before)
	if not data.abilities.is_empty():
		var learned := data.abilities.any(
			func(ability: AbilityData) -> bool: return player.abilities.knows(ability.id)
		)
		check("%s: отдал способность" % data.title, learned)
	clear_enemies()


## Ослабевший призванный скелет мог встать ближе и достаться вампиру вместо хозяина.
func _dismiss_minions(summoner: Enemy) -> void:
	for enemy in Targeting.all(tree).duplicate():
		if enemy != summoner:
			enemy.remove_from_group(&"enemies")
			enemy.queue_free()
