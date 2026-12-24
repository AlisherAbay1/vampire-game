extends TestSuite
## Воскрешение павших, служба вампиру и околдованные враги.


func run() -> void:
	make_player_immortal()
	await _souls()
	await _rite()
	await _thralls_fight()
	await _thralls_leave()
	await _charm()
	await _mire()


func _souls() -> void:
	var necromancer := player.necromancer
	check("без обряда никого не поднять", necromancer.raise_nearest() == null)
	await _kill("thug", 4.0)
	check("на месте гибели остаётся душа", necromancer.find_soul() != null)
	var victim := spawner.spawn(enemy_data("thug"), front(2.0))
	await wait(0.1)
	hit(victim, 9999.0)
	player.necromancer.spend_souls(player.global_position, 99.0)
	player.absorber.start()
	await wait(1.0)
	check("от поглощённого души не остаётся", necromancer.find_soul() == null)


func _rite() -> void:
	master(["call_of_dead"])
	await _kill("brute", 5.0)
	check("обряд открывается", player.caster.cast_selected() and player.necromancer.is_rite_open())
	await wait(0.4)
	await shot("9_rite")
	await press(KEY_R)
	var thralls := Targeting.thralls(tree)
	check("R поднимает павшего", thralls.size() == 1 and thralls[0].data.id == &"brute")
	check("слуга не числится врагом", thralls[0] not in Targeting.all(tree))
	await wait(1.4)
	await shot("9_thrall")
	await wait(4.0)
	check("обряд длится пять секунд", not player.necromancer.is_rite_open())
	var left := player.abilities.current().cooldown_left
	check("затем десять секунд перезарядки", left > 7.0 and left <= 10.0)
	clear_enemies()


## Слуги бьют своими атаками, враги отвечают им, а игрок не задевает своих.
func _thralls_fight() -> void:
	for id: String in ["brute", "pyro", "storm", "beast", "eye", "ronin", "golem"]:
		var thrall := player.necromancer.serve(enemy_data(id), front(4.0), 60.0, 2.0)
		var foe := spawner.spawn(enemy_data("knight"), front(9.0))
		foe.health.setup(4000.0)
		await wait(0.1)
		var hurt := func() -> bool: return foe.health.current < foe.health.maximum
		check("%s на службе бьёт врага" % thrall.data.title, await wait_until(hurt, 15.0))
		if id == "brute":
			var struck := func() -> bool: return thrall.health.current < thrall.health.maximum
			check("враг отвечает слуге", await wait_until(struck, 10.0))
		var before := thrall.health.current
		CastContext.new(player, AbilityInstance.new(ability_data("slam"))).strike_area(
			thrall.global_position, 1.0
		)
		check("%s: хозяин его не ранит" % thrall.data.title, thrall.health.current == before)
		clear_enemies()
		await wait(0.1)


func _thralls_leave() -> void:
	player.global_position = Vector3(18, 0.1, 30)
	var guard := player.necromancer.serve(enemy_data("thug"), front(12.0), 6.0, 1.0)
	var near := func() -> bool:
		return guard.global_position.distance_to(player.global_position) < 7.0
	check("без врагов слуга идёт к хозяину", await wait_until(near, 5.0))
	check("и не трогает его", player.health.current == player.health.maximum)
	var gone := func() -> bool: return Targeting.thralls(tree).is_empty()
	check("срок службы кончается", await wait_until(gone, 6.0))
	player.necromancer.open_rite(60.0, 2, 60.0, 1.0)
	for i in 4:
		await _kill("thug", 3.0 + i)
		player.necromancer.raise_nearest()
	check("свита не больше предела", Targeting.thralls(tree).size() == 2)
	clear_enemies()
	player.necromancer.rite_left = 0.01


func _charm() -> void:
	var first := spawner.spawn(enemy_data("knight"), front(6.0))
	var second := spawner.spawn(enemy_data("knight"), front(9.0))
	await wait(0.1)
	var charm := StatusEffect.new()
	charm.kind = StatusEffect.Kind.CHARM
	charm.duration = 12.0
	first.status.apply(charm, 0.0)
	var hurt := func() -> bool: return second.health.current < second.health.maximum
	check("околдованный бьёт своих", await wait_until(hurt, 8.0))
	first.status.clear()
	await wait(0.7)
	check("чары спадают, и он снова враг", first.target == player)
	clear_enemies()


func _mire() -> void:
	var enemy := spawner.spawn(enemy_data("thug"), front(14.0))
	await wait(0.1)
	var mire := StatusEffect.new()
	mire.kind = StatusEffect.Kind.MIRE
	mire.duration = 2.0
	mire.strength = 0.85
	enemy.status.apply(mire, 0.0)
	await wait(1.0)
	check("трясина затягивает", enemy.model.position.y < -0.5)
	check("и не даёт идти", enemy.status.speed_scale() < 0.2)
	await wait(2.0)
	check("потом отпускает", enemy.model.position.y == 0.0)
	clear_enemies()


func _kill(id: String, distance: float) -> void:
	var enemy := spawner.spawn(enemy_data(id), front(distance))
	await wait(0.1)
	hit(enemy, 9999.0)
	hit(enemy, 9999.0)
