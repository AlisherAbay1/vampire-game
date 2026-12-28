extends TestSuite
## Превращения тела, призванные звери и то, как слияния соединяют две силы.

const FORMS: Array[String] = [
	"titan_growth",
	"six_arms",
	"granite_skin",
	"werewolf",
	"night_wings",
	"crumb",
	"rubber_arms",
]


func run() -> void:
	make_player_immortal()
	await _forms_come_and_go()
	await _forms_mix()
	await _skins_protect()
	await _wings_lift()
	await _extra_arms_strike()
	await _rubber_reaches()
	await _servants_fight()
	await _servants_keep_both_halves()
	await _weapons_keep_both_halves()
	await _carriers_release()
	_order_matters()
	_vessels_survive()


func _forms_come_and_go() -> void:
	for id in FORMS:
		var damage := player.buffs.damage_scale()
		_cast(ability_data(id))
		await wait(0.7)
		var form: BodyForm = ability_data(id).deliveries[0].form
		check("%s: тело изменилось" % id, player.body.has_form(form.id))
		var eyes := player.head.position.y
		if form.height != 1.0:
			check("%s: другой рост" % id, absf(eyes - PlayerHead.EYES * form.height) < 0.4)
		var stronger := is_equal_approx(player.buffs.damage_scale(), damage * form.damage)
		check("%s: урон облика" % id, stronger)
		player.body.revert()
		var weaker := is_equal_approx(player.buffs.damage_scale(), damage)
		check("%s: сила ушла вместе с обликом" % id, weaker)
		await wait(0.8)
		check("%s: всё проходит" % id, player.body.forms().is_empty() and _is_usual())


func _is_usual() -> bool:
	var tall := absf(player.head.position.y - PlayerHead.EYES) < 0.1
	return tall and player.melee.weapon == player.melee.claws


func _forms_mix() -> void:
	var both := _fuse("titan_growth", "six_arms")
	_cast(both)
	await wait(0.3)
	check("великан может быть шестируким", player.body.forms().size() == 2)
	check("и руки остаются при нём", player.body.extra_pairs() == 2)
	player.body.revert()


func _skins_protect() -> void:
	var before := player.health.current
	player.take_hit(Hit.new(100.0))
	var usual := before - player.health.current
	_cast(ability_data("granite_skin"))
	await wait(0.1)
	before = player.health.current
	player.take_hit(Hit.new(100.0))
	check("камень держит удар", before - player.health.current < usual * 0.3)
	player.body.revert()
	heal_player()


func _wings_lift() -> void:
	await reset_stage(Vector3(0, 0.1, 6))
	_cast(ability_data("night_wings"))
	await wait(0.1)
	Input.action_press(&"jump")
	await wait(1.6)
	var top := player.global_position.y
	Input.action_release(&"jump")
	check("крылья поднимают выше прыжка", top > 5.0)
	await wait(0.6)
	check("и опускают плавно", player.velocity.y > -6.0)
	player.body.revert()
	await wait(1.5)


func _extra_arms_strike() -> void:
	var usual := await _claw_damage()
	_cast(ability_data("six_arms"))
	await wait(0.1)
	var many := await _claw_damage()
	check("лишние руки бьют следом", many > usual * 1.7)
	player.body.revert()


func _claw_damage() -> float:
	await reset_stage(Vector3(0, 0.1, 6))
	var enemy := _dummy(2.0)
	await wait(0.6)
	var before := enemy.health.current
	player.melee.attack()
	await wait(0.5)
	clear_enemies()
	return before - enemy.health.current


func _rubber_reaches() -> void:
	await reset_stage(Vector3(0, 0.1, 6))
	_cast(ability_data("rubber_arms"))
	var enemy := _dummy(10.0)
	await wait(0.2)
	var before := enemy.health.current
	player.melee.attack()
	await wait(0.4)
	check("резиновый кулак достаёт издалека", enemy.health.current < before)
	player.body.revert()
	clear_enemies()


func _servants_fight() -> void:
	for id: String in ["snake", "monkey", "monkey_cub", "toad"]:
		await reset_stage(Vector3(0, 0.1, 6))
		var form: EnemyData = load("res://actors/enemies/servants/%s.tres" % id)
		var servant := player.necromancer.serve(form, front(5.0), 60.0, 1.0)
		var foe := _dummy(12.0)
		var hurt := func() -> bool: return foe.health.current < foe.health.maximum
		check("%s бьёт врага" % form.title, await wait_until(hurt, 10.0))
		check("%s стоит на своей стороне" % form.title, servant in Targeting.thralls(tree))
		clear_enemies()


