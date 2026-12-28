extends LocationSuite
## Кукурузное графство.


func location() -> LocationData:
	return place("farm")


func views() -> Dictionary[String, Array]:
	var fair := block_center("R")
	return {
		"farm_start": [Vector3(0, 0, 10), Vector3(0, 5, -20)],
		"farm_maze": [block_center("X") + Vector3(0, 0, 38), block_center("X") + Vector3.UP * 5],
		"farm_fair": [fair + Vector3(4, 0, 38), fair + Vector3(0, 12, -14)],
		"farm_barn": [block_center("B") + Vector3(-3, 0, 17), block_center("B") + Vector3.UP * 4],
	}


func run() -> void:
	await super()
	await _bounce()
	_check_maze()


## Тыква-великан подбрасывает упавшего на неё выше, чем он прыгнет сам.
func _bounce() -> void:
	var board: Springboard = features(Springboard)[0]
	put_player(board.global_position + Vector3.UP * 1.5)
	var top := board.global_position.y + 5.0
	var is_high := func() -> bool: return player.global_position.y > top
	check("тыква подбрасывает", await wait_until(is_high, 3.0))


## Из ворот лабиринта до середины можно дойти.
func _check_maze() -> void:
	var maze := block_center("X")
	for map: RID in [city.get_navigation_map(), city.navigation.big_map]:
		var gate := maze + Vector3(0, 0.1, 31)
		var path := NavigationServer3D.map_get_path(map, gate, maze + Vector3(0, 0.1, 5.2), true)
		var is_there := not path.is_empty() and path[-1].distance_to(maze) < 7.0
		check("у лабиринта есть решение", is_there)
