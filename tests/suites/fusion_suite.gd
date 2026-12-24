extends TestSuite
## Слияние способностей и гримуар.


func run() -> void:
	make_player_immortal()
	_rules()
	_limits()
	_variety()
	await _every_reaction_works()
	await _fusions_of_fusions()
	await _legends()
	await _ordinary()
	await _grimoire()


func _rules() -> void:
	var book := player.abilities
	master(["fire", "frost", "slam"])
	var fire := book.owned[&"fire"]
	fire.level -= 1
	check("незрелые способности не сливаются", book.fuse(&"fire", &"frost") == null)
	check("но видно, что из них выйдет", book.preview_fusion(&"fire", &"frost") != null)
	fire.train(100.0)
	check("дорастает до слияния от применения", book.can_fuse(&"fire", &"frost"))
	var fused := book.fuse(&"fire", &"frost")
	check("исходные способности исчезают", not book.knows(&"fire") and not book.knows(&"frost"))
	check("слияние сохраняет уровень", fused.level == AbilityData.LEVELS_PER_RANK)
	check("и может расти дальше", not fused.is_mature())
	check("слияние выбрано и лежит в ячейке", book.current() == fused)
	var both := ability_data("fire").damage + ability_data("frost").damage
	check("слияние сильнее каждой части", fused.data.damage > both * 0.6)
	check("слияние перезаряжается быстрее", fused.data.cooldown < ability_data("frost").cooldown)
	check("слияние берёт обе стратегии и реакцию", fused.data.deliveries.size() == 3)
	check("слияние берёт эффекты", not fused.data.statuses.is_empty())
	check("само с собой не сливается", not book.can_fuse(fused.data.id, fused.data.id))
	book.learn(ability_data("fire"))
	book.fuse(fused.data.id, &"fire")
	var fed := book.current().level == AbilityData.LEVELS_PER_RANK + 1
	check("своя часть кормит слияние на любом уровне", fed and book.owned.size() == 2)


## Усиления и кража жизни не растут без края, а новая сила не теряется.
func _limits() -> void:
	var book := player.abilities
	var buff := BuffDelivery.new()
	for i in 20:
		buff.absorb(BuffDelivery.new())
	check(
		"слитые усиления знают меру",
		buff.speed <= BuffDelivery.MAX_SPEED and buff.damage <= BuffDelivery.MAX_DAMAGE
	)
	master(["fire", "frost", "slam", "petals"])
	for path in FusionPath.all():
		var thirsty := ability_data("fire").duplicate()
		thirsty.life_steal = 0.9
		var data := AbilityFusion.combine(thirsty, ability_data("frost"), path)
		if data.life_steal > AbilityFusion.MAX_LIFE_STEAL:
			check("%s: кража жизни знает меру" % path.title, false)
	# Обе части не в ячейках, а сами ячейки заняты.
	book.loadout.fill(&"slam")
	book.select(2)
	var fused := book.fuse(&"fire", &"frost")
	check("слияние запасных сил попадает в руки", book.loadout[2] == fused.data.id)


## У каждой пары стихий своя реакция, у каждого пути свой результат.
func _variety() -> void:
	for first: AbilityData.Element in AbilityData.Element.values():
		for second: AbilityData.Element in AbilityData.Element.values():
			if first < second and FusionReaction.between(first, second) == null:
				check("реакция %d и %d есть" % [first, second], false)
	check("реакций на все пары стихий", FusionReaction.all().size() == 45)
	master(["fire", "tornado"])
	var results := {}
	for path in FusionPath.all():
		var data := player.abilities.preview_fusion(&"fire", &"tornado", path).data
		results[[data.damage, data.cooldown, data.life_steal]] = data.id
	check("пути дают разные способности", results.size() == FusionPath.all().size())
	var wanted: FusionPath = FusionPath.all()[-1]
	master(["attraction", "repulsion"])
	var legend := player.abilities.fuse(&"attraction", &"repulsion", wanted)
	check("путь меняет и легенду", legend.data.life_steal > 0.0)


func _every_reaction_works() -> void:
	for reaction in FusionReaction.all():
		var data := AbilityData.new()
		data.id = &"reaction"
		data.title = reaction.title
		data.damage = 200.0
		data.statuses = reaction.statuses
		data.deliveries = [reaction.delivery]
		player.abilities.loadout.fill(&"")
		player.abilities.owned.clear()
		player.abilities.learn(data)
		await _hurts("Реакция «%s»" % reaction.title, "")


