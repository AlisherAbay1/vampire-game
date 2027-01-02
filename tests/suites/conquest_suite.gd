extends TestSuite
## Захват места: печати, шесть испытаний, дары и спасённый сородич.

const HUGE := 1e6


func run() -> void:
	make_player_immortal()
	# Сами по себе враги не выходят, приходят только стаи, которые зовёт испытание.
	director.pace.start_count = 0
	director.pace.max_count = 0
	director.pace.late_count = 0
	director.active = true
	conquest.active = true
	await _check_seals()
	await _check_hold()
	await _check_nests()
	await _check_hunt()
	await _check_chase()
	await _check_rescue()
	await _check_feast()
	await _check_boss_waits()
	await _check_death()


## Район 0 для очередного испытания: печать снова цела.
func _prepare(kind: DistrictData.Kind) -> District:
	clear_enemies()
	var district := conquest.districts[0]
	district.data = district.data.duplicate()
	district.data.trial = kind
	district.is_taken = false
	district.is_spent = false
	district.failures = 0
	await _leave(district)
	return district


func _leave(district: District) -> void:
	player.global_position = district.place() + Vector3(0, 0.1, Conquest.REARM_REACH + 2.0)
	await wait(0.2)


func _stand(place: Vector3) -> void:
	player.global_position = Vector3(place.x, place.y + 0.1, place.z)
	player.velocity = Vector3.ZERO


## Встаёт на печать и ждёт, пока начнётся испытание.
func _begin(kind: DistrictData.Kind) -> District:
	var district := await _prepare(kind)
	_stand(district.place())
	await wait_until(func() -> bool: return conquest.trial != null, 3.0)
	check("%s: испытание началось" % DistrictData.TRIALS[kind], conquest.trial != null)
	check("   и печать занята", district.seal.mood == Seal.Mood.BUSY)
	check("   сказано, что делать", conquest.trial.goal() != "" and conquest.trial.state() != "")
	return district


func _check_won(district: District) -> void:
	check("   район взят", district.is_taken and conquest.trial == null)
	check("   печать сломана", district.seal.mood == Seal.Mood.TAKEN)
	check("   босса больше не держат", not session.is_boss_held)


func _check_seals() -> void:
	check("районов пять", conquest.districts.size() == 5)
	check("престол пока скрыт", not conquest.throne.visible)
	var district := await _prepare(DistrictData.Kind.HOLD)
	_stand(district.place())
	await wait(Conquest.WAKE_TIME * 0.5)
	await _leave(district)
	await wait(1.0)
	check("пробежавший мимо печать не будит", conquest.trial == null)
	conquest.active = false
	_stand(district.place())
	await wait(2.0)
	check("выключенный захват молчит", conquest.trial == null)
	conquest.active = true


func _check_hold() -> void:
	var district := await _begin(DistrictData.Kind.HOLD)
	var trial := conquest.trial as HoldTrial
	await wait(3.0)
	var held := trial.progress()
	check("   круг наполняется", held > 0.05)
	check("   печать зовёт стаи", not Targeting.all(tree).is_empty())
	await shot("conquest_hold")
	_stand(district.place() + Vector3(HoldTrial.RADIUS + 6.0, 0, 0))
	await wait(1.0)
	check("   без вампира пустеет", trial.progress() < held)
	check("   и метка зовёт обратно", trial.marks().size() == 1)
	var places: Dictionary[Vector3, bool] = {}
	for i in 90:
		clear_enemies()
		if conquest.trial == null:
			break
		places[trial._circle.global_position] = true
		_stand(trial._circle.global_position)
		await wait(0.5)
	check("   круг перелетал: %d места" % places.size(), places.size() == HoldTrial.LEAPS)
	_check_won(district)


func _check_nests() -> void:
	var district := await _begin(DistrictData.Kind.NESTS)
	var trial := conquest.trial as NestsTrial
	var beacons := trial._beacons.duplicate()
	check("   маяков %d" % beacons.size(), beacons.size() >= NestsTrial.COUNT)
	var beacon: Enemy = beacons[0]
	var place := beacon.global_position
	beacon.take_hit(Hit.new(1.0, Vector3(40, 10, 0)))
	await wait(0.5)
	check("   маяк не сдвинуть", beacon.global_position.distance_to(place) < 0.5)
	_stand(place + Vector3(0, 0, 9))
	await wait(1.5)
	player.look_at(place + Vector3.UP * 0.1)
	await shot("conquest_nests")
	hit(beacon, HUGE)
	await wait(0.2)
	check("   погашенный маяк исчез", trial.marks().size() == beacons.size() - 1)
	for other: Enemy in beacons.slice(1):
		hit(other, HUGE)
	await wait(0.3)
	_check_won(district)


func _check_hunt() -> void:
	var district := await _begin(DistrictData.Kind.HUNT)
	var trial := conquest.trial as HuntTrial
	var quarry := trial._quarry
	check("   наместника не уведут", quarry.is_quarry)
	check("   он крепче обычных", quarry.health.maximum >= HuntTrial.HEALTH)
	_stand(quarry.global_position + Vector3(0, 0, 8))
	player.look_at(quarry.global_position + Vector3.UP * 0.1)
	await wait(0.4)
	await shot("conquest_hunt")
	hit(quarry, HUGE)
	check("   его не убить разом", quarry.is_alive() and not quarry.can_be_absorbed())
	var places: Array[Vector3] = []
	for i in 400:
		if conquest.trial == null:
			break
		var before := quarry.global_position
		_stand(before + Vector3(0, 0, 3))
		hit(quarry, quarry.health.maximum * 0.1)
		await wait(0.25)
		if is_instance_valid(quarry) and quarry.global_position.distance_to(before) > 8.0:
			places.append(quarry.global_position)
	check("   он отступал: %d раза" % places.size(), places.size() >= HuntTrial.RETREATS.size())
	_check_won(district)


