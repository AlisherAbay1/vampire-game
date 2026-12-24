extends LocationSuite
## Деревня Белой Луны.


func run() -> void:
	await super()
	await _climb_castle()


func _climb_castle() -> void:
	player.global_position = Vector3(0, 0.2, -90)
	player.rotation.y = 0.0
	player.velocity = Vector3.ZERO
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
		"snow_castle": [Vector3(-10, 0, -78), Vector3(0, 16, -108)],
		"snow_pagoda": [Vector3(-54, 0, -56), Vector3(-72, 10, -72)],
		"snow_market": [Vector3(0, 0, -19), Vector3(0, 3, -40)],
		"snow_bamboo": [Vector3(-36, 0, 18), Vector3(-36, 4, -8)],
		"snow_village": [Vector3(18, 0, 54), Vector3(40, 5, 76)],
	}
