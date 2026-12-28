extends TestSuite
## Перековка: два оружия становятся одним новым, у него свои удары и свой завершающий приём,
## а третье оружие перековывает его ещё раз.

const PLACE := Vector3(18, 0.1, 30)
const FIRST := "sword"
const SECOND := "reaper_scythe"


func run() -> void:
	make_player_immortal()
	_every_pair_of_kinds_has_a_pattern()
	_two_weapons_become_one()
	_order_only_swaps_the_halves()
	_third_weapon_reforges()
	await _held_in_one_hand()
	await _double_blade_cuts_twice()
	await _every_technique_hurts()
	await _technique_and_guest_take_turns()
	await _beast_uses_the_technique()
	_forged_leaves_memory()


func _every_pair_of_kinds_has_a_pattern() -> void:
	var kinds: Array[WeaponData.Kind] = []
	kinds.assign(WeaponData.Kind.values().slice(1))
	var missing: Array[String] = []
	var used: Dictionary[WeaponPattern, bool] = {}
	for a in kinds:
		for b in kinds:
			var pattern := WeaponPattern.of(a, b)
			if pattern == null:
				missing.append("%d %d" % [a, b])
			else:
				used[pattern] = true
	check("у каждой пары видов свой образец %s" % [missing], missing.is_empty())
	check("каждый образец достижим", used.size() == WeaponPattern.all().size())
	var stale := WeaponPattern.all().filter(
		func(pattern: WeaponPattern) -> bool:
			return kinds.any(
				func(kind: WeaponData.Kind) -> bool:
					return WeaponPattern.of(pattern.weapon.kind, kind) == pattern
			)
	)
	check("третье оружие всегда даёт что-то новое %s" % [stale], stale.is_empty())


## Все пары обычных оружий: ровно одно оружие, и только в одной руке.
func _two_weapons_become_one() -> void:
	var armed: Array[AbilityData] = []
	for file in ResourceLoader.list_directory("res://abilities/data/"):
		var ability := load("res://abilities/data/" + file) as AbilityData
		if _weapons_of(ability).size() > 0:
			armed.append(ability)
	check("оружие есть у пяти сил", armed.size() == 5)
	var wrong: Array[String] = []
	for i in armed.size():
		for k in range(i + 1, armed.size()):
			if AbilityFusion.find_recipe(armed[i].id, armed[k].id):
				continue
			var fusion := AbilityFusion.combine(armed[i], armed[k], FusionPath.default())
			var weapons := _weapons_of(fusion)
			var is_new := weapons.size() == 1 and weapons[0].pattern != null
			if not is_new or weapons[0].offhand or not weapons[0].pattern.noun in fusion.title:
				wrong.append(fusion.title)
	check("из двух оружий выходит одно новое %s" % [wrong], wrong.is_empty())


func _order_only_swaps_the_halves() -> void:
	var one := _weapons_of(_fuse(FIRST, SECOND))[0]
	var two := _weapons_of(_fuse(SECOND, FIRST))[0]
	check("порядок не меняет оружие", one.pattern == two.pattern)
	check(
		"меч всегда на стороне лезвия",
		one.halves[0].id == &"sword" and two.halves[0].id == &"sword"
	)


func _third_weapon_reforges() -> void:
	var glaive := _fuse(FIRST, SECOND)
	var next := AbilityFusion.combine(glaive, ability_data("oni_club"), FusionPath.default())
	var weapon := _weapons_of(next)[0]
	check("третье оружие перековывает снова", weapon.pattern.id == &"pillar")
	check("и остаётся одним", _weapons_of(next).size() == 1 and next.deliveries.size() == 1)
	check("сила растёт", next.damage * weapon.power > glaive.damage * 0.5)
	var winged := AbilityFusion.combine(glaive, ability_data("night_wings"), FusionPath.default())
	check("облик оружия не отнимает", _weapons_of(winged)[0].pattern.id == &"glaive")


func _held_in_one_hand() -> void:
	await reset_stage(PLACE)
	_cast(_fuse(FIRST, SECOND))
	await wait(0.3)
	var weapon := player.melee.weapon
	check("левая рука пуста", weapon.offhand == null)
	check("на оружии видны обе силы", weapon.halves.size() == 2)
	player.melee.drop()


