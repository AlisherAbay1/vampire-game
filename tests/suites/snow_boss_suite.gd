extends "res://tests/suites/boss_suite.gd"
## Боссы деревни, которых нет в прежних местах.


func location() -> LocationData:
	return place("snow")


func bosses() -> Array[BossData]:
	return newcomers(spawner.bosses, ["city"], &"bosses")
