extends TestSuite
## Правила отдельных приёмов: от каждого есть защита, и он делает то, что обещает.


func run() -> void:
	make_player_immortal()
	await _wave_is_jumpable()
	await _pool_stays()
	await _rift_runs()
	await _blink_appears_behind()
	await _mend_heals()
	await _skull_homes()
	await _shadows_are_modest()
	await _rare_attack_recharges()
	_old_types_fade()


## Ставит врага, который сам ничего не делает, и велит ему ударить один раз.
func _perform(attack: EnemyAttack, distance: float) -> Enemy:
	heal_player()
	var enemy := _dummy("thug", distance)
	attack.strike(enemy)
	return enemy


func _dummy(id: String, distance: float) -> Enemy:
	var enemy := spawner.spawn(enemy_data(id), front(distance))
	enemy.target = player
	enemy.set_physics_process(false)
	return enemy


func _wave_is_jumpable() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var wave := WaveAttack.new()
	_perform(wave, 5.0)
	check("волна по земле ранит стоящего", await wait_until(is_player_hurt, 2.0))
	clear_enemies()
	await wait(1.5)
	_perform(wave, 5.0)
	player.set_physics_process(false)
	player.global_position.y += 1.5
	await wait(1.5)
	check("волну можно перепрыгнуть", not is_player_hurt())
	player.set_physics_process(true)
	clear_enemies()


func _pool_stays() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var pool := PoolAttack.new()
	pool.duration = 3.0
	_perform(pool, 8.0)
	check("склянка разливается под ногами", await wait_until(is_player_hurt, 2.5))
	player.global_position += Vector3(0, 0, 9)
	await wait(0.2)
	heal_player()
	await wait(1.0)
	check("в стороне от лужи безопасно", not is_player_hurt())
	player.global_position -= Vector3(0, 0, 9)
	check("лужа жжёт вернувшегося", await wait_until(is_player_hurt, 1.0))
	await wait(3.0)
	heal_player()
	await wait(1.0)
	check("лужа высыхает", not is_player_hurt())
	clear_enemies()


func _rift_runs() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var rift := RiftAttack.new()
	_perform(rift, 11.0)
	await wait(rift.delay)
	check("разлом добегает не сразу", not is_player_hurt())
	check("разлом добегает до цели", await wait_until(is_player_hurt, 1.5))
	clear_enemies()
	await wait(1.0)
	_perform(rift, 11.0)
	player.global_position.x += 4.0
	await wait(2.0)
	check("от разлома можно отойти вбок", not is_player_hurt())
	clear_enemies()


func _blink_appears_behind() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var enemy := _perform(BlinkAttack.new(), 9.0)
	var to := enemy.global_position - player.global_position
	check("телепорт выводит за спину", to.dot(player.look_forward()) < 0.0 and to.length() < 4.0)
	check("после него есть время обернуться", enemy.attack_cooldown > 0.2)
	clear_enemies()


func _mend_heals() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var friend := _dummy("golem", 12.0)
	await wait(0.1)
	hit(friend, friend.health.maximum * 0.5)
	var before := friend.health.current
	_perform(MendAttack.new(), 8.0)
	check("лекарь лечит соседей", friend.health.current > before)
	clear_enemies()


func _skull_homes() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var skull := ProjectileAttack.new()
	skull.speed = 11.0
	skull.homing = 2.5
	_perform(skull, 14.0)
	player.global_position.x += 4.0
	check("самонаводящийся снаряд доворачивает", await wait_until(is_player_hurt, 3.0))
	clear_enemies()


## Клоны помогают, но карту за хозяина не чистят.
func _shadows_are_modest() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var far := _dummy("golem", ShadowMinion.LEASH + 8.0)
	master(["shadow_army", "shadow_doubles"])
	for slot in 2:
		player.abilities.owned.values()[slot].data.deliveries[0].cast(_context(slot))
	await wait(0.1)
	var shadows := tree.get_nodes_in_group(ShadowMinion.GROUP)
	check(
		"теней не больше восьми: %d" % shadows.size(), shadows.size() <= SummonDelivery.MAX_MINIONS
	)
	await wait(3.0)
	check("дальних врагов тени не трогают", far.health.current == far.health.maximum)
	far.global_position = front(5.0)
	var gone := func() -> bool: return tree.get_nodes_in_group(ShadowMinion.GROUP).is_empty()
	check("ближних бьют", await wait_until(func() -> bool: return _is_hurt(far), 4.0))
	far.health.setup(1000000.0)
	check("после восьми ударов тени тают", await wait_until(gone, 13.0))
	clear_enemies()


func _context(slot: int) -> CastContext:
	return CastContext.new(player, player.abilities.owned.values()[slot])


func _is_hurt(enemy: Enemy) -> bool:
	return enemy.health.current < enemy.health.maximum


## После призыва враг не стоит столбом, а дерётся остальными приёмами.
func _rare_attack_recharges() -> void:
	await reset_stage(Vector3(18, 0.1, 18))
	var king := _dummy("rat_king", 3.0)
	var rare := king.data.attacks.filter(func(it: EnemyAttack) -> bool: return it.recharge > 5.0)
	check("у крысиного короля есть редкий приём", rare.size() == 1)
	king.senses.spend(rare[0])
	var repeated := false
	for i in 60:
		repeated = repeated or king.senses.pick_attack(3.0) == rare[0]
	check("редкий приём не повторяется сразу", not repeated)
	king.set_physics_process(true)
	check("но враг продолжает бить", await wait_until(is_player_hurt, 5.0))
	clear_enemies()


func _old_types_fade() -> void:
	var weak := enemy_data("thug")
	var strong := enemy_data("bone_dragon")
	var kills := strong.unlock_kills
	check("слабые со временем редеют", weak.spawn_chance(kills) < weak.spawn_chance(0) * 0.6)
	check("новые приходят в полную силу", strong.spawn_chance(kills) == strong.spawn_weight)