## Жаба со льдом остаётся жабой, но ледяной, и замораживает.
func _servants_keep_both_halves() -> void:
	for beast: String in ["toad_call", "snake_call", "monkey_call"]:
		for other: String in ["frost", "ice_lances", "blizzard", "fire", "lightning", "tornado"]:
			var title := "%s и %s" % [beast, other]
			for data: AbilityData in [_fuse(beast, other), _fuse(other, beast)]:
				check("%s: зверь в названии" % title, data.noun == ability_data(beast).noun)
			await reset_stage(Vector3(0, 0.1, 6))
			_cast(_fuse(other, beast))
			await wait(0.2)
			var thralls := Targeting.thralls(tree)
			var servant: Enemy = thralls[0] if not thralls.is_empty() else null
			check("%s: зверь пришёл" % title, servant != null)
			var kind := Matter.of(ability_data(other))
			check("%s: в нём чужая природа" % title, servant and servant.data.matter() == kind)
			check(
				"%s: у него новый приём" % title,
				servant.data.attacks.size() > ability_data(beast).deliveries[0].form.attacks.size()
			)
			clear_enemies()
	var foe := _dummy(9.0)
	var icy := InfusedForm.of(
		load("res://actors/enemies/servants/toad.tres"), [ability_data("frost")]
	)
	player.necromancer.serve(icy, front(4.0), 60.0, 1.0)
	var frozen := func() -> bool: return foe.status.has(StatusEffect.Kind.FREEZE)
	check("ледяная жаба замораживает", await wait_until(frozen, 8.0))
	clear_enemies()


func _weapons_keep_both_halves() -> void:
	await reset_stage(Vector3(0, 0.1, 6))
	var pair := _fuse("sword", "black_blade")
	_cast(_fuse("sword", "reaper_scythe"))
	await wait(0.1)
	check("два оружия ложатся в две руки", player.melee.weapon.offhand != null)
	check("особые клинки остаются особыми", pair.id == &"eclipse_blade")
	player.melee.drop()
	_cast(_fuse("frost", "sword"))
	await wait(0.4)
	check("клинок пропитан льдом", not player.melee.weapon.essences.is_empty())
	var bursts := [0]
	player.melee.finished.connect(func() -> void: bursts[0] += 1)
	for i in player.melee.weapon.combo.size():
		player.melee.attack()
		await wait(0.42)
	check("серия закончилась один раз", bursts[0] == 1)
	player.melee.drop()


## Огненный шар несёт стену, и она вырастает там, куда он попал.
func _carriers_release() -> void:
	await reset_stage(Vector3(0, 0.1, 6))
	var data := _fuse("fire", "ice_fortress")
	check("шар несёт крепость внутри", not data.deliveries[0].payload.is_empty())
	var enemy := _dummy(14.0)
	_cast(data)
	var built := func() -> bool:
		return player.get_parent().get_children().any(
			func(node: Node) -> bool:
				return (
					node is Structure
					and node.global_position.distance_to(enemy.global_position) < 12.0
				)
		)
	check("крепость встаёт вокруг врага", await wait_until(built, 3.0))
	await reset_stage(Vector3(0, 0.1, 6))
	clear_enemies()
	_cast(_fuse("dash", "ice_age"))
	var foe := _dummy(9.0)
	var frozen := func() -> bool: return foe.status.has(StatusEffect.Kind.FREEZE)
	check("рывок оставляет лёд там, где кончился", await wait_until(frozen, 2.0))
	clear_enemies()


func _order_matters() -> void:
	var one := _fuse("fire", "ice_lances")
	var two := _fuse("ice_lances", "fire")
	check("порядок слияния важен", one.id != two.id and one.noun != two.noun)


## Сколько ни сливай, существо, оружие и облик не пропадают.
func _vessels_survive() -> void:
	var data := ability_data("toad_call")
	for other: String in ["meteor", "ice_age", "tornado", "spirit_wave", "petals", "gravity"]:
		data = AbilityFusion.combine(ability_data(other), data, FusionPath.default())
	data = AbilityFusion.combine(data, ability_data("sword"), FusionPath.default())
	var kinds := data.deliveries.map(
		func(part: AbilityDelivery) -> Script: return part.get_script()
	)
	check("жаба пережила семь слияний", AllyDelivery in kinds)
	check("и меч на месте", WeaponDelivery in kinds)
	check("предел стратегий соблюдён", data.deliveries.size() <= AbilityFusion.MAX_DELIVERIES)


func _fuse(first: String, second: String) -> AbilityData:
	return AbilityFusion.combine(ability_data(first), ability_data(second), FusionPath.default())


func _cast(data: AbilityData) -> void:
	player.abilities.loadout.fill(&"")
	player.abilities.owned.clear()
	player.abilities.learn(data)
	player.abilities.select_id(data.id)
	player.caster.cast_selected()


func _dummy(distance: float) -> Enemy:
	var enemy := spawner.spawn(enemy_data("golem"), front(distance))
	enemy.health.setup(500000.0)
	enemy.attack_cooldown = 99.0
	return enemy
