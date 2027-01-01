extends TestSuite
## Боссы, которые приходят снова: приёмы мастерства и повадки, на которые надо отвечать.

const PLACE := Vector3(18, 0.1, 30)
## Сколько секунд даём долгому приёму, чтобы достать стоящего.
const LONG_ACT := 9.0


func run() -> void:
	make_player_immortal()
	await _rank_grows()
	for data in every_boss():
		await _masteries(data)
	await _rings_have_quiet_bands()
	await _wall_has_an_opening()
	await _gaze_needs_eyes()
	await _ritual()
	await _pyre()
	await _brand()
	await _shadows()
	await _vortex()
	await _bulwark()
	await _thief()
	await _skyfall()


func _boss(id: String, rank: int, distance := 8.0) -> Boss:
	await _rest()
	var data: BossData = load("res://actors/enemies/boss/data/%s/%s.tres" % [id, id])
	spawner._bosses_spawned = rank
	var boss := spawner.spawn_boss(data, front(distance))
	boss.target = player
	await wait(0.1)
	return boss


## Босс стоит столбом: видно только одну повадку.
func _calm_boss(habit: BossTrait, distance := 8.0) -> Boss:
	var boss := await _boss("count", 0, distance)
	boss.data = boss.data.duplicate()
	boss.data.speed = 0.0
	boss.data.attacks = []
	boss.traits.append(habit)
	boss.adopt(habit)
	habit.on_stage()
	return boss


func _rest() -> void:
	clear_enemies()
	for node in tree.current_scene.get_children():
		if node is Zone or node is Projectile or node is Hazard or node is GroundWave:
			node.queue_free()
		if node is RingHazard or node is FireWall:
			node.queue_free()
	await reset_stage(PLACE)
	await wait(0.7)
	player.thirst.feed(BloodThirst.MAXIMUM)
	heal_player()


func _rank_grows() -> void:
	var first := await _boss("count", 0)
	var plain := first.data.attacks.size()
	check("первый босс без рангов и повадок", first.traits.is_empty())
	var third := await _boss("count", 2)
	check("третий знает два приёма мастерства", third.data.attacks.size() == plain + 2)
	check("и ведёт себя иначе", third.traits.size() == 2)
	var tenth := await _boss("count", 9)
	var masteries := tenth.boss_data.masteries.size()
	check("десятый знает их все", tenth.data.attacks.size() == plain + masteries)
	check("повадок не больше предела", tenth.traits.size() == TraitDeck.MOST)
	_body_fits_the_look(tenth)
	hit(tenth, 1e9)
	tenth.health.damage(1e9)
	await wait(3.0)
	check(
		"и помнит приёмы на второй стадии",
		tenth.data.attacks.size() == tenth.boss_data.stages[1].attacks.size() + masteries
	)


## Матёрый босс крупнее первого, и попадать по нему можно всюду, где его видно.
func _body_fits_the_look(boss: Boss) -> void:
	var plain := boss.boss_data.stages[0]
	var growth := boss.data.model_scale / plain.model_scale
	var body: CapsuleShape3D = boss._collision.shape
	check("матёрый босс крупнее (x%.2f)" % growth, growth > 1.2)
	check("и выше телом", is_equal_approx(body.height / plain.height, growth))
	check("и шире", is_equal_approx(body.radius / plain.radius, growth))


func _masteries(data: BossData) -> void:
	for act in data.masteries:
		var is_done := await _master_works(data, act)
		# Спираль и град сыплются наугад и изредка минуют стоящего.
		if not is_done:
			is_done = await _master_works(data, act)
		var what := "%s достаёт стоящего" if act.is_harmful() else "%s зовёт двойников"
		check(what % act.title, is_done)


func _master_works(data: BossData, act: EnemyAttack) -> bool:
	var boss := await _boss(data.id, 0, 7.0)
	boss.data = boss.data.duplicate()
	boss.data.speed = 0.0
	boss.data.attacks = [act]
	boss.states.transition(&"Windup", {"attack": act})
	await wait(act.windup + 0.4)
	await shot("rank_%s_%d" % [data.id, data.masteries.find(act)])
	if act.is_harmful():
		return await wait_until(is_player_hurt, LONG_ACT)
	return _phantoms().size() > 1


