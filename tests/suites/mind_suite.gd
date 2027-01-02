extends TestSuite
## Ум толпы: враги окружают, бьют по очереди, обходят с тыла, держат дистанцию, бьют
## на опережение, уворачиваются и боятся. И при этом никто не стоит без дела.

const PLACE := Vector3(18, 0.1, 30)
const FAR := 9000.0
const TEMPERS := "res://actors/enemies/mind/tempers/"


func run() -> void:
	make_player_immortal()
	_everyone_has_a_temper()
	await _crowd_surrounds()
	await _blows_take_turns()
	await _dead_free_their_turn()
	await _wounded_answers()
	await _hunter_steps_back()
	await _shooter_keeps_away()
	await _shepherd_hides()
	await _hunter_comes_from_behind()
	await _shots_lead()
	await _dodges_what_flies()
	await _absorption_scares()
	await _healer_waits_for_patients()
	await _crowd_gets_smarter()
	await _walkers_besiege_a_roof()
	await _simple_minds_stay_simple()


func _mind() -> PackMind:
	return spawner.mind


func _reset(cunning := 1.0) -> void:
	clear_enemies()
	await reset_stage(PLACE)
	await wait(0.3)
	heal_player()
	_mind().cunning = cunning


func _group(id: String, count: int, distance: float, step := 1.6) -> Array[Enemy]:
	var group: Array[Enemy] = []
	for i in count:
		var aside := Vector3((i % 4 - 1.5) * step, 0, -(i / 4) * step)
		var enemy := spawner.spawn(enemy_data(id), front(distance) + aside)
		enemy.health.setup(1e6)
		group.append(enemy)
	return group


## Враг, который думает, но не бьёт: его видно дольше одного удара.
func _pacifist(id: String, distance: float) -> Enemy:
	var enemy := spawner.spawn(enemy_data(id), front(distance))
	enemy.health.setup(1e6)
	enemy.attack_cooldown = INF
	return enemy


func _gap(enemy: Enemy) -> float:
	return enemy.senses.to_target().length()


func _everyone_has_a_temper() -> void:
	var simple: Array[String] = []
	var seen := {}
	for home in LocationData.all():
		for data in home.roster:
			if data.temper == null:
				simple.append(data.title)
			else:
				seen[data.temper.resource_path] = true
	check("у каждого жителя есть нрав, без него: %s" % [simple], simple.is_empty())
	var tempers := Array(ResourceLoader.list_directory(TEMPERS))
	check("все нравы в деле: %d" % tempers.size(), seen.size() == tempers.size())
	var bosses := every_boss().all(
		func(boss: BossData) -> bool:
			return boss.stages.all(func(stage: EnemyData) -> bool: return stage.temper == null)
	)
	check("боссы дерутся по-своему", bosses)


## Насколько толпа сбилась в одну сторону: 1 все вместе, 0 равномерным кольцом.
func _lopsided(group: Array[Enemy]) -> float:
	var sum := Vector2.ZERO
	for enemy in group:
		var to := enemy.global_position - player.global_position
		sum += Vector2(to.x, to.z).normalized()
	return sum.length() / group.size()


func _crowd_surrounds() -> void:
	await _reset()
	var group := _group("thug", 16, 9.0)
	await wait(0.2)
	var before := _lopsided(group)
	await wait(9.0)
	var after := _lopsided(group)
	check("толпа окружает (%.2f, было %.2f)" % [after, before], after < 0.4 and before > 0.8)


func _blows_take_turns() -> void:
	await _reset()
	var group := _group("runner", 20, 7.0)
	var most := 0
	var strikers := {}
	var note := func(enemy: Enemy, _attack: EnemyAttack) -> void: strikers[enemy] = true
	EventBus.enemy_struck.connect(note)
	for i in 120:
		await wait(0.1)
		var swinging := group.filter(
			func(enemy: Enemy) -> bool: return enemy.states.is_in(&"Windup")
		)
		most = maxi(most, swinging.size())
	EventBus.enemy_struck.disconnect(note)
	var limit := _mind().limit(PackMind.Turn.CLOSE) + PackMind.SPARE
	check("разом замахиваются не больше %d: %d" % [limit, most], most <= limit)
	check("но и не меньше двух", most >= 2)
	check("очередь доходит до многих: %d из 20" % strikers.size(), strikers.size() >= 12)
	check("и вампиру достаётся", is_player_hurt())


func _dead_free_their_turn() -> void:
	await _reset()
	var close := PackMind.Turn.CLOSE
	for enemy in _group("thug", 12, 3.0, 0.9):
		_mind().take_turn(enemy, close, 1.0)
	var busy := _mind().busy(close)
	clear_enemies()
	await wait(1.2)
	check("мёртвые очередь не держат (было %d)" % busy, busy > 0 and _mind().busy(close) == 0)


