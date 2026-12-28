extends LocationSuite
## Деревня Белой Луны.


func run() -> void:
	await super()
	await _climb_castle()


func _climb_castle() -> void:
	put_player(block_center("T") + Vector3(0, 0.2, 18))
	await wait(0.2)
	var foot := player.global_position.y
	Input.action_press(&"move_forward")
	await wait(2.5)
	Input.action_release(&"move_forward")
	var climbed := player.global_position.y - foot
	check("по лестнице замка можно взойти: %.1f м" % climbed, climbed > 1.0)
	await shot("0_snow_stairs")


func location() -> LocationData:
	return load("res://world/locations/snow.tres")


func views() -> Dictionary[String, Array]:
	return {
		"snow_start": [Vector3(0, 0, 12), Vector3(0, 6, -30)],
		"snow_castle": [Vector3(-10, 0, -114), Vector3(0, 16, -144)],
		"snow_dragon": [block_center("D") + Vector3(0, 0, 30), block_center("D") + Vector3.UP * 4],
		"snow_hill": [block_center("H") + Vector3(0, 0, 34), block_center("H") + Vector3.UP * 8],
		"snow_onsen": [block_center("O") + Vector3(0, 0, 16), block_center("O") + Vector3.UP * 2],
		"snow_daruma": [block_center("U") + Vector3(0, 0, 16), block_center("U") + Vector3.UP * 4],
	}