func _double_blade_cuts_twice() -> void:
	await reset_stage(PLACE)
	var foe := _statue(front(2.0))
	_cast(_fuse(FIRST, "spirit_armor"))
	await wait(0.2)
	var cuts := [0]
	var count := func(_swing: SwingData) -> void: cuts[0] += 1
	player.melee.landed.connect(count)
	player.melee.attack()
	await wait(0.4)
	player.melee.landed.disconnect(count)
	check("двойное оружие режет дважды за взмах", cuts[0] == 2)
	check("враг ранен", foe.health.current < foe.health.maximum)
	_sweep()


## Каждый приём сам по себе достаёт врага и не остаётся на улице навсегда.
func _every_technique_hurts() -> void:
	var fusion := _fuse(FIRST, SECOND)
	for pattern in WeaponPattern.all():
		await reset_stage(PLACE)
		var foe := _statue(front(4.0))
		var context := CastContext.new(player, AbilityInstance.new(fusion))
		player.melee.equip(pattern.weapon, 9.0, context)
		pattern.technique.cast(context)
		var is_hurt := func() -> bool: return foe.health.current < foe.health.maximum
		check("«%s» ранит приёмом" % pattern.noun, await wait_until(is_hurt, 2.0))
		var is_over := func() -> bool:
			return tree.current_scene.find_children("*", "Technique", true, false).is_empty()
		check("«%s» возвращается" % pattern.noun, await wait_until(is_over, 4.0))
		_sweep()


func _technique_and_guest_take_turns() -> void:
	var fusion := AbilityFusion.combine(
		_fuse(FIRST, SECOND), ability_data("fire"), FusionPath.default()
	)
	var weapon := _weapons_of(fusion)[0]
	check("в оружии и свой приём, и чужая сила", weapon.releases().size() == 2)
	await reset_stage(PLACE)
	_cast(fusion)
	await wait(0.1)
	player.channels.release()
	var thrown := tree.current_scene.find_children("*", "Technique", true, false).size()
	player.channels.release()
	var again := tree.current_scene.find_children("*", "Technique", true, false).size()
	check("они вырываются по очереди", thrown == 1 and again == 1)
	_sweep()


func _beast_uses_the_technique() -> void:
	await reset_stage(PLACE)
	var fusion := AbilityFusion.combine(
		ability_data("toad_call"), _fuse(FIRST, SECOND), FusionPath.default()
	)
	var cargo: AbilityDelivery = fusion.deliveries[0].payload[0]
	check("зверь перенимает приём оружия", cargo is WorkDelivery)
	var context := CastContext.new(player, AbilityInstance.new(fusion))
	var foe := _statue(front(6.0))
	cargo.cast(context.voiced(cargo, front(2.0) + Vector3.UP, foe.global_position))
	var is_hurt := func() -> bool: return foe.health.current < foe.health.maximum
	check("и бьёт им без вампира", await wait_until(is_hurt, 2.0))
	_sweep()


func _forged_leaves_memory() -> void:
	var fusion := _fuse(FIRST, SECOND)
	var held: WeaponData = _weapons_of(fusion)[0]._held()
	var ghosts: Array[WeakRef] = [weakref(fusion), weakref(held)]
	fusion = null
	held = null
	var left := ghosts.filter(func(ghost: WeakRef) -> bool: return ghost.get_ref() != null)
	check("выкованное оружие уходит из памяти", left.is_empty())


func _weapons_of(ability: AbilityData) -> Array[WeaponDelivery]:
	var found: Array[WeaponDelivery] = []
	for delivery in ability.deliveries:
		if delivery is WeaponDelivery:
			found.append(delivery)
	return found


func _fuse(first: String, second: String) -> AbilityData:
	return AbilityFusion.combine(ability_data(first), ability_data(second), FusionPath.default())


func _cast(ability: AbilityData) -> void:
	player.caster.cast(AbilityInstance.new(ability))


func _statue(at: Vector3) -> Enemy:
	var enemy := spawner.spawn(enemy_data("knight"), at)
	enemy.health.setup(1e7)
	enemy.set_physics_process(false)
	return enemy


func _sweep() -> void:
	player.melee.drop()
	player.body.revert()
	clear_enemies()
	for work in tree.current_scene.find_children("*", "Working", true, false):
		work.queue_free()
