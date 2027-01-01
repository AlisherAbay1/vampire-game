extends TestSuite
## Честная сложность: босс опасен повадками, а не цифрами. Одна ошибка не убивает,
## от удара можно уйти, а выживший получает время ударить в ответ.

const PLACE := Vector3(18, 0.1, 30)
## Больше этой доли здоровья вампир за секунду не теряет, что бы в него ни летело.
const WORST_SECOND := 0.7

## Столько здоровья у вампира без единой прокачки.
var _full := 0.0


func run() -> void:
	_full = player.health.maximum
	await _one_attack_is_one_wound()
	await _nobody_kills_in_a_second()
	await _fire_is_a_wound_too()
	await _blood_has_a_limit()
	await _evasion_saves()
	await _misses_open_the_boss()
	await _signature_costs_breath()
	_damage_does_not_grow()
	await _traits()


func _boss(id: String, traits: Array[BossTrait] = []) -> Boss:
	heal_player()
	var data: BossData = load("res://actors/enemies/boss/data/%s/%s.tres" % [id, id])
	var boss := spawn_first_boss(data, front(8.0))
	boss.target = player
	for habit in traits:
		boss.traits.append(habit)
		boss.adopt(habit)
		habit.on_stage()
	return boss


## Босс, который сам ничего не делает: видно только одну его повадку.
func _calm_boss(habit: BossTrait) -> Boss:
	var traits: Array[BossTrait] = []
	if habit:
		traits.append(habit)
	var boss := _boss("count", traits)
	boss.data = boss.data.duplicate()
	boss.data.speed = 0.0
	boss.data.attacks = []
	return boss


## Отдыхает между проверками, чтобы запас ран был полон, а прежний босс ничего не оставил.
func _rest() -> void:
	clear_enemies()
	for node in tree.current_scene.get_children():
		if node is Zone or node is Projectile or node is Hazard or node is GroundWave:
			node.queue_free()
	await reset_stage(PLACE)
	player.status.clear()
	await wait(2.0)
	# Голод отнимал бы здоровье сам, без всякого врага.
	player.thirst.feed(BloodThirst.MAXIMUM)
	heal_player()


func _one_attack_is_one_wound() -> void:
	await _rest()
	var boss := _calm_boss(null)
	var attack := MeleeAttack.new()
	for i in 12:
		player.take_hit(Hit.new(10.0).by(boss, attack))
	check("двенадцать клинков одного приёма это одна рана", player.health.current >= _full - 10.5)
	await wait(Fortitude.REST + 0.1)
	player.take_hit(Hit.new(10.0).by(boss, attack))
	check("следующий взмах ранит снова", player.health.current < _full - 15.0)


## Каждый босс показывает коронный приём, вампир без прокачки стоит столбом.
## Раны сразу залечиваются, поэтому считается всё, что прилетело, а не до первой гибели.
func _nobody_kills_in_a_second() -> void:
	for data in every_boss():
		await _rest()
		var boss := spawn_first_boss(data, front(5.0))
		boss.target = player
		boss.states.transition(&"Windup", {"attack": data.signatures[2]})
		var lost: Array[float] = []
		var worst := 0.0
		for i in 50:
			await wait(0.1)
			lost.append(1.0 - player.health.share())
			heal_player()
			var second: Array = lost.slice(-10)
			worst = maxf(worst, second.reduce(func(a: float, b: float) -> float: return a + b))
		check(
			"%s не убивает за секунду (%.2f)" % [data.stages[0].title, worst], worst < WORST_SECOND
		)
	await _rest()
	for i in 20:
		player.take_hit(Hit.new(_full))
	check("двадцать смертельных ударов разом не убивают", not player.is_dead())
	check("но раны настоящие (%.2f)" % player.health.share(), player.health.share() < 0.7)


## Горение и яд подчиняются тем же правилам, что и удары: запасу ран и панцирю.
func _fire_is_a_wound_too() -> void:
	await _rest()
	player.fortitude.shield = 40.0
	player.status.apply(effect(StatusEffect.Kind.BURN), 20.0)
	await wait(1.2)
	check("панцирь горит раньше вампира", not is_player_hurt())
	check("и тратится на это", player.fortitude.shield < 40.0)
	player.status.clear()
	player.fortitude.shield = 0.0
	await _rest()
	player.status.apply(effect(StatusEffect.Kind.BURN, 1.0), _full * 4.0)
	await wait(1.0)
	var left := player.health.share()
	check("и огонь не убивает за секунду (%.2f)" % left, left > 1.0 - WORST_SECOND)
	check("но жжёт", left < 1.0)
	player.status.clear()


func _blood_has_a_limit() -> void:
	await _rest()
	player.health.restore(1.0)
	for i in 50:
		player.fortitude.drink(_full)
	check("кража жизни не делает бессмертным", player.health.share() < Fortitude.DRINK_DEPTH + 0.05)


func _evasion_saves() -> void:
	await _rest()
	var from := player.global_position
	player.evasion.start()
	player.take_hit(Hit.new(50.0))
	check("уклонение спасает от удара", not is_player_hurt())
	check("идеальное готово снова", player.evasion.rest_left == 0.0)
	check("и делает вампира сильнее", player.buffs.damage_scale() > 1.2)
	await wait(0.4)
	check("вампир сместился", from.distance_to(player.global_position) > 2.0)
	await wait(Evasion.REST)
	player.evasion.start()
	check("без удара за спиной уклонение отдыхает", player.evasion.rest_left > 0.0)
	await wait(0.5)
	player.take_hit(Hit.new(20.0))
	check("после рывка вампира снова можно ранить", is_player_hurt())


