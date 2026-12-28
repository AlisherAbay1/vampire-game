extends "res://tests/suites/enemy_suite.gd"
## Те же проверки для тварей деревни, которых нет в прежних местах.


func location() -> LocationData:
	return place("snow")


func residents() -> Array[EnemyData]:
	return newcomers(director.roster, ["city"], &"roster")