func _wounded_answers() -> void:
	await _reset()
	var close := PackMind.Turn.CLOSE
	var group := _group("thug", 12, 5.0, 0.9)
	await wait(0.1)
	var left: Enemy = null
	for enemy in group:
		if not _mind().take_turn(enemy, close, 5.0):
			left = enemy
	check("на всех очереди не хватает", left != null)
	check("раненый бьёт вне очереди", _mind().take_turn(left, close, 1.0, true))


func _hunter_steps_back() -> void:
	await _reset()
	var hound := spawner.spawn(enemy_data("runner"), front(2.0))
	hound.health.setup(1e6)
	check("хищник кусает", await wait_until(is_player_hurt, 3.0))
	var left := func() -> bool: return _gap(hound) > 3.2
	check("и отскакивает", await wait_until(left, 1.5))
	heal_player()
	check("а потом бросается снова", await wait_until(is_player_hurt, 4.0))


func _shooter_keeps_away() -> void:
	await _reset()
	var mage := spawner.spawn(enemy_data("pyro"), front(3.0))
	mage.health.setup(1e6)
	var near := mage.data.temper.near
	var left := func() -> bool: return _gap(mage) > near - 0.8
	check("стрелок отходит от вампира", await wait_until(left, 4.0))
	heal_player()
	check("и не бросает стрелять", await wait_until(is_player_hurt, 5.0))
	var from := mage.global_position
	await wait(2.0)
	check("между выстрелами не стоит на месте", from.distance_to(mage.global_position) > 0.8)
	check("и далеко не уходит (%.1f)" % _gap(mage), _gap(mage) < mage.data.temper.far + 2.0)


func _shepherd_hides() -> void:
	await _reset()
	_group("brute", 6, 6.0, 2.0)
	var leader := _pacifist("necromancer", 5.0)
	await wait(7.0)
	var ahead := 0
	for enemy in Targeting.all(tree):
		ahead += int(enemy != leader and _gap(enemy) < _gap(leader))
	check("пастырь прячется за спинами (%d из 6)" % ahead, ahead >= 5)


## Обход зависит от улиц вокруг, поэтому считаем по многим попыткам.
func _hunter_comes_from_behind() -> void:
	await _reset()
	var from := {}
	var data := enemy_data("ghoul").duplicate()
	data.temper = data.temper.duplicate()
	data.temper.flanking = 1.0
	for point in city.streets_around(PLACE, 22.0, 40.0).slice(0, 12):
		var hunter := spawner.spawn(data, point + Vector3.UP * 0.1)
		hunter.health.setup(1e6)
		from[hunter] = (point - PLACE).normalized()
	var total := from.size()
	var flankers := {}
	var turned := 0
	for i in 140:
		await wait(0.1)
		for hunter: Enemy in from.keys():
			if hunter.tactics.plan == EnemyTactics.Plan.FLANK:
				flankers[hunter] = true
			if _gap(hunter) < 6.0:
				turned += int(hunter.senses.to_target().normalized().dot(from[hunter]) > -0.5)
				from.erase(hunter)
				hunter.queue_free()
	check("хищники дошли, отстали %d из %d" % [from.size(), total], from.size() <= 1)
	check("в обход пошли %d" % flankers.size(), flankers.size() >= 6)
	check("и вышли с другой стороны: %d" % turned, turned >= 3)


func _shots_lead() -> void:
	await _reset()
	var archer := _pacifist("archer", 12.0)
	check("по стоящему целят прямо", archer.senses.target_shift(1.0).length() < 0.2)
	for i in 60:
		player.velocity = Vector3(8, 0, 0)
		player.global_position = PLACE
		await wait(0.0166)
	var shift := archer.senses.target_shift(1.0)
	check("по бегущему на опережение (%.1f м)" % shift.x, shift.x > 2.0 and absf(shift.z) < 0.5)
	check("но не дальше, чем он пробежит", shift.x < 8.5)
	var totem := _pacifist("warden_eye", 12.0)
	check("глупый не гадает", totem.senses.target_shift(1.0) == Vector3.ZERO)