## Слитое сливается дальше, и ранг растёт.
func _fusions_of_fusions() -> void:
	master(["fire", "frost", "gravity", "petals"])
	var book := player.abilities
	var first := book.fuse(&"fire", &"frost").data
	var second := book.fuse(&"gravity", &"petals").data
	check("слияниям тоже нужно дорасти", not book.can_fuse(first.id, second.id))
	_grow_all()
	var merged := book.fuse(first.id, second.id).data
	check("слияния сливаются между собой", book.owned.size() == 1 and merged.rank > first.rank)
	check("в нём есть все четыре силы", merged.all_parts().size() == 4)
	check("оно сильнее обоих", merged.damage > maxf(first.damage, second.damage))
	await _hurts(merged.title, "7_merged")
	book.learn(ability_data("sword"))
	book.learn(ability_data("lightning"))
	_grow_all()
	var with_sword := book.fuse(merged.id, &"sword").data
	_grow_all()
	var last := book.fuse(with_sword.id, &"lightning").data
	check("ударов не больше предела", last.deliveries.size() <= AbilityFusion.MAX_DELIVERIES)


func _grow_all() -> void:
	for ability: AbilityInstance in player.abilities.owned.values():
		ability.level = ability.data.level_cap()


func _legends() -> void:
	for recipe in AbilityFusion.recipes():
		master([recipe.first, recipe.second])
		player.abilities.fuse(recipe.second, recipe.first)
		var title := recipe.result.title
		check("%s: рецепт работает" % title, player.abilities.knows(recipe.result.id))
		await _hurts(title, "7_legend_%s" % recipe.result.id)


## Несколько пар с разными стратегиями, включая два оружия и два рывка.
func _ordinary() -> void:
	for pair: Array in [
		["sword", "reaper_scythe"],
		["dash", "thousand_birds"],
		["spirit_wave", "blade_shrine"],
		["shadow_army", "blood_rush"],
		["petals", "gravity"],
	]:
		master(pair)
		var fused := player.abilities.fuse(pair[0], pair[1])
		await _hurts(fused.data.title, "")


func _hurts(title: String, picture: String) -> void:
	await reset_stage(Vector3(18, 0.1, 30))
	var enemy := spawner.spawn(enemy_data("golem"), front(5.0))
	enemy.health.setup(50000.0)
	await wait(0.1)
	player.caster.cast_selected()
	if not player.melee.weapon.is_claws():
		await wait(0.3)
		enemy.global_position = front(3.0)
		player.melee.attack()
	await wait(0.3)
	if picture:
		await shot(picture)
	var hurt := func() -> bool: return enemy.health.current < enemy.health.maximum - 1.0
	check("%s: наносит урон" % title, await wait_until(hurt, 4.0))
	await wait(1.0)
	player.melee.drop()
	clear_enemies()


func _grimoire() -> void:
	master(["fire", "attraction", "repulsion", "moon_fang", "petals", "ice_age", "shadow_army"])
	player.abilities.learn(ability_data("time_stop"))
	player.abilities.owned[&"fire"].level = 6
	await press(KEY_TAB)
	var book: Grimoire = tree.current_scene.get_node("Menu/Grimoire")
	check("Tab открывает гримуар и ставит паузу", book.visible and tree.paused)
	book.choose(&"time_stop")
	(book.get_node("%Slots").get_child(0) as Button).pressed.emit()
	check("способность встаёт в ячейку", player.abilities.loadout[0] == &"time_stop")
	var offer: Button = book.get_node("%Offer")
	var fuse: Button = book.get_node("%Fuse")
	book.choose(&"attraction")
	offer.pressed.emit()
	check("одной способности для слияния мало", fuse.disabled)
	book.choose(&"repulsion")
	offer.pressed.emit()
	await wait(0.1)
	await shot("8_grimoire")
	check("пара готова к слиянию", not fuse.disabled)
	var ability := player.abilities.owned[&"repulsion"]
	ability.level = 7
	book.choose(&"fire")
	check("незрелую пару слить нельзя", fuse.disabled and "7" in fuse.text)
	ability.level = ability.data.level_cap()
	book.choose(&"fire")
	fuse.pressed.emit()
	check("гримуар сливает способности", player.abilities.knows(&"hollow_purple"))
	await wait(0.1)
	await shot("8_grimoire_sections")
	check("слитые и обычные в разных разделах", book.get_node("%Cards").get_child_count() == 4)
	(book.get_node("%Filters").get_child(AbilityShelf.Filter.FUSED) as Button).pressed.emit()
	await wait(0.1)
	var grid := book.get_node("%Cards").get_child(1)
	check("вкладка показывает только слитые", grid.get_child_count() == 1)
	await press(KEY_TAB)
	check("Tab возвращает в бой", not book.visible and not tree.paused)
