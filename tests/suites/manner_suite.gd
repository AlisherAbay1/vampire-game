extends TestSuite
## Слияние это одна новая сила: у каждой пары семейств своя механика, она бьёт, не выдаёт
## чужих фокусов и по силе держится рядом с тем, из чего собрана.

const PLACE := Vector3(18, 0.1, 30)


func run() -> void:
	make_player_immortal()
	_every_pair_has_a_manner()
	_every_fusion_is_one_power()
	_cast_leaves_memory()
	await _every_manner_hurts()
	await _near_miss_finds_the_enemy()
	await _touches_work()
	await _touches_count_game_time()
	await _guest_waits_for_the_finisher()
	await _guest_leaves_with_the_weapon()
	await _beast_speaks_with_the_guest_power()


func _every_pair_has_a_manner() -> void:
	var missing: Array[String] = []
	for a: String in AbilityDelivery.Family:
		for b: String in AbilityDelivery.Family:
			if FusionManner.of(AbilityDelivery.Family[a], AbilityDelivery.Family[b]) == null:
				missing.append("%s %s" % [a, b])
	check("у каждой пары семейств своя механика %s" % [missing], missing.is_empty())


## Все пары обычных сил, а не примеры: лишнее пряталось именно в редких сочетаниях.
func _every_fusion_is_one_power() -> void:
	var all: Array[AbilityData] = []
	for file in ResourceLoader.list_directory("res://abilities/data/"):
		all.append(load("res://abilities/data/" + file))
	var several: Array[String] = []
	var strangers: Array[String] = []
	var weak: Array[String] = []
	var names: Dictionary[String, bool] = {}
	for i in all.size():
		for k in range(i + 1, all.size()):
			if AbilityFusion.find_recipe(all[i].id, all[k].id):
				continue
			var data := AbilityFusion.combine(all[i], all[k], FusionPath.default())
			names[data.title] = true
			if FusionBond.has_vessel(all[i]) or FusionBond.has_vessel(all[k]):
				continue
			var pair := "%s и %s" % [all[i].title, all[k].title]
			if data.deliveries.size() != 1 or not data.deliveries[0].payload.is_empty():
				several.append(pair)
			var steps := [all[i], all[k]].any(_is_step)
			if (data.deliveries[0] as WorkDelivery).leaps and not steps:
				strangers.append(pair)
			var parts := FusionBudget.per_second(all[i]) + FusionBudget.per_second(all[k])
			var share := FusionBudget.per_second(data) / parts
			if share < 0.4 or share > 2.0:
				weak.append("%s: %.2f" % [pair, share])
	check("слияние заклинаний это одна сила %s" % [several.slice(0, 3)], several.is_empty())
	check("не переносит, если не умели части %s" % [strangers.slice(0, 3)], strangers.is_empty())
	check("сила слияния держится у суммы частей %s" % [weak.slice(0, 3)], weak.is_empty())
	check("разных слияний тысячи (%d)" % names.size(), names.size() > 3000)


## Применение и прикосновение не должны держать друг друга: иначе каждое слияние остаётся
## в памяти до конца игры, а при выходе она падает.
func _cast_leaves_memory() -> void:
	var fusion := AbilityFusion.combine(
		ability_data("fire"), ability_data("ice_lances"), FusionPath.default()
	)
	var context := CastContext.new(player, AbilityInstance.new(fusion))
	var ghost: WeakRef = weakref(context)
	context = null
	check("применённое слияние уходит из памяти", ghost.get_ref() == null)


func _is_step(ability: AbilityData) -> bool:
	return ability.deliveries[0].family() == AbilityDelivery.Family.STEP


func _every_manner_hurts() -> void:
	for pair: Array in Rehearsal.WORKS:
		await reset_stage(PLACE)
		var crowd: Array[Enemy] = []
		for side: float in [-1.6, 0.0, 1.6]:
			crowd.append(_statue(front(6.0) + Vector3(side, 0, 0)))
		var fusion := _cast(pair[0], pair[1])
		check("«%s» ранит" % fusion.title, await _reaches(crowd))
		var guests := Targeting.thralls(tree).filter(
			func(thrall: Enemy) -> bool: return not thrall.allegiance.is_lure
		)
		check("«%s» никого не призывает" % fusion.title, guests.is_empty())
		_sweep()


## Вампир стоит и смотрит в одну точку. Сила, которая ждёт от него бега или взмахов взглядом,
## в игре выглядела бы пустышкой.
func _reaches(crowd: Array[Enemy]) -> bool:
	return await wait_until(func() -> bool: return crowd.any(_is_hurt), 4.0)


## Прицел чуть выше врага не уносит творение в конец улицы.
func _near_miss_finds_the_enemy() -> void:
	await reset_stage(PLACE)
	var enemy := _statue(front(9.0))
	player.head.rotation.x = 0.25
	await wait(0.1)
	var context := CastContext.new(player, AbilityInstance.new(ability_data("fire")))
	var gap := enemy.gap_to(context.landing_point(28.0))
	check("взгляд прошёл мимо: сила ложится под врага (%.1f м)" % gap, gap < 1.0)
	player.head.rotation.x = 0.0
	clear_enemies()


