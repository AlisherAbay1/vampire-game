class_name LocationSuite
extends TestSuite
## Общие проверки места: карта сложена верно, до каждой улицы можно дойти, ни один враг
## не появится в стене, источник лечит, а то, что носится по улице, сбивает с ног.

## Кто ходит к вампиру: рост, ширина и способ. Самым крупным на улицах теснее всего.
const VISITORS := {
	"пеший": [1.9, 0.4, EnemyData.Travel.GROUND],
	"летун": [2.0, 0.5, EnemyData.Travel.AIR],
	"великан": [6.4, 1.3, EnemyData.Travel.GROUND],
	"крылатый великан": [6.8, 1.2, EnemyData.Travel.AIR],
}
## Сколько раз каждый выходит к вампиру и сколько секунд ему на дорогу.
const VISITS := 10
const ROAD_TIME := 20.0
## Ближе этого дорога считается пройденной. Под самыми воротами великану не встать.
const ARRIVAL := 1.5
## Сколько места нужно вокруг печати и как далеко до соседней.
const SEAL_ROOM := 3.5
const SEAL_GAP := 30.0


## Имя кадра -> [откуда смотреть, куда].
func views() -> Dictionary[String, Array]:
	return {}


func run() -> void:
	make_player_immortal()
	var home := player.global_position
	for map in _maps():
		# Карта собирается в отдельном потоке, а время в проверках бежит быстрее настоящего.
		var ready := func() -> bool: return _reachable(map, city.street_points[0])
		await wait_until(ready, 60.0)
		var lost := city.street_points.filter(
			func(point: Vector3) -> bool: return not _reachable(map, point)
		)
		check("все улицы связаны, недоступны точки: %s" % [lost], lost.is_empty())
	_check_layout()
	_check_card()
	_check_districts()
	await _check_spring()
	await _check_express()
	await _check_approach(home)
	await _check_approach(city.street_points[city.street_points.size() / 3])
	var frames := views()
	for name in frames:
		await _look(name, frames[name][0], frames[name][1])


func _maps() -> Array[RID]:
	return [city.get_navigation_map(), city.navigation.big_map, city.navigation.giant_map]


func _reachable(map: RID, point: Vector3) -> bool:
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return false
	var path := NavigationServer3D.map_get_path(map, player.global_position, point, true)
	return not path.is_empty() and path[-1].distance_to(point) < ARRIVAL


## Каждая клетка занята ровно одной постройкой, и все виды построек на карте есть.
func _check_layout() -> void:
	var owners: Dictionary[Vector2i, int] = {}
	var kinds: Dictionary[String, bool] = {}
	var spare := 0
	var layout := location().layout
	for z in layout.size():
		for x in layout[z].length():
			var letter := layout[z][x]
			if letter == City.TAKEN:
				spare += 1
				continue
			kinds[letter] = true
			var span := (location().blocks[letter].new() as CityBlock).span()
			for i in span.x * span.y:
				var cell := Vector2i(x + i % span.x, z + i / span.x)
				owners[cell] = owners.get(cell, 0) + 1
				spare -= int(i > 0)
	var cells := layout.size() * layout.size()
	var is_whole: bool = owners.size() == cells and owners.values().max() == 1 and spare == 0
	check("клетки карты заняты по одному разу: %d из %d" % [owners.size(), cells], is_whole)
	check("все виды кварталов на карте", kinds.size() == location().blocks.size())


func _check_card() -> void:
	var picture := LocationCard.PICTURE % location().id
	check("у места есть картинка в меню", ResourceLoader.exists(picture))
	check("место есть в меню", location() in LocationData.all())


## Печати стоят на перекрёстках: к ним доходит кто угодно, места хватает и мчащийся по улице
## экипаж их не задевает. Престол посреди места тоже свободен.
func _check_districts() -> void:
	var districts := location().districts
	check("районов %d" % districts.size(), districts.size() == 5)
	check("у места есть владыка", location().overlord != null)
	var places: Array[Vector3] = [Conquest.THRONE]
	for district in districts:
		places.append(city.crossing(district.crossing))
	var tight: Array[Vector3] = []
	for place in places:
		var is_open := _maps().all(func(map: RID) -> bool: return _reachable(map, place))
		if not is_open or _room_around(place) < SEAL_ROOM:
			tight.append(place)
	check("печати на открытых улицах, тесно у %s" % [tight], tight.is_empty())
	var express: Express = features(Express)[0]
	for i in districts.size():
		var title := districts[i].title
		var aside := absf(places[i + 1].x - express.position.x)
		check("%s: не на пути экипажа" % title, aside > Conquest.WAKE_REACH)
		for j in i:
			var gap := places[i + 1].distance_to(places[j + 1])
			check("%s: соседи не рядом" % title, gap > SEAL_GAP)


## Сколько шагов от места до ближайшей стены, если смотреть во все стороны.
func _room_around(place: Vector3) -> float:
	var space := player.get_world_3d().direct_space_state
	var eyes := place + Vector3.UP * 1.2
	var least := INF
	for i in 16:
		var far := eyes + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0) * 12.0
		var ray := PhysicsRayQueryParameters3D.create(eyes, far, Layers.WORLD)
		var found := space.intersect_ray(ray)
		least = minf(least, eyes.distance_to(found.position) if found else 12.0)
	return least


