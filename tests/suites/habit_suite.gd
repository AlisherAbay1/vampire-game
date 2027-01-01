extends TestSuite
## Повадки поздних врагов: каждая меняет то, как с ними драться.

const FAR := 9000.0

var _place := Vector3.ZERO


func run() -> void:
	make_player_immortal()
	_place = player.global_position
	await _shield()
	await _death_blast()
	await _banner()
	await _cloak()
	await _phase()
	await _reborn()
	await _quills()
	await _devour()
	await _dodge()
	await _chill()
	await _dive()
	await _tether()
	await _clones()


## Враг стоит и ничего не делает: проверяем только повадку.
func _spawn_calm(id: String, distance: float) -> Enemy:
	clear_enemies()
	await reset_stage(_place)
	heal_player()
	var enemy := spawner.spawn(enemy_data(id), front(distance))
	await wait(0.1)
	enemy.set_physics_process(false)
	return enemy


func _hurt(enemy: Enemy, amount: float, from: Vector3, statuses: Array[StatusEffect] = []) -> float:
	var before := enemy.health.current
	enemy.take_hit(Hit.new(amount, Vector3.ZERO, from).with_statuses(statuses))
	return before - enemy.health.current


func _facing(enemy: Enemy) -> Vector3:
	return -enemy.model.global_basis.z.normalized()


func _shield() -> void:
	var guard := await _spawn_calm("tower_guard", 6.0)
	var ahead := guard.global_position + _facing(guard) * 5.0
	var behind := guard.global_position - _facing(guard) * 5.0
	var blocked := _hurt(guard, 40.0, ahead)
	var clean := _hurt(guard, 40.0, behind)
	check("щит держит удар спереди", blocked < clean * 0.3)
	check("со спины щит не спасает", clean > 30.0)
	guard.health.restore(guard.health.maximum)
	for i in 3:
		_hurt(guard, guard.health.maximum * 0.3, ahead)
	check("щит раскалывается", _hurt(guard, 40.0, ahead) > 30.0)
	guard = await _spawn_calm("tower_guard", 6.0)
	ahead = guard.global_position + _facing(guard) * 5.0
	_hurt(guard, 40.0, ahead, [effect(StatusEffect.Kind.STUN)])
	check("оглушённый щитом не закроется", _hurt(guard, 40.0, ahead) > 30.0)


func _death_blast() -> void:
	var bomber := await _spawn_calm("bomber", 2.5)
	hit(bomber, FAR)
	hit(bomber, FAR)
	check("подрывник взрывается после смерти", await wait_until(is_player_hurt, 2.0))
	bomber = await _spawn_calm("bomber", 2.5)
	hit(bomber, FAR)
	bomber.finish_absorption()
	await wait(1.6)
	check("поглощённый не взрывается", not is_player_hurt())


func _banner() -> void:
	var lord := await _spawn_calm("banner_lord", 9.0)
	var friend := spawner.spawn(enemy_data("thug"), lord.global_position + Vector3.RIGHT * 3.0)
	var calm := friend.pace()
	check("знамя воодушевляет соседей", await wait_until(friend.is_inspired, 2.0))
	check("воодушевлённый быстрее", friend.pace() > calm)
	hit(lord, FAR)
	hit(lord, FAR)
	var cooled := func() -> bool: return not friend.is_inspired()
	check("без знаменосца запал проходит", await wait_until(cooled, 3.0))


func _cloak() -> void:
	var stalker := await _spawn_calm("alley_stalker", 14.0)
	stalker.states.transition(&"Chase")
	check("вдали потрошитель невидим", await wait_until(_is_faded.bind(stalker), 3.0))
	hit(stalker, 5.0)
	var shows := func() -> bool: return not _is_faded(stalker)
	check("рана его выдаёт", await wait_until(shows, 1.0))


func _is_faded(enemy: Enemy) -> bool:
	return enemy.model.faded() > 0.5


