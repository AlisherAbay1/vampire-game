extends TestSuite
## Передвижение, пауза и навигация.


func run() -> void:
	check("герой стоит на земле", player.is_on_floor())
	check("навигация построена", city.navigation_mesh.get_polygon_count() > 0)
	await shot("1_start")

	var start := player.global_position
	Input.action_press(&"move_back")
	await wait(0.5)
	Input.action_release(&"move_back")
	check("герой ходит", player.global_position.distance_to(start) > 1.5)

	await press(KEY_ESCAPE)
	check("Esc ставит на паузу", tree.paused)
	await press(KEY_ESCAPE)
	check("Esc снимает паузу", not tree.paused)
