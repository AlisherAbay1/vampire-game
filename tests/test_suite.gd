class_name TestSuite
extends RefCounted
## Общие помощники для наборов проверок. Каждый набор получает свежую игру.

var runner: TestRunner
var tree: SceneTree
var player: Player
var spawner: EnemySpawner
var director: HuntDirector
var session: GameSession
var city: City
var conquest: Conquest


func setup(test_runner: TestRunner) -> void:
	runner = test_runner
	tree = runner.get_tree()
	bind_scene()
	director.active = false
	conquest.active = false
	clear_enemies()
	# Трамвай сбил бы вампира посреди чужой проверки. Его проверяют отдельно.
	for express: Express in features(Express):
		express.process_mode = Node.PROCESS_MODE_DISABLED


func bind_scene() -> void:
	var run_scene: Run = tree.current_scene
	player = run_scene.player
	spawner = run_scene.spawner
	director = run_scene.director
	session = run_scene.session
	city = run_scene.city
	conquest = run_scene.conquest


## Где проходит проверка.
func location() -> LocationData:
	return place("city")


func place(id: String) -> LocationData:
	return load("res://world/locations/%s.tres" % id)


## Все боссы игры и владыка, каждый по одному разу, хотя многие живут в нескольких местах.
func every_boss() -> Array[BossData]:
	var bosses: Array[BossData] = []
	for home in LocationData.all():
		for data: BossData in home.bosses + [home.overlord]:
			if data not in bosses:
				bosses.append(data)
	return bosses


## Те из жителей, кого нет в уже проверенных местах. property: roster или bosses.
func newcomers(residents: Array, known: Array, property: StringName) -> Array:
	var seen := []
	for id: String in known:
		seen.append_array(place(id).get(property))
	return residents.filter(func(data: Resource) -> bool: return data not in seen)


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


## Одним ударом вампира больше не убить: добиваем раненого.
func kill_player() -> void:
	player.health.restore(1.0)
	player.take_hit(Hit.new(100000.0))


func make_player_immortal() -> void:
	player.health.setup(100000.0)


func is_player_hurt() -> bool:
	return player.health.current < player.health.maximum


func hit(enemy: Enemy, damage: float) -> void:
	enemy.take_hit(Hit.new(damage))


func effect(kind: StatusEffect.Kind, strength := 0.2, duration := 3.0) -> StatusEffect:
	var made := StatusEffect.new()
	made.kind = kind
	made.strength = strength
	made.duration = duration
	return made


## Игрок переключился на другое окно или вернулся: так об этом узнаёт и настоящая игра.
func look_away(is_away: bool) -> void:
	tree.root.propagate_notification(
		(
			Node.NOTIFICATION_APPLICATION_FOCUS_OUT
			if is_away
			else Node.NOTIFICATION_APPLICATION_FOCUS_IN
		)
	)


## Первый босс приходит без повадок: зеркало или стражи иначе вмешались бы в любую проверку.
func spawn_first_boss(data: BossData, at: Vector3) -> Boss:
	spawner._bosses_spawned = 0
	return spawner.spawn_boss(data, at)


## Способности строят стены, уносят и толкают героя: каждая начинает с чистого места.
func reset_stage(place: Vector3) -> void:
	for child in player.get_parent().get_children():
		if child is Structure or child is Working:
			child.queue_free()
	player.global_position = place
	player.rotation.y = 0.0
	player.velocity = Vector3.ZERO
	await wait(0.1)


## Заучивает способности сразу до предела.
func master(ids: Array) -> void:
	player.abilities.loadout.fill(&"")
	player.abilities.owned.clear()
	for id: String in ids:
		var ability := player.abilities.learn(ability_data(id))
		ability.level = ability.data.level_cap()


## Ждёт, пока условие не выполнится. Возвращает, дождались ли.
func wait_until(condition: Callable, timeout: float) -> bool:
	var waited := 0.0
	while not condition.call() and waited < timeout:
		await wait(0.1)
		waited += 0.1
	return condition.call()


func clear_enemies() -> void:
	for group: StringName in [&"enemies", Allegiance.THRALLS]:
		for enemy in tree.get_nodes_in_group(group):
			enemy.remove_from_group(group)
			enemy.queue_free()


## Все части места одного рода: источники, гейзеры, подбрасыватели.
func features(kind: Script) -> Array[Node]:
	return city.find_children("*", "", true, false).filter(
		func(node: Node) -> bool: return is_instance_of(node, kind)
	)