func _dodges_what_flies() -> void:
	await _reset()
	master(["fire", "frost"])
	var fire: AbilityInstance = player.abilities.owned[&"fire"]
	var dodged := 0
	var twice := 0
	for i in 10:
		await _reset()
		var ronin := _pacifist("ronin", 14.0)
		ronin.data = ronin.data.duplicate()
		ronin.data.speed = 0.01
		await wait(2.2)
		player.head.rotation.x = 0.0
		var start := ronin.global_position
		player.caster.casted.emit(fire)
		await wait(0.5)
		var moved := start.distance_to(ronin.global_position) > 1.2
		dodged += int(moved)
		start = ronin.global_position
		player.caster.casted.emit(fire)
		await wait(0.5)
		twice += int(moved and start.distance_to(ronin.global_position) > 1.2)
	check("дуэлянт отскакивает от летящего: %d из 10" % dodged, dodged >= 3 and dodged < 10)
	check("но дважды подряд не может", twice == 0)
	var crowd := _group("ronin", 12, 10.0, 0.3)
	for enemy in crowd:
		enemy.attack_cooldown = INF
		enemy.tactics._dodge_rest = 0.0
	await wait(0.1)
	player.caster.casted.emit(fire)
	await wait(0.1)
	var away := crowd.filter(func(enemy: Enemy) -> bool: return enemy.tactics._dodge_rest > 4.0)
	check("вся толпа не разбежится: %d" % away.size(), away.size() in [1, PackMind.MOST_DODGERS])


func _absorption_scares() -> void:
	await _reset()
	var group := _group("thug", 12, 5.0, 1.0)
	await wait(0.3)
	var victim: Enemy = group.pop_back()
	hit(victim, FAR * FAR)
	victim.finish_absorption()
	var scared := group.filter(_is_fleeing)
	check("сброд видит, как пьют соседа, и бежит: %d" % scared.size(), scared.size() >= 3)
	check("но не весь", scared.size() < group.size())
	var runner: Enemy = scared[0]
	var gap := _gap(runner)
	await wait(1.2)
	check("бегущий отдаляется", _gap(runner) > gap + 1.5)
	check("но потом возвращается", await wait_until(func() -> bool: return _gap(runner) < 4.5, 9.0))
	await _reset()
	var brutes := _group("brute", 6, 5.0, 1.5)
	var leader := spawner.spawn(enemy_data("necromancer"), front(6.0))
	await wait(0.1)
	hit(leader, FAR)
	hit(leader, FAR)
	check("громилу не испугать", not brutes.any(_is_fleeing))


func _is_fleeing(enemy: Enemy) -> bool:
	return enemy.tactics._fright_left > 0.0


func _healer_waits_for_patients() -> void:
	await _reset()
	var doctor := _pacifist("plague_doctor", 8.0)
	var friend := _pacifist("thug", 9.0)
	await wait(0.1)
	var is_cure := func(attack: EnemyAttack) -> bool: return attack is MendAttack
	var cure: EnemyAttack = doctor.data.attacks.filter(is_cure)[0]
	check("здоровых лекарь не лечит", not cure.is_wanted(doctor))
	friend.health.restore(friend.health.maximum * 0.5)
	check("раненого лечит", cure.is_wanted(doctor))


func _crowd_gets_smarter() -> void:
	session.kills = 0
	session.score_changed.emit()
	check("в начале охоты толпа проста", _mind().cunning == 0.0)
	session.kills = 400
	session.score_changed.emit()
	check("с победами умнеет", _mind().cunning == 1.0)
	session.kills = 0
	session.score_changed.emit()
	await _reset(0.0)
	_mind().crowd = 0
	var few := _mind().limit(PackMind.Turn.CLOSE)
	_mind().crowd = 60
	check("в гуще бьют чаще", _mind().limit(PackMind.Turn.CLOSE) > few)


## Кому на крышу не забраться, те не толпятся под стеной, где их накрыло бы одним ударом.
func _walkers_besiege_a_roof() -> void:
	await _reset()
	var group := _group("thug", 12, 8.0)
	for i in 90:
		player.global_position = PLACE + Vector3.UP * 12.0
		player.velocity = Vector3.ZERO
		await wait(0.1)
	var least := INF
	for enemy in group:
		least = minf(least, _gap(enemy))
	check("под крышей не толпятся (ближайший в %.1f м)" % least, least > 4.0)


## Слуги, боссы и те, кого отвлекла приманка, дерутся просто: очереди им не нужны.
func _simple_minds_stay_simple() -> void:
	await _reset()
	var thrall := spawner.spawn(enemy_data("runner"), front(3.0))
	thrall.allegiance.enthrall(60.0, 1.0)
	await wait(0.6)
	check("слуга не охотится на хозяина", not thrall.tactics.is_hunting())
	var prey := _pacifist("brute", 6.0)
	var hurt := func() -> bool: return prey.health.share() < 1.0
	check("и бьёт врагов", await wait_until(hurt, 8.0))
	clear_enemies()
	var boss := spawn_first_boss(location().bosses[0], front(8.0))
	boss.target = player
	check("босс бьёт без очереди", boss.tactics.may_strike(boss.data.attacks[0]))
	clear_enemies()