func _check_chase() -> void:
	var district := await _begin(DistrictData.Kind.CHASE)
	# Огонь сам тянется к тому, кто рядом, поэтому ждать надо в стороне.
	player.global_position = district.place() + Vector3(0, 60, 0)
	await wait_until(func() -> bool: return conquest.trial == null, 20.0)
	check("   время вышло, печать устояла", not district.is_taken and district.failures == 1)
	_stand(district.place())
	await wait(2.0)
	check("   сразу она не просыпается", conquest.trial == null)
	await _leave(district)
	_stand(district.place())
	await wait_until(func() -> bool: return conquest.trial != null, 3.0)
	var trial := conquest.trial as ChaseTrial
	check("   отошёл и вернулся: новая попытка", trial != null)
	check("   и времени теперь больше", trial._time_left > ChaseTrial.TIME)
	var roofs := 0
	for i in 200:
		if conquest.trial == null:
			break
		if is_instance_valid(trial._light):
			var at := trial._light.global_position
			roofs += int(at.y > ChaseTrial.LOWEST_ROOF and trial._caught % 2 == 1)
			if i == 0:
				player.look_at(Vector3(at.x, player.global_position.y, at.z))
				await shot("conquest_chase")
			player.global_position = at
		await wait(0.1)
	check("   часть огней горела на крышах", roofs > 0)
	_check_won(district)


func _check_rescue() -> void:
	var district := await _begin(DistrictData.Kind.RESCUE)
	var captive := (conquest.trial as RescueTrial)._captive
	await wait(2.5)
	_stand(district.place() + Vector3(2, 0, 6))
	player.look_at(district.place() + Vector3.UP * 0.1)
	await shot("conquest_rescue")
	var lured := Targeting.all(tree).filter(
		func(enemy: Enemy) -> bool: return enemy.target == captive
	)
	check("   толпа рвётся к пленнику", not lured.is_empty())
	captive.take_hit(Hit.new(HUGE))
	check("   одним ударом его не убить", not captive.is_dead())
	for i in 60:
		if conquest.trial == null:
			break
		captive.take_hit(Hit.new(HUGE))
		await wait(0.5)
	check("   без защиты он гибнет", not district.is_taken and district.failures == 1)
	check("   и сородича нет", conquest.companion == null)
	district = await _begin(DistrictData.Kind.RESCUE)
	(conquest.trial as RescueTrial)._time_left = 0.5
	await wait(1.0)
	_check_won(district)
	clear_enemies_only()
	var companion := conquest.companion
	check("   сородич остался", companion != null and companion.is_here())
	check("   но среди слуг его нет", player.necromancer.servants().is_empty())
	companion._body.perish()
	await wait(1.0)
	check("   он смертен", not companion.is_here())
	await wait(Companion.RETURN_TIME)
	check("   но возвращается", companion.is_here())
	companion.queue_free()


func _check_feast() -> void:
	var district := await _begin(DistrictData.Kind.FEAST)
	var trial := conquest.trial as FeastTrial
	clear_enemies()
	_kill_at(district.place() + Vector3(FeastTrial.REACH + 12.0, 0, 0), false)
	check("   вдали кровь пропадает", trial.progress() == 0.0)
	_kill_at(district.place() + Vector3(4, 0, 0), false)
	var sip := trial.progress()
	_kill_at(district.place() + Vector3(4, 0, 0), true)
	check("   выпитый ценнее убитого", trial.progress() - sip > sip * 2.0)
	await wait(0.3)
	await shot("conquest_feast")
	while conquest.trial:
		_kill_at(district.place() + Vector3(4, 0, 0), true)
	_check_won(district)


func _kill_at(place: Vector3, absorbed: bool) -> void:
	var victim := spawner.spawn(enemy_data("thug"), place)
	victim.defeat(absorbed)
	victim.remove_from_group(&"enemies")
	victim.queue_free()


## Срок босса может выйти посреди испытания: тогда он ждёт, пока оно не кончится.
func _check_boss_waits() -> void:
	session._to_boss = 1
	var district := await _begin(DistrictData.Kind.HOLD)
	director.active = true
	_kill_at(district.place() + Vector3(60, 0, 0), false)
	await wait(0.5)
	check("   босс ждёт конца испытания", session.is_boss_waiting() and session.boss == null)
	conquest.take(district)
	await wait(0.5)
	check("   и выходит сразу после", session.boss != null)
	var other := conquest.districts[1]
	check("   при нём печати спят", other.seal.mood == Seal.Mood.ASLEEP)
	_stand(other.place())
	await wait(2.0)
	check("   и не просыпаются", conquest.trial == null)
	director.active = false


## Вампир погиб посреди испытания: печать устояла, даже если время вышло.
func _check_death() -> void:
	clear_enemies()
	session.boss = null
	var district := await _prepare(DistrictData.Kind.RESCUE)
	conquest.challenge(district)
	await wait(0.2)
	player.health.setup(100.0)
	player.second_life.left = 0
	kill_player()
	(conquest.trial as RescueTrial)._time_left = 0.1
	await wait(0.5)
	check("   погибшему печать не сдаётся", player.is_dead() and not district.is_taken)


## Врагов убрать, а спутника оставить.
func clear_enemies_only() -> void:
	for enemy in tree.get_nodes_in_group(&"enemies"):
		enemy.remove_from_group(&"enemies")
		enemy.queue_free()
