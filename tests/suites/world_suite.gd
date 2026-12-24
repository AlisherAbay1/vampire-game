extends LocationSuite
## Алый город.


func views() -> Dictionary[String, Array]:
	return {
		"boulevard": [Vector3(18, 0, -30), Vector3(0, 14, -108)],
		"castle": [Vector3(14, 0, -86), Vector3(0, 18, -108)],
		"cathedral": [Vector3(-54, 0, -50), Vector3(-72, 13, -72)],
		"gothic": [Vector3(-90, 0, -54), Vector3(-60, 5, -100)],
		"neon": [Vector3(54, 0, -48), Vector3(75, 12, -90)],
		"tower": [Vector3(90, 0, -48), Vector3(72, 28, -72)],
		"cemetery": [Vector3(-72, 0, 58), Vector3(-76, 2, 30)],
		"shrine": [Vector3(0, 0, 92), Vector3(0, 6, 68)],
		"factory": [Vector3(72, 0, 92), Vector3(66, 9, 70)],
		"homes": [Vector3(-54, 0, 18), Vector3(-30, 7, -10)],
	}
