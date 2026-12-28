extends "res://tests/suites/boss_suite.gd"
## Боссы преисподней, которых нет в прежних местах.


func location() -> LocationData:
	return place("hell")


func bosses() -> Array[BossData]:
	return newcomers(director.bosses, ["city", "snow"], &"bosses")
