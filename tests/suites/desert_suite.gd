extends LocationSuite
## Пески Мёртвого Царя.


func location() -> LocationData:
	return place("desert")


func views() -> Dictionary[String, Array]:
	var pyramid := block_center("P")
	return {
		"desert_start": [Vector3(0, 0, 12), Vector3(0, 8, -40)],
		"desert_pyramid": [pyramid + Vector3(0, 0, 66), pyramid + Vector3.UP * 14],
		"desert_tomb": [pyramid + Vector3(0, 0.2, 9), pyramid + Vector3(0, 2, -4)],
		"desert_oasis": [block_center("O") + Vector3(0, 0, 32), block_center("O") + Vector3.UP * 2],
	}


func run() -> void:
	await super()
	await _enter_tomb()


## В пирамиду входят снаружи ногами, гробница лежит в самой середине.
func _enter_tomb() -> void:
	var pyramid := block_center("P")
	put_player(pyramid + Vector3(0, 0.2, 50))
	await wait(0.2)
	Input.action_press(&"move_forward")
	var is_inside := func() -> bool: return player.global_position.z < pyramid.z + 9.0
	check("в гробницу можно войти", await wait_until(is_inside, 12.0))
	Input.action_release(&"move_forward")