func _misses_open_the_boss() -> void:
	await _rest()
	var boss := _boss("count")
	boss.states.transition(&"Chase")
	for i in Boss.PATIENCE:
		boss.miss()
	var winded := func() -> bool: return boss.states.is_in(&"Winded")
	check("три идеальных уклонения выбивают босса из сил", await wait_until(winded, 4.0))
	var before := boss.health.current
	hit(boss, boss.health.maximum)
	var open := (before - boss.health.current) / boss.health.maximum
	check("выдохшийся открыт (%.2f)" % open, open > BossGuard.DEPTH * 2.0)
	check("и не бьёт", not boss.states.is_in(&"Windup"))
	var up := func() -> bool: return not winded.call()
	check("потом встаёт", await wait_until(up, WindedState.DURATION + 1.0))


func _signature_costs_breath() -> void:
	await _rest()
	player.health.setup(_full * 100.0)
	var boss := _boss("shogun")
	boss.health.restore(boss.health.maximum * (Boss.SIGNATURE_SHARES[0] - 0.02))
	var winded := func() -> bool: return boss.states.is_in(&"Winded")
	check("после коронного приёма босс выдыхается", await wait_until(winded, 14.0))
	player.health.setup(_full)


func _damage_does_not_grow() -> void:
	clear_enemies()
	var first := _boss("count")
	spawner._bosses_spawned = 6
	var data: BossData = first.boss_data
	var seventh := spawner.spawn_boss(data, front(12.0))
	check("седьмой босс крепче первого", seventh.health.maximum > first.health.maximum)
	check("но бьёт так же", is_equal_approx(seventh.strength(), first.strength()))
	check("первый приходит без повадок", first.traits.is_empty())
	check("седьмой со всеми сразу", seventh.traits.size() == TraitDeck.MOST)
	var kinds := {}
	for habit in seventh.traits:
		kinds[habit.get_script()] = habit.title()
	check("повадки не повторяются", kinds.size() == TraitDeck.MOST and "" not in kinds.values())
	clear_enemies()


func _traits() -> void:
	await _quake()
	await _trail()
	await _mirror()
	await _leech()
	await _stalker()
	await _warden()


func _quake() -> void:
	await _rest()
	var boss := _calm_boss(QuakeTrait.new())
	EventBus.enemy_struck.emit(boss, MeleeAttack.new())
	check("землетряс: кольцо доходит до стоящего", await wait_until(is_player_hurt, 2.5))
	await _rest()
	boss = _calm_boss(QuakeTrait.new())
	EventBus.enemy_struck.emit(boss, MeleeAttack.new())
	var height := player.global_position.y + 1.6
	for i in 20:
		player.global_position.y = height
		player.velocity.y = 0.0
		await wait(0.1)
	check("а в прыжке пробегает под ногами", not is_player_hurt())


func _trail() -> void:
	await _rest()
	var boss := _calm_boss(TrailTrait.new())
	var home := player.global_position
	boss.global_position = home
	await wait(0.1)
	boss.global_position = home + Vector3(6, 0, 0)
	check("след босса жжёт", await wait_until(is_player_hurt, 2.0))


func _mirror() -> void:
	await _rest()
	var mirror := MirrorTrait.new()
	var boss := _calm_boss(mirror)
	hit(boss, 50.0)
	check("пока не блестит, босса можно ранить", boss.health.share() < 1.0)
	mirror._shine()
	var before := boss.health.current
	hit(boss, 50.0)
	check("зеркальный босс урона не получает", boss.health.current == before)
	check("а удар возвращается", await wait_until(is_player_hurt, 3.0))
	await _rest()
	mirror = MirrorTrait.new()
	boss = _calm_boss(mirror)
	var burn := effect(StatusEffect.Kind.BURN, 0.2, 6.0)
	boss.status.apply(burn, 100.0)
	mirror._shine()
	await wait(MirrorTrait.DURATION + MirrorTrait.SHOT_LIFE)
	check("кто перестал бить, тому зеркало не отвечает", not is_player_hurt())
	boss.status.clear()
	mirror._shine()
	boss.take_hit(Hit.new(50.0).with_statuses([burn]))
	check("поджечь зеркало нельзя", not boss.status.has(burn.kind))


func _leech() -> void:
	await _rest()
	var boss := _calm_boss(LeechTrait.new())
	boss.health.restore(boss.health.maximum * 0.5)
	player.take_hit(Hit.new(10.0).by(boss, MeleeAttack.new()))
	check("рана вампира лечит кровососа", boss.health.share() > 0.51)


func _stalker() -> void:
	await _rest()
	var boss := _calm_boss(StalkerTrait.new())
	boss.global_position = player.global_position + Vector3(0, 0, 24)
	boss.states.transition(&"Chase")
	var near := func() -> bool:
		return boss.global_position.distance_to(player.global_position) < 9.0
	check("преследователь приходит сам", await wait_until(near, 8.0))


func _warden() -> void:
	await _rest()
	var boss := _calm_boss(WardenTrait.new())
	await wait(0.3)
	var guards := tree.get_nodes_in_group(&"enemies").filter(
		func(enemy: Enemy) -> bool: return enemy.data == WardenTrait.GUARD
	)
	check("стражи вышли", guards.size() == WardenTrait.COUNT)
	var before := boss.health.current
	hit(boss, 100.0)
	var shielded := before - boss.health.current
	for guard: Enemy in guards:
		guard.queue_free()
	await wait(3.0)
	before = boss.health.current
	hit(boss, 100.0)
	check("без них босс уязвим", before - boss.health.current > shielded * 5.0)
	clear_enemies()