func _phantoms() -> Array:
	return tree.get_nodes_in_group(&"enemies").filter(
		func(enemy: Enemy) -> bool: return enemy.is_phantom()
	)


func _rings_have_quiet_bands() -> void:
	var boss := await _calm_boss(LeechTrait.new())
	var attack := RingsAttack.new()
	attack.waves = 1
	attack.damage = 10.0
	attack.strike(boss)
	# Чётные полосы бьют первыми, нечётная тихая.
	var out := (player.global_position - boss.global_position).normalized()
	player.global_position = boss.global_position + out * attack.band_width * 1.5
	await wait(attack.delay + 0.3)
	check("в тихой полосе безопасно", not is_player_hurt())
	attack.strike(boss)
	player.global_position = boss.global_position + out * attack.band_width * 2.5
	await wait(attack.delay + 0.3)
	check("в горящей нет", is_player_hurt())


func _wall_has_an_opening() -> void:
	var boss := await _calm_boss(LeechTrait.new(), 12.0)
	var attack := WallAttack.new()
	attack.count = 17
	attack.opening = 3
	attack.strike(boss)
	await wait(0.1)
	var spots: Array[float] = []
	var side := boss.senses.to_target().normalized().cross(Vector3.UP)
	for node in tree.current_scene.get_children():
		if node is Projectile:
			spots.append(side.dot(node.global_position))
	spots.sort()
	var widest := 0.0
	for i in range(1, spots.size()):
		widest = maxf(widest, spots[i] - spots[i - 1])
	check("в стене есть просвет (%.1f м)" % widest, widest > attack.spacing * 2.5)
	check("а в остальном она сплошная", spots.size() == attack.count - attack.opening)


func _gaze_needs_eyes() -> void:
	var boss := await _calm_boss(LeechTrait.new())
	var attack := GazeAttack.new()
	attack.damage = 20.0
	attack.strike(boss)
	check("взгляд ранит того, кто на виду", is_player_hurt())
	heal_player()
	var wall := StaticBody3D.new()
	wall.collision_layer = Layers.WORLD
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(8, 8, 0.5)
	wall.add_child(shape)
	tree.current_scene.add_child(wall)
	wall.global_position = (boss.global_position + player.global_position) * 0.5
	await wait(0.3)
	attack.strike(boss)
	check("за стеной взгляд не достаёт", not is_player_hurt())
	wall.queue_free()


func _totems() -> Array:
	return tree.get_nodes_in_group(&"enemies").filter(
		func(enemy: Enemy) -> bool: return enemy.data.id == &"totem" and enemy.is_alive()
	)


func _ritual() -> void:
	var ritual := RitualTrait.new()
	var boss := await _calm_boss(ritual)
	boss.health.restore(boss.health.maximum * 0.5)
	ritual._begin()
	await wait(0.2)
	check("ритуал ставит тотемы", _totems().size() == RitualTrait.COUNT)
	await shot("rank_ritual")
	ritual._time_left = 0.1
	await wait(0.4)
	check("не успел: босс лечится", boss.health.share() > 0.6)
	check("и свирепеет", boss.is_frenzied())
	check("тотемы рассыпаются", _totems().is_empty())
	ritual._begin()
	await wait(0.2)
	for totem: Enemy in _totems():
		hit(totem, 1e6)
	var winded := func() -> bool: return boss.states.is_in(&"Winded")
	check("разбил тотемы: босс выдохся", await wait_until(winded, 2.0))
	await _ritual_ends_with_the_boss()
	await _ritual_ends_with_the_run()


func _ritual_ends_with_the_boss() -> void:
	var ritual := RitualTrait.new()
	var boss := await _calm_boss(ritual)
	ritual._begin()
	await wait(0.2)
	boss.defeat(true)
	check("без босса тотемы рассыпаются", _totems().is_empty())