## Середина постройки, чья буква стоит на карте раньше других таких же.
func block_center(letter: String) -> Vector3:
	var layout := location().layout
	for z in layout.size():
		var x := layout[z].find(letter)
		if x >= 0:
			var span := (location().blocks[letter].new() as CityBlock).span()
			var cell := Vector2(x, z) + Vector2(span) * 0.5
			return (
				Vector3(cell.x, 0, cell.y) * CityBlock.PITCH
				- Vector3(1, 0, 1) * layout.size() * CityBlock.PITCH * 0.5
			)
	return Vector3.ZERO


func put_player(at: Vector3, facing := 0.0) -> void:
	player.global_position = at
	player.rotation.y = facing
	player.velocity = Vector3.ZERO


## Источник лечит, потом иссякает и только спустя время наполняется.
func _check_spring() -> void:
	var springs := features(BloodSpring)
	check("источников крови на карте: %d" % springs.size(), springs.size() >= 2)
	var spring: BloodSpring = springs[0]
	player.health.restore(player.health.maximum * 0.2)
	var before := player.health.share()
	put_player(spring.global_position + Vector3.UP * 0.2)
	await wait(1.0)
	put_player(spring.global_position + Vector3.UP * 0.2)
	check("источник лечит", player.health.share() > before + 0.08)
	for i in 6:
		put_player(spring.global_position + Vector3.UP * 0.2)
		await wait(0.5)
	var filled := player.health.share()
	await wait(1.0)
	check(
		"источник иссякает, вылечив на %d%%" % roundi((filled - before) * 100.0),
		is_equal_approx(player.health.share(), filled) and filled < before + 0.45
	)
	check("пустой источник наполняется", spring.fullness > 0.0 and spring.fullness < 1.0)
	heal_player()


## Экипаж предупреждает, проносится, ранит вставшего на пути врага и вампира.
func _check_express() -> void:
	var express: Express = features(Express)[0]
	var victim := spawner.spawn(enemy_data("brute"), Vector3(express.position.x, 0.1, 0))
	victim.set_physics_process(false)
	express.process_mode = Node.PROCESS_MODE_INHERIT
	express.depart()
	var hurt := func() -> bool: return victim.health.share() < 1.0
	check("по улице проносится и сбивает врагов", await wait_until(hurt, 14.0))
	check("но не убивает целого", victim.health.share() > 0.3)
	clear_enemies()
	await _wait_for_pass(express)
	heal_player()
	put_player(Vector3(express.position.x, 0.1, city.half_size() * 0.5))
	express.depart()
	check("вампира сбивает тоже", await wait_until(is_player_hurt, 16.0))
	await _wait_for_pass(express)
	express.process_mode = Node.PROCESS_MODE_DISABLED
	heal_player()


## По дороге к вампиру никто не застревает: ни под навесом, ни на углу, ни на ступеньке.
## Одному опоздать можно: толпа сходится разом, и в узком месте бывает давка.
func _check_approach(place: Vector3) -> void:
	put_player(place)
	await wait(0.2)
	var near := city.street_points.filter(
		func(point: Vector3) -> bool:
			var distance := point.distance_to(place)
			return distance > spawner.min_distance and distance < spawner.max_distance
	)
	var coming: Dictionary[Enemy, String] = {}
	for kind: String in VISITORS:
		for i in VISITS:
			var at: Vector3 = near[(i * near.size() + coming.size()) / VISITS % near.size()]
			coming[_visitor(VISITORS[kind], at)] = "%s из %s" % [kind, at.round()]
	var all_came := func() -> bool:
		for enemy: Enemy in coming.keys():
			if enemy.senses.target_distance() < 7.0:
				coming.erase(enemy)
				enemy.queue_free()
		return coming.is_empty()
	await wait_until(all_came, ROAD_TIME)
	check("к %s доходят все: %s" % [place.round(), coming.values()], coming.size() <= 1)
	clear_enemies()


## Только идёт: ни приёмов, ни повадок.
func _visitor(build: Array, at: Vector3) -> Enemy:
	var data: EnemyData = enemy_data("thug").duplicate()
	data.height = build[0]
	data.radius = build[1]
	data.travel = build[2]
	data.speed = 6.0
	data.attacks = []
	data.habits = []
	return spawner.spawn(data, at)


func _wait_for_pass(express: Express) -> void:
	await wait_until(func() -> bool: return not express.visible, 20.0)


func _look(name: String, from: Vector3, to: Vector3) -> void:
	player.global_position = from + Vector3.UP * 0.1
	player.rotation.y = atan2(from.x - to.x, from.z - to.z)
	var away := Vector2(from.x - to.x, from.z - to.z).length()
	player.head.rotation.x = atan2(to.y - 1.6, away)
	await wait(0.3)
	await shot("0_%s" % name)
