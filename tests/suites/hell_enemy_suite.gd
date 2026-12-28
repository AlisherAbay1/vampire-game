extends "res://tests/suites/enemy_suite.gd"
## Те же проверки для тварей преисподней, которых нет в прежних местах.


func location() -> LocationData:
	return place("hell")


func residents() -> Array[EnemyData]:
	return newcomers(director.roster, ["city", "snow"], &"roster")
