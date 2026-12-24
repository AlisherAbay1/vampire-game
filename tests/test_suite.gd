class_name TestSuite
extends RefCounted
## Общие помощники для наборов проверок. Каждый набор получает свежую игру.

var runner: TestRunner
var tree: SceneTree
var player: Player
var spawner: EnemySpawner
var session: GameSession
var city: City


func setup(test_runner: TestRunner) -> void:
	runner = test_runner
	tree = runner.get_tree()
	bind_scene()
	spawner.active = false
	clear_enemies()


func bind_scene() -> void:
	var main := tree.current_scene
	player = main.get_node("Player")
	spawner = main.get_node("Spawner")
	session = main.get_node("Session")
	city = main.get_node("City")


## Где проходит проверка.
func location() -> LocationData:
	return load("res://world/locations/city.tres")


func run() -> void:
	pass


func check(what: String, ok: bool) -> void:
	runner.check(what, ok)


func wait(seconds: float) -> void:
	await runner.wait(seconds)


func shot(file: String) -> void:
	await runner.shot(file)


func press(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		await wait(0.05)


func front(distance: float) -> Vector3:
	return player.global_position + player.look_forward() * distance + Vector3.UP * 0.1


func enemy_data(id: String) -> EnemyData:
	return load("res://actors/enemies/data/%s.tres" % id)


func ability_data(id: String) -> AbilityData:
	for folder: String in ["data", "legendary"]:
		var path := "res://abilities/%s/%s.tres" % [folder, id]
		if ResourceLoader.exists(path):
			return load(path)
	return null


func heal_player() -> void:
	player.health.restore(player.health.maximum)


func make_player_immortal() -> void:
	player.health.setup(100000.0)


func is_player_hurt() -> bool:
	return player.health.current < player.health.maximum


func hit(enemy: Enemy, damage: float) -> void:
	enemy.take_hit(Hit.new(damage))


## Ждёт, пока условие не выполнится. Возвращает, дождались ли.
func wait_until(condition: Callable, timeout: float) -> bool:
	var waited := 0.0
	while not condition.call() and waited < timeout:
		await wait(0.1)
		waited += 0.1
	return condition.call()


func clear_enemies() -> void:
	for enemy in tree.get_nodes_in_group(&"enemies"):
		enemy.remove_from_group(&"enemies")
		enemy.queue_free()
