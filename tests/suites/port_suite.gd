extends LocationSuite
## Порт Утопленников.


func location() -> LocationData:
	return place("port")


func views() -> Dictionary[String, Array]:
	var ship := block_center("S")
	var dock := block_center("K")
	return {
		"port_start": [Vector3(0, 0, 8), Vector3(0, 6, -20)],
		"port_ship": [ship + Vector3(14, 0, 28), ship + Vector3(0, 9, 0)],
		"port_deck": [ship + Vector3(8, 5.2, 0), ship + Vector3(-12, 9, 0)],
		"port_kraken": [dock + Vector3(6, 0, 27), dock + Vector3(0, 5, 0)],
		"port_light": [block_center("L") + Vector3(16, 0, 18), block_center("L") + Vector3.UP * 16],
	}


func run() -> void:
	await super()
	await _board_ship()
	await _check_tentacle()


## По сходням можно взойти на палубу.
func _board_ship() -> void:
	var ship := block_center("S")
	put_player(ship + Vector3(-6, 0.2, 21))
	await wait(0.2)
	Input.action_press(&"move_forward")
	var is_aboard := func() -> bool: return player.global_position.y > 4.6
	check("на палубу можно взойти", await wait_until(is_aboard, 6.0))
	Input.action_release(&"move_forward")


## Щупальце ранит и вампира, и врага там, куда целилось.
func _check_tentacle() -> void:
	var tentacle: Tentacle = features(Tentacle)[0]
	var target := block_center("K") + Vector3(0, 0.1, 27)
	var victim := spawner.spawn(enemy_data("brute"), target)
	put_player(target + Vector3(1.4, 0.1, 0))
	heal_player()
	await wait(0.1)
	tentacle.aim(target)
	var hurt := func() -> bool: return is_player_hurt() and victim.health.share() < 0.9
	check("щупальце бьёт всех в круге", await wait_until(hurt, 2.5))
	clear_enemies()
