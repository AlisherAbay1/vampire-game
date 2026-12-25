extends TestSuite
## Сила боссов: их нельзя убить за секунду или держать оглушёнными, а барон лечится пивом.

const PLACE := Vector3(18, 0.1, 30)


func run() -> void:
	make_player_immortal()
	await _guard_holds()
	await _control_wears_off()
	await _signature_comes_twice()
	await _combo_continues()
	await _beer_heals()
	await _beer_spills()
	await _cage_can_be_left()
	_later_bosses_are_stronger()


func _boss(id: String, distance := 9.0) -> Boss:
	heal_player()
	var boss := spawner.spawn_boss(_data(id), front(distance))
	boss.target = player
	return boss


func _data(id: String) -> BossData:
	return load("res://actors/enemies/boss/data/%s/%s.tres" % [id, id])


func _drink(boss: Boss) -> DrinkAttack:
	return boss.data.attacks.filter(func(it: EnemyAttack) -> bool: return it is DrinkAttack)[0]


func _guard_holds() -> void:
	await reset_stage(PLACE)
	var boss := _boss("count")
	var full := boss.health.maximum
	hit(boss, full)
	check("удар на всё здоровье босса не убивает", boss.stage == 0 and boss.health.share() > 0.85)
	var after := boss.health.current
	hit(boss, full * 0.1)
	check("второй такой же сразу почти не проходит", after - boss.health.current < full * 0.01)
	await wait(2.5)
	after = boss.health.current
	hit(boss, full * 0.05)
	check("передышка возвращает урон целиком", after - boss.health.current > full * 0.045)
	clear_enemies()


func _control_wears_off() -> void:
	await reset_stage(PLACE)
	var boss := _boss("count")
	var stun := StatusEffect.new()
	stun.kind = StatusEffect.Kind.STUN
	boss.status.apply(stun, 1.0)
	check("босса можно оглушить", boss.status.is_immobilized())
	await wait(1.2)
	boss.status.apply(stun, 1.0)
	check("но не дважды подряд", not boss.status.is_immobilized())
	await wait(Boss.CONTROL_REST)
	boss.status.apply(stun, 1.0)
	check("после передышки снова можно", boss.status.is_immobilized())
	clear_enemies()


func _signature_comes_twice() -> void:
	await reset_stage(PLACE)
	for id: String in ["corn", "count", "shogun", "hydra", "queen", "pharaoh", "clock", "reaper"]:
		var data := _data(id)
		check("%s: коронный приём на каждой стадии" % id, data.signatures.size() == 3)
		check("%s: у приёмов есть имена" % id, data.signatures.all(_is_named))
	var boss := _boss("shogun")
	var shown := [0]
	var count := func(_enemy: Enemy, attack: EnemyAttack) -> void:
		shown[0] += int(attack == boss.boss_data.signatures[0])
	EventBus.enemy_struck.connect(count)
	for share: float in Boss.SIGNATURE_SHARES:
		boss.health.restore(boss.health.maximum * (share - 0.02))
		var before: int = shown[0]
		var came := func() -> bool: return shown[0] > before
		check("раненый сёгун пускает в ход коронный приём", await wait_until(came, 8.0))
	await wait(4.0)
	check("лишний раз не повторяет", shown[0] == 2)
	EventBus.enemy_struck.disconnect(count)
	clear_enemies()


func _is_named(attack: EnemyAttack) -> bool:
	return attack.title != ""


func _combo_continues() -> void:
	await reset_stage(PLACE)
	var boss := _boss("count", 3.0)
	var chains := boss.data.attacks.filter(
		func(it: EnemyAttack) -> bool: return it.followup != null
	)
	var blows: Array[EnemyAttack] = []
	var note := func(_enemy: Enemy, attack: EnemyAttack) -> void: blows.append(attack)
	EventBus.enemy_struck.connect(note)
	await wait(0.2)
	boss.states.transition(&"Windup", {"attack": chains[0]})
	await wait(2.0)
	EventBus.enemy_struck.disconnect(note)
	check("удары идут серией", blows.slice(0, 2) == [chains[0], chains[0].followup])
	clear_enemies()


func _beer_heals() -> void:
	await reset_stage(PLACE)
	var boss := _boss("corn")
	var drink := _drink(boss)
	check("здоровый барон не пьёт", not drink.is_wanted(boss))
	boss._signatures_shown = 2
	boss.health.restore(boss.health.maximum * 0.4)
	check("раненому хочется пива", drink.is_wanted(boss))
	boss.states.transition(&"Windup", {"attack": drink})
	await wait(drink.windup + 0.1)
	check("кружка лечит", boss.health.share() > 0.4 + drink.share * 0.9)
	check("и бодрит", boss.is_frenzied())
	clear_enemies()


func _beer_spills() -> void:
	await reset_stage(PLACE)
	var boss := _boss("corn")
	var drink := _drink(boss)
	boss._signatures_shown = 2
	boss.health.restore(boss.health.maximum * 0.4)
	boss.states.transition(&"Windup", {"attack": drink})
	for i in ceili(drink.windup / 0.1):
		hit(boss, boss.health.maximum * 0.03)
		await wait(0.1)
	check("натиск выбивает кружку", boss.health.share() < 0.4 and not boss.is_frenzied())
	clear_enemies()


func _cage_can_be_left() -> void:
	await reset_stage(PLACE)
	var cage := CageAttack.new()
	var boss := _boss("count")
	boss.set_physics_process(false)
	cage.strike(boss)
	await wait(cage.hang * 0.5)
	check("клетка сперва висит", not is_player_hurt())
	check("потом смыкается", await wait_until(is_player_hurt, 1.5))
	await wait(1.0)
	heal_player()
	cage.strike(boss)
	await wait(cage.hang * 0.8)
	player.set_physics_process(false)
	player.global_position.y += 3.0
	await wait(1.2)
	check("над ней можно пролететь", not is_player_hurt())
	player.set_physics_process(true)
	clear_enemies()


func _later_bosses_are_stronger() -> void:
	var first := _boss("count")
	var second := _boss("count")
	check("каждый следующий крепче", second.health.maximum > first.health.maximum)
	check("и бьёт больнее", second.strength() > first.strength())
	clear_enemies()
