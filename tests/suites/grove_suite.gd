extends LocationSuite
## Чаща Шёпотов.


func location() -> LocationData:
	return place("grove")


func views() -> Dictionary[String, Array]:
	var tree_at := block_center("T")
	var swamp := block_center("W")
	return {
		"grove_start": [Vector3(0, 0, 6), Vector3(0, 6, -20)],
		"grove_tree": [tree_at + Vector3(0, 0, 34), tree_at + Vector3.UP * 20],
		"grove_mushrooms":
		[block_center("M") + Vector3(0, 0, 18), block_center("M") + Vector3.UP * 6],
		"grove_swamp": [swamp + Vector3(0, 0.2, 24), swamp + Vector3.UP * 4],
		"grove_hut": [block_center("H") + Vector3(4, 0, 18), block_center("H") + Vector3.UP * 7],
	}


func run() -> void:
	await super()
	await _bounce()
	await _pass_through_tree()
	await _climb_toad()


func _bounce() -> void:
	for board: Springboard in features(Springboard).slice(0, 4):
		put_player(board.global_position + Vector3.UP * 1.5)
		var top := board.global_position.y + 5.0
		var is_high := func() -> bool: return player.global_position.y > top
		check("гриб подбрасывает", await wait_until(is_high, 3.0))


## Сквозь дупло древа можно пробежать с юга на север.
func _pass_through_tree() -> void:
	var tree_at := block_center("T")
	put_player(tree_at + Vector3(0, 0.2, 15))
	await wait(0.2)
	Input.action_press(&"move_forward")
	var is_through := func() -> bool: return player.global_position.z < tree_at.z - 12.0
	check("сквозь древо можно пройти", await wait_until(is_through, 8.0))
	Input.action_release(&"move_forward")


## По спине каменной жабы можно подняться к источнику.
func _climb_toad() -> void:
	var swamp := block_center("W")
	put_player(swamp + Vector3(2.7, 0.2, -12.4), PI - 0.12)
	await wait(0.2)
	Input.action_press(&"move_forward")
	var is_up := func() -> bool: return player.global_position.y > 5.6
	check("на жабу можно взойти", await wait_until(is_up, 8.0))
	Input.action_release(&"move_forward")
