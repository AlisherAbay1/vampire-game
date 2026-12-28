extends TestSuite
## Репетиция эффектов: играет один раз, ничего не засчитывает и открывает чистый забег.


func run() -> void:
	var blood := Profile.blood
	check("сначала репетиция нужна", Rehearsal.is_needed(place("city")))
	Rehearsal.enter(tree, place("city"))
	check("на репетиции эффекты молчат", Sound.hushed)
	var stage: Rehearsal = tree.root.get_child(-1)
	Rehearsal.enter(tree, place("snow"))
	check("второе нажатие не начинает вторую", tree.root.get_child(-1) == stage)
	await stage.finished
	bind_scene()
	check("второй раз она не нужна", not Rehearsal.is_needed(place("city")))
	check("в другом месте свои боссы, их ещё надо показать", Rehearsal.is_needed(place("snow")))
	check("звук вернулся", not Sound.hushed)
	check("забег начинается с нуля", session.kills == 0 and session.blood == 0)
	check("репетиция не приносит кровь", Profile.blood == blood)
	check("вампир цел и смертен", player.health.maximum < 1000.0 and not is_player_hurt())
	check("новые силы не остались", player.abilities.owned.is_empty())
	check("чужих тварей на улице нет", tree.get_nodes_in_group(&"thralls").is_empty())
	check(
		"эффекты убраны",
		tree.current_scene.find_children("*", "Projectile", true, false).is_empty()
	)
	check("из каждого вида материалов остался один", Wardrobe.size() > 10 and Wardrobe.size() < 150)
	await wait(1.0)
	check("занавес ушёл", not is_instance_valid(stage))
	check("время идёт как обычно", is_equal_approx(Engine.time_scale, 1.0))
	await _nothing_new_in_battle()
	Rehearsal.enter(tree, place("city"))
	await wait(0.6)
	bind_scene()
	check("дальше забег открывается сразу", not Sound.hushed and session.kills == 0)
	await _can_be_cut_short()


## Всё, во что одеты эффекты в бою, видеокарта уже видела на репетиции.
func _nothing_new_in_battle() -> void:
	var strangers: Array[String] = []
	var inspect := func(node: Node) -> void:
		if node is GeometryInstance3D:
			for material in Wardrobe.materials(node):
				if not Wardrobe.knows(material):
					strangers.append(node.name)
	tree.node_added.connect(inspect)
	for id: String in ["fire", "corn_bomb", "tornado", "frost", "toad_call", "bone_spears"]:
		player.caster.cast(AbilityInstance.new(ability_data(id)))
		await wait(0.4)
	tree.node_added.disconnect(inspect)
	check("в бою нет незнакомых материалов: %s" % [strangers.slice(0, 3)], strangers.is_empty())


## Esc сворачивает репетицию, и забег начинается как обычно.
func _can_be_cut_short() -> void:
	Rehearsal.enter(tree, place("snow"))
	await wait(0.2)
	await press(KEY_ESCAPE)
	var is_over := func() -> bool: return not Sound.hushed
	check("Esc сворачивает репетицию", await wait_until(is_over, 1.0))
	bind_scene()
	check("и забег идёт", not tree.paused and Router.location == place("snow"))
	check("второй раз её не навязывают", not Rehearsal.is_needed(place("snow")))
	await wait(1.0)
