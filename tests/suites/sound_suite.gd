extends TestSuite
## У всего, что должно звучать, есть звук.


func run() -> void:
	_abilities()
	_weapons()
	_enemies()
	_music()


func _abilities() -> void:
	for folder: String in ["data", "legendary"]:
		var path := "res://abilities/%s/" % folder
		for file in ResourceLoader.list_directory(path):
			var ability: AbilityData = load(path + file)
			_expect(ability.title, ability.sound)


func _weapons() -> void:
	for file in ResourceLoader.list_directory("res://abilities/weapons/"):
		var weapon: WeaponData = load("res://abilities/weapons/" + file)
		_expect(file, weapon.swing_sound)
		_expect(file, weapon.hit_sound)
		check("%s: есть серия ударов" % file, weapon.combo.size() >= 3)


func _enemies() -> void:
	for file in ResourceLoader.list_directory("res://actors/enemies/data/"):
		var data: EnemyData = load("res://actors/enemies/data/" + file)
		for attack in data.attacks:
			_expect(data.title, attack.sound())
			check(
				"%s: поза %s есть" % [data.title, attack.pose], AttackPoses.POSES.has(attack.pose)
			)


func _music() -> void:
	for place in LocationData.all():
		check(
			"%s: есть музыка" % place.title, ResourceLoader.exists(Sound.MUSIC_PATH % place.music)
		)
	check("у босса своя музыка", ResourceLoader.exists(Sound.MUSIC_PATH % MusicDirector.BOSS))


func _expect(who: String, effect: StringName) -> void:
	check("%s: звук %s" % [who, effect], Sound.has_effect(effect))