func _phase() -> void:
	var paper := await _spawn_calm("shikigami", 6.0)
	check("сикигами становится тенью", await wait_until(_is_faded.bind(paper), 6.0))
	var burn := effect(StatusEffect.Kind.BURN)
	check("тень не ранить", _hurt(paper, 20.0, Vector3.INF, [burn]) == 0.0)
	check("и не поджечь", not paper.status.has(burn.kind))
	var solid := func() -> bool: return paper.model.faded() < 0.1
	check("и возвращается в тело", await wait_until(solid, 4.0))
	check("тело ранить можно", _hurt(paper, 20.0, Vector3.INF) > 0.0)


func _reborn() -> void:
	var legate := await _spawn_calm("bone_legate", 8.0)
	hit(legate, FAR)
	hit(legate, FAR)
	await wait(1.0)
	check("легат рассыпался", _living("bone_legate").is_empty())
	var risen := func() -> bool: return not _living("bone_legate").is_empty()
	check("и встал снова", await wait_until(risen, 3.0))
	await wait(1.5)
	for enemy in _living("bone_legate"):
		hit(enemy, FAR)
		hit(enemy, FAR)
	await wait(4.0)
	check("второй раз уже не встаёт", _living("bone_legate").is_empty())


func _living(id: String) -> Array:
	return tree.get_nodes_in_group(&"enemies").filter(
		func(enemy: Enemy) -> bool: return enemy.data.id == id and enemy.is_alive()
	)


func _quills() -> void:
	var beast := await _spawn_calm("behemoth", 3.6)
	_hurt(beast, 30.0, player.global_position)
	check("шкура бегемота отвечает иглами", await wait_until(is_player_hurt, 2.0))
	beast = await _spawn_calm("behemoth", 12.0)
	_hurt(beast, 30.0, player.global_position)
	await wait(1.5)
	check("издали бить безопасно", not is_player_hurt())
	beast = await _spawn_calm("behemoth", 3.6)
	_hurt(beast, 30.0, player.global_position, [effect(StatusEffect.Kind.STUN)])
	await wait(1.5)
	check("оглушённый иглами не отвечает", not is_player_hurt())


func _devour() -> void:
	var glutton := await _spawn_calm("gaki", 8.0)
	var prey := spawner.spawn(enemy_data("thug"), glutton.global_position + Vector3.RIGHT * 3.0)
	await wait(0.1)
	hit(glutton, glutton.health.maximum * 0.6)
	var hungry := glutton.health.current
	var might := glutton.might
	hit(prey, FAR)
	var fed := func() -> bool: return glutton.health.current > hungry
	check("обжора съедает ослабевшего", await wait_until(fed, 4.0))
	check("и становится сильнее", glutton.might > might)
	check("жертвы больше нет", not is_instance_valid(prey) or not prey.is_alive())
	var plain := enemy_data("gaki")
	var seen := glutton.model.scale.y
	var body: CapsuleShape3D = glutton._collision.shape
	check("обжора вырос на глазах (x%.2f)" % seen, seen > 1.05)
	check("и тело выросло вместе с видом", is_equal_approx(body.height / plain.height, seen))
	check("попасть по нему теперь легче", is_equal_approx(glutton.data.radius / plain.radius, seen))
	check("остальные обжоры прежние", spawner.spawn(plain, front(20.0)).data.height < body.height)


func _dodge() -> void:
	var tiger := await _spawn_calm("byakko", 7.0)
	check("первый удар по тигру мимо", _hurt(tiger, 50.0, player.global_position) == 0.0)
	check("второй достаёт", _hurt(tiger, 50.0, player.global_position) > 0.0)
	for kind: StatusEffect.Kind in [
		StatusEffect.Kind.FREEZE, StatusEffect.Kind.STUN, StatusEffect.Kind.BURN
	]:
		tiger = await _spawn_calm("byakko", 7.0)
		var what: String = StatusEffect.TITLES[kind]
		var lost := _hurt(tiger, 50.0, player.global_position, [effect(kind)])
		check("%s увёртке не мешает" % what, lost == 0.0 and not tiger.status.has(kind))
		_hurt(tiger, 50.0, player.global_position, [effect(kind)])
		check("%s ложится со второго удара" % what, tiger.status.has(kind))
	await _dodge_saves_from_touches()