func _touches_work() -> void:
	var marks := {
		AbilityData.Element.FIRE: StatusEffect.Kind.BURN,
		AbilityData.Element.WATER: StatusEffect.Kind.SLOW,
		AbilityData.Element.DEATH: StatusEffect.Kind.POISON,
	}
	for element: AbilityData.Element in marks:
		await reset_stage(PLACE)
		var enemy := _statue(front(5.0))
		_touch([element]).land(enemy, 10.0, false)
		var phrase := ElementTouch.PHRASES[element]
		check("%s: касание оставляет след" % phrase, enemy.status.has(marks[element]))
		clear_enemies()
	await reset_stage(PLACE)
	var struck := _statue(front(5.0))
	var neighbour := _statue(front(8.0))
	_touch([AbilityData.Element.LIGHTNING]).land(struck, 100.0, false)
	check("разряд скачет на соседа", _is_hurt(neighbour))
	var before := struck.health.current
	_touch([AbilityData.Element.SHADOW]).land(struck, 100.0, false)
	await wait(ElementTouch.ECHO_DELAY + 0.2)
	check("тень повторяет удар", struck.health.current < before)
	clear_enemies()


## Гибель босса замедляет время, и шагов физики в секунде становится больше.
## Отдых между касаниями от этого не растягивается.
func _touches_count_game_time() -> void:
	await reset_stage(PLACE)
	var enemy := _statue(front(5.0))
	var touch := _touch([AbilityData.Element.WATER])
	touch.land(enemy, 10.0, false)
	await wait(ElementTouch.REST + 0.1)
	touch.land(enemy, 10.0, false)
	check("два касания ещё не заморозка", not enemy.status.has(StatusEffect.Kind.FREEZE))
	Engine.physics_ticks_per_second = 240
	await wait(ElementTouch.REST + 0.1)
	touch.land(enemy, 10.0, false)
	Engine.physics_ticks_per_second = 60
	check("третье замораживает и в замедлении", enemy.status.has(StatusEffect.Kind.FREEZE))
	clear_enemies()


func _touch(elements: Array[AbilityData.Element]) -> ElementTouch:
	var ability := AbilityData.new()
	ability.touches = elements
	return ElementTouch.new(player, ability)


## Сила внутри меча не срабатывает сама: её отпускает последний удар серии.
func _guest_waits_for_the_finisher() -> void:
	await reset_stage(PLACE)
	_statue(front(3.0))
	var sword := _cast("sword", "fire")
	check("в мече живёт вторая сила", sword.deliveries[0].payload.size() == 1)
	await wait(0.3)
	check("одним взмахом заклинания она не вырывается", _works() == 0)
	var most := 0
	for i in player.melee.weapon.combo.size() * 8:
		player.melee.attack()
		await wait(0.1)
		most = maxi(most, _works())
	check("серия выпускает её", most > 0)
	_sweep()


func _guest_leaves_with_the_weapon() -> void:
	await reset_stage(PLACE)
	_cast("sword", "fire")
	await wait(0.3)
	_cast("reaper_scythe", "")
	await wait(0.3)
	player.channels.release()
	await wait(0.2)
	check("новое оружие не бьёт силой прежнего", _works() == 0)
	_sweep()


## Меч внутри зверя становится его приёмом: он сам бьёт полумесяцами.
func _beast_speaks_with_the_guest_power() -> void:
	for guest: String in ["fire", "sword"]:
		await reset_stage(PLACE)
		_statue(front(9.0))
		var spoken := [0]
		var count := func(node: Node) -> void: spoken[0] += int(node is Projectile)
		_cast("toad_call", guest)
		await wait(0.3)
		var beast := Targeting.thralls(tree)[0]
		beast.data = beast.data.duplicate()
		beast.data.attacks = []
		tree.node_added.connect(count)
		var spoke := func() -> bool: return spoken[0] > 0
		check("жаба сама применяет вложенное: %s" % guest, await wait_until(spoke, 8.0))
		tree.node_added.disconnect(count)
		_sweep()


## Сколько снарядов сейчас летит: силой внутри меча взят огненный шар.
func _works() -> int:
	return tree.current_scene.find_children("*", "Projectile", true, false).size()


func _cast(first: String, second: String) -> AbilityData:
	var data := ability_data(first)
	if second != "":
		data = AbilityFusion.combine(data, ability_data(second), FusionPath.default())
	player.caster.cast(AbilityInstance.new(data))
	return data


func _statue(at: Vector3) -> Enemy:
	var data: EnemyData = enemy_data("knight").duplicate()
	data.speed = 0.0
	data.attacks = []
	var enemy := spawner.spawn(data, at)
	enemy.health.setup(500000.0)
	return enemy


func _is_hurt(enemy: Enemy) -> bool:
	return is_instance_valid(enemy) and enemy.health.current < enemy.health.maximum


func _sweep() -> void:
	clear_enemies()
	player.melee.drop()
	for node in tree.current_scene.get_children():
		if node is Working or node is Projectile or node is Zone:
			node.queue_free()
