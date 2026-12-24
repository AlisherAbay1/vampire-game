extends LocationSuite
## Деревня Белой Луны.


func location() -> LocationData:
	return load("res://world/locations/snow.tres")


func views() -> Dictionary[String, Array]:
	return {
		"snow_start": [Vector3(0, 0, 12), Vector3(0, 6, -30)],
		"snow_castle": [Vector3(-10, 0, -78), Vector3(0, 16, -108)],
		"snow_pagoda": [Vector3(-54, 0, -56), Vector3(-72, 10, -72)],
		"snow_market": [Vector3(0, 0, -19), Vector3(0, 3, -40)],
		"snow_bamboo": [Vector3(-36, 0, 18), Vector3(-36, 4, -8)],
		"snow_village": [Vector3(18, 0, 54), Vector3(40, 5, 76)],
	}