## Слияние трогает врага стихией сверх удара: мимо прошёл удар, мимо и стихия.
func _dodge_saves_from_touches() -> void:
	var tiger := await _spawn_calm("byakko", 7.0)
	var fusion := AbilityFusion.combine(
		ability_data("fire"), ability_data("ice_lances"), FusionPath.default()
	)
	var context := CastContext.new(player, AbilityInstance.new(fusion))
	context.strike(tiger)
	check("стихия слияния промахивается вместе с ударом", tiger.status.kinds().is_empty())
	context.strike(tiger)
	check("а попавшая остаётся", not tiger.status.kinds().is_empty())


func _chill() -> void:
	await _spawn_calm("onryo", 4.0)
	var stiff := func() -> bool: return player.status.has(StatusEffect.Kind.SLOW)
	check("рядом с онрё ноги вязнут", await wait_until(stiff, 2.0))
	await _spawn_calm("onryo", 14.0)
	await wait(1.5)
	check("издали не вязнут", not stiff.call())


func _dive() -> void:
	var worm := await _spawn_calm("frost_worm", 12.0)
	worm.set_physics_process(true)
	worm.states.transition(&"Windup", {"attack": _attack_of(worm, DiveAttack)})
	var under := func() -> bool: return worm.states.is_in(&"Buried")
	check("червь уходит под землю", await wait_until(under, 2.0))
	check("там его не достать", _hurt(worm, 50.0, Vector3.INF) == 0.0)
	_nobody_aims_underground(worm)
	check("выныривает под героем", await wait_until(is_player_hurt, 4.0))
	await wait(0.3)
	check("и снова уязвим", worm.is_vulnerable() and _hurt(worm, 50.0, Vector3.INF) > 0.0)
	check("и снова под прицелом", Targeting.nearest(tree, worm.center(), 5.0) == worm)


## Силы вампира не тратятся на того, кого под землёй всё равно не достать.
func _nobody_aims_underground(worm: Enemy) -> void:
	var at := worm.center()
	var eyes := at + Vector3.UP * 4.0
	var ray := Targeting.along_ray(player.get_world_3d(), tree, eyes, Vector3.DOWN, 10.0)
	check("самонаводка зарывшегося не ищет", Targeting.nearest(tree, at, 5.0) == null)
	check("прицел его не ловит", ray == null)
	check("и взрыв не задевает", Targeting.in_radius(tree, at, 3.0).is_empty())


func _attack_of(enemy: Enemy, kind: Script) -> EnemyAttack:
	for attack in enemy.data.attacks:
		if attack.get_script() == kind:
			return attack
	return null


func _tether() -> void:
	var lady := await _spawn_calm("blood_matriarch", 7.0)
	_hurt(lady, lady.health.maximum * 0.5, Vector3.INF)
	var before := lady.health.current
	_attack_of(lady, TetherAttack).strike(lady)
	await wait(1.4)
	check("нить пьёт жизнь героя", is_player_hurt())
	check("и лечит графиню", lady.health.current > before)
	player.global_position += Vector3.UP * 60.0
	await wait(0.6)
	heal_player()
	await wait(1.0)
	check("вдали нить рвётся", not is_player_hurt())


func _clones() -> void:
	var goat := await _spawn_calm("baphomet", 9.0)
	_attack_of(goat, CloneAttack).strike(goat)
	await wait(0.2)
	var phantoms := _living("baphomet").filter(
		func(enemy: Enemy) -> bool: return enemy.is_phantom()
	)
	check("двойники встают рядом", phantoms.size() == 3)
	var kills: int = session.kills
	hit(phantoms[0], 10.0)
	await wait(0.2)
	check("двойник рассыпается от одной раны", _living("baphomet").size() == 3)
	check("и победой не считается", session.kills == kills)
	check("настоящий на месте", not goat.is_phantom() and goat.is_alive())
