extends LocationSuite
## Преисподняя.


func location() -> LocationData:
	return load("res://world/locations/hell.tres")


func views() -> Dictionary[String, Array]:
	return {
		"hell_start": [Vector3(0, 0, 14), Vector3(0, 6, -30)],
		"hell_citadel": [Vector3(0, 0, -120), Vector3(0, 16, -144)],
		"hell_sea": [block_center("X") + Vector3(0, 0, 32), block_center("X") + Vector3.UP * 6],
		"hell_giant": [block_center("D") + Vector3(0, 0, 34), block_center("D") + Vector3.UP * 8],
		"hell_vents": [block_center("G") + Vector3(0, 0, 16), block_center("G") + Vector3.UP * 2],
	}


func run() -> void:
	await super()
	heal_player()
	player.global_position = block_center("L") + Vector3(2.4, 0.3, -2.4)
	check("лава обжигает", await wait_until(is_player_hurt, 3.0))
	await _check_geyser()


## Гейзер ошпаривает врага и подбрасывает вампира.
func _check_geyser() -> void:
	var geyser: Geyser = features(Geyser)[0]
	var victim := spawner.spawn(enemy_data("brute"), geyser.global_position + Vector3.UP * 0.1)
	put_player(geyser.global_position + Vector3(1.2, 0.2, 0))
	await wait(0.1)
	var before := victim.health.share()
	geyser.erupt()
	await wait(0.4)
	var height := player.global_position.y - geyser.global_position.y
	check("гейзер подбрасывает вампира на %.1f м" % height, height > 3.0)
	check("гейзер ранит врага", victim.health.share() < before - 0.2)
	clear_enemies()
