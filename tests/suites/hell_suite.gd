extends LocationSuite
## Преисподняя.


func location() -> LocationData:
	return load("res://world/locations/hell.tres")


func views() -> Dictionary[String, Array]:
	return {
		"hell_start": [Vector3(0, 0, 14), Vector3(0, 6, -30)],
		"hell_citadel": [Vector3(0, 0, -84), Vector3(0, 16, -108)],
		"hell_lava": [Vector3(6, 3, -20), Vector3(0, 0, -36)],
		"hell_bones": [Vector3(-36, 0, -54), Vector3(-72, 2, -70)],
		"hell_forge": [Vector3(-72, 0, 18), Vector3(-72, 4, 0)],
		"hell_ruins": [Vector3(20, 0, 14), Vector3(36, 4, 0)],
	}


func run() -> void:
	await super()
	heal_player()
	player.global_position = Vector3(2.4, 0.3, -38.4)
	check("лава обжигает", await wait_until(is_player_hurt, 3.0))