## Закрытый забег уносит тотемы раньше босса. Рассыпаться им уже негде.
func _ritual_ends_with_the_run() -> void:
	var ritual := RitualTrait.new()
	var boss := await _calm_boss(ritual)
	ritual._begin()
	await wait(0.2)
	var totems := _totems()
	for totem: Enemy in totems:
		totem.get_parent().remove_child(totem)
	boss.get_parent().remove_child(boss)
	check("тотемы закрытого забега не взрываются", totems.all(_is_standing))
	check("а уходят вместе с ним", totems.all(_is_leaving))
	boss.queue_free()


func _is_standing(totem: Enemy) -> bool:
	return totem.is_alive()


func _is_leaving(totem: Enemy) -> bool:
	return totem.is_queued_for_deletion()


func _pyre() -> void:
	var pyre := PyreTrait.new()
	var boss := await _calm_boss(pyre, 4.0)
	pyre._wait = 0.0
	await wait(5.0)
	await shot("rank_pyre")
	check("внутри круга не жжёт", not is_player_hurt())
	player.global_position = boss.global_position + Vector3(0, 0, 12)
	check("снаружи жжёт", await wait_until(is_player_hurt, 1.5))


func _brand() -> void:
	var brand := BrandTrait.new()
	var boss := await _calm_boss(brand, 3.0)
	brand._mark()
	await wait(1.0)
	await shot("rank_brand")
	var before := boss.health.current
	await wait(BrandTrait.CHASE_TIME + BrandTrait.FREEZE_TIME - 0.6)
	check("метка взрывается под вампиром", is_player_hurt())
	check("и бьёт заманенного босса", boss.health.current < before)
	boss = await _calm_boss(BrandTrait.new(), 14.0)
	brand = boss.traits[-1]
	brand._mark()
	await wait(BrandTrait.CHASE_TIME + 0.1)
	player.global_position += Vector3(8, 0, 0)
	await wait(BrandTrait.FREEZE_TIME + 0.3)
	check("от замершей метки можно уйти", not is_player_hurt())


func _shadows() -> void:
	var shadows := ShadowTrait.new()
	await _calm_boss(shadows)
	shadows._wait = 0.0
	await wait(0.3)
	check("от босса отделяются две тени", _phantoms().size() == 2)


func _vortex() -> void:
	var vortex := VortexTrait.new()
	var boss := await _calm_boss(vortex, 12.0)
	var far := boss.senses.target_distance()
	vortex._open()
	await wait(1.0)
	check("воронка тянет к боссу", boss.senses.target_distance() < far - 3.0)
	check("и взрывается", await wait_until(is_player_hurt, 3.0))


func _bulwark() -> void:
	var bulwark := BulwarkTrait.new()
	var boss := await _calm_boss(bulwark, 6.0)
	bulwark._raise()
	hit(boss, 1e6)
	check("под куполом босса не ранить", boss.health.share() == 1.0)
	check("один удар купол не разобьёт", bulwark.is_casting())
	await shot("rank_bulwark")
	for i in 8:
		hit(boss, boss.health.maximum * 0.02)
	var winded := func() -> bool: return boss.states.is_in(&"Winded")
	check("разбитый купол выбивает его из сил", await wait_until(winded, 2.0))
	bulwark = BulwarkTrait.new()
	await _calm_boss(bulwark, 6.0)
	bulwark._raise()
	bulwark._time_left = 0.1
	check("не успел: по земле бегут волны", await wait_until(is_player_hurt, 3.0))


func _thief() -> void:
	var boss := await _calm_boss(ThiefTrait.new())
	var ability := player.abilities.learn(ability_data("fire"))
	ability.cooldown_left = 0.0
	player.take_hit(Hit.new(10.0).by(boss, MeleeAttack.new()))
	check("рана сбивает силы", not ability.is_ready())


func _skyfall() -> void:
	var boss := await _calm_boss(SkyfallTrait.new(), 20.0)
	await wait(3.0)
	check("пока босс цел, небо молчит", not is_player_hurt())
	boss.health.restore(boss.health.maximum * 0.4)
	check("раненый призывает кару", await wait_until(is_player_hurt, 4.0))
