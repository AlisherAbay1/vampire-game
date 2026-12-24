extends TestSuite
## Слияние способностей и гримуар.


func run() -> void:
	make_player_immortal()
	_rules()
	await _fusions_of_fusions()
	await _legends()
	await _ordinary()
	await _grimoire()


func _rules() -> void:
	var book := player.abilities
	_know(["fire", "frost", "slam"])
	for i in 4:
		book.learn(ability_data("frost"))
	var fused := book.fuse(&"fire", &"frost")
	check("исходные способности исчезают", not book.knows(&"fire") and not book.knows(&"frost"))
	check("слияние получает лучший уровень", fused.level == 5)
	check("слияние выбрано и лежит в ячейке", book.current() == fused)
	var both := ability_data("fire").damage + ability_data("frost").damage
	check("слияние сильнее каждой части", fused.data.damage > both * 0.6)
	check("слияние перезаряжается быстрее", fused.data.cooldown < ability_data("frost").cooldown)
	check("слияние берёт обе стратегии", fused.data.deliveries.size() == 2)
	check("слияние берёт эффекты", not fused.data.statuses.is_empty())
	check("само с собой не сливается", not book.can_fuse(fused.data.id, fused.data.id))
	book.learn(ability_data("fire"))
	book.fuse(fused.data.id, &"fire")
	check("своя часть кормит слияние", book.current().level == 6 and book.owned.size() == 2)


## Слитое сливается дальше, и ранг растёт.
func _fusions_of_fusions() -> void:
	_know(["fire", "frost", "gravity", "petals"])
	var book := player.abilities
	var first := book.fuse(&"fire", &"frost").data
	var second := book.fuse(&"gravity", &"petals").data
	var merged := book.fuse(first.id, second.id).data
	check("слияния сливаются между собой", book.owned.size() == 1 and merged.rank > first.rank)
	check("в нём есть все четыре силы", merged.all_parts().size() == 4)
	check("оно сильнее обоих", merged.damage > maxf(first.damage, second.damage))
	await _hurts(merged.title, "7_merged")
	book.learn(ability_data("sword"))
	book.learn(ability_data("lightning"))
	var last := book.fuse(book.fuse(merged.id, &"sword").data.id, &"lightning").data
	check("ударов не больше предела", last.deliveries.size() <= AbilityFusion.MAX_DELIVERIES)


func _legends() -> void:
	for recipe in AbilityFusion.recipes():
		_know([recipe.first, recipe.second])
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
		_know(pair)
		var fused := player.abilities.fuse(pair[0], pair[1])
		await _hurts(fused.data.title, "")


func _hurts(title: String, picture: String) -> void:
	# Рывки уносят героя, поэтому каждый раз начинаем с одного места на улице.
	player.global_position = Vector3(18, 0.1, 30)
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
	_know(["fire", "attraction", "repulsion", "moon_fang", "petals", "ice_age", "shadow_army"])
	player.abilities.learn(ability_data("time_stop"))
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
	fuse.pressed.emit()
	check("гримуар сливает способности", player.abilities.knows(&"hollow_purple"))
	await press(KEY_TAB)
	check("Tab возвращает в бой", not book.visible and not tree.paused)


func _know(ids: Array) -> void:
	player.abilities.loadout.fill(&"")
	player.abilities.owned.clear()
	for id: String in ids:
		player.abilities.learn(ability_data(id))
