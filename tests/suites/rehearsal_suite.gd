extends TestSuite
## Репетиция эффектов: играет один раз, ничего не засчитывает и открывает чистый забег.


func run() -> void:
	var blood := Profile.blood
	check("сначала репетиция нужна", Rehearsal.is_needed(place("city")))
	Router.enter(place("city"))
	check("на репетиции эффекты молчат", Sound.hushed)
	var stage: Rehearsal = tree.root.get_child(-1)
	Router.enter(place("snow"))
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
	check("материалы остались в памяти", Rehearsal._wardrobe.size() > 150)
	await wait(1.0)
	check("занавес ушёл", not is_instance_valid(stage))
	check("время идёт как обычно", is_equal_approx(Engine.time_scale, 1.0))
	Router.enter(place("city"))
	await wait(0.6)
	bind_scene()
	check("дальше забег открывается сразу", not Sound.hushed and session.kills == 0)
