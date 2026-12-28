extends TestSuite
## Руки от первого лица: удары идут сериями, попадание приходит посередине взмаха.


func run() -> void:
	make_player_immortal()
	player.global_position = Vector3(18, 0.1, 18)
	await _claws()
	await _sword()
	await _gestures()
	await _thrust()
	await _fast_hands()


func _claws() -> void:
	var enemy := _dummy()
	await wait(0.1)
	player.melee.attack()
	check("в начале взмаха урона ещё нет", enemy.health.current == enemy.health.maximum)
	await wait(0.2)
	check("когти достали посередине", enemy.health.current < enemy.health.maximum)
	await _film("claws", 4)
	await wait(1.2)
	var steps := {}
	var listener := func(_weapon: WeaponData, swing: SwingData) -> void: steps[swing] = true
	player.melee.swung.connect(listener)
	for i in player.melee.claws.combo.size():
		player.melee.attack()
		await wait(0.45)
	player.melee.swung.disconnect(listener)
	check("удары складываются в серию", steps.size() == player.melee.claws.combo.size())
	clear_enemies()


func _sword() -> void:
	for id: String in ["sword", "oni_club"]:
		player.abilities.learn(ability_data(id))
		player.abilities.select_id(id)
		player.caster.cast_selected()
		await wait(0.5)
		_dummy()
		await _film(id, player.melee.weapon.combo.size())
		player.melee.drop()
		clear_enemies()


func _gestures() -> void:
	for id: String in ["fire", "stone_wall"]:
		player.abilities.learn(ability_data(id))
		player.abilities.select_id(id)
		check("%s: жест применён" % id, player.caster.cast_selected())
		await wait(0.2)
		await shot("9_gesture_%s" % id)
		await wait(1.0)


## Кнопка зажата, а руку подгоняют усиления: каждый удар всё равно должен дойти до врага.
func _fast_hands() -> void:
	player.buffs.apply(&"check", 60.0, 5.0)
	for file in ResourceLoader.list_directory("res://abilities/weapons/"):
		var weapon := load("res://abilities/weapons/" + file) as WeaponData
		if weapon == null:
			continue
		var enemy := _dummy()
		player.melee.equip(weapon, 10.0, null)
		for i in 60:
			player.melee.attack()
			await wait(1.0 / Engine.physics_ticks_per_second)
		var hurt := enemy.health.current < enemy.health.maximum
		check("%s: быстрые удары доходят до врага" % file.get_basename(), hurt)
		player.melee.drop()
		clear_enemies()
	player.buffs.remove(&"check")


## След выпада живёт в мире забега, а не поверх всех экранов.
func _thrust() -> void:
	var swing := SwingData.new()
	swing.kind = SwingData.Kind.THRUST
	var outside := tree.root.get_child_count()
	player.head.arms.swing(player.melee.claws, swing)
	await wait(swing.duration * ArmSwing.WINDUP + 0.05)
	check("след выпада не покидает забега", tree.root.get_child_count() == outside)
	await wait(0.4)


func _dummy() -> Enemy:
	var enemy := spawner.spawn(enemy_data("ghoul"), front(2.4))
	enemy.health.setup(50000.0)
	return enemy


## По два кадра на каждый удар серии.
func _film(id: String, count: int) -> void:
	for i in count:
		player.melee.attack()
		await wait(0.14)
		await shot("9_%s_%d_a" % [id, i])
		await wait(0.1)
		await shot("9_%s_%d_b" % [id, i])
		await wait(0.62)
