class_name CastGesture
extends RefCounted
## Жесты колдовства: ключевые положения левой руки. Правая повторяет их зеркально.

const DURATION := 0.7

## Ключ: [время, положение, поворот, сжатие пальцев].
const KEYS := {
	AbilityData.Gesture.PUSH:
	[
		[0.0, Vector3(-0.25, -0.25, -0.5), Vector3(0.15, -0.18, 0), 0.0],
		[0.1, Vector3(-0.27, -0.27, -0.32), Vector3(0.7, -0.3, 0), 0.7],
		[0.22, Vector3(-0.1, -0.09, -0.62), Vector3(1.25, 0.05, 0), -0.35],
		[0.42, Vector3(-0.11, -0.1, -0.58), Vector3(1.2, 0.05, 0), -0.3],
	],
	AbilityData.Gesture.RAISE:
	[
		[0.0, Vector3(-0.25, -0.25, -0.5), Vector3(0.15, -0.18, 0), 0.0],
		[0.12, Vector3(-0.25, -0.38, -0.46), Vector3(0.1, 0.1, 2.6), 0.2],
		[0.34, Vector3(-0.22, -0.02, -0.56), Vector3(0.75, 0.2, 2.7), 0.55],
		[0.5, Vector3(-0.22, 0.0, -0.55), Vector3(0.8, 0.2, 2.7), 0.6],
	],
	AbilityData.Gesture.SLAM:
	[
		[0.0, Vector3(-0.25, -0.25, -0.5), Vector3(0.15, -0.18, 0), 0.0],
		[0.14, Vector3(-0.15, 0.2, -0.42), Vector3(1.3, 0.1, 0), 0.9],
		[0.26, Vector3(-0.14, -0.33, -0.55), Vector3(-0.35, 0.1, 0), 0.9],
		[0.45, Vector3(-0.14, -0.31, -0.53), Vector3(-0.3, 0.1, 0), 0.6],
	],
	AbilityData.Gesture.SWEEP:
	[
		[0.0, Vector3(-0.25, -0.25, -0.5), Vector3(0.15, -0.18, 0), 0.0],
		[0.12, Vector3(0.12, -0.14, -0.42), Vector3(0.35, -0.9, -0.5), 0.35],
		[0.3, Vector3(-0.4, -0.1, -0.5), Vector3(0.35, 0.75, 0.5), -0.3],
		[0.45, Vector3(-0.42, -0.13, -0.47), Vector3(0.3, 0.8, 0.5), -0.2],
	],
	AbilityData.Gesture.GRASP:
	[
		[0.0, Vector3(-0.25, -0.25, -0.5), Vector3(0.15, -0.18, 0), 0.0],
		[0.14, Vector3(-0.08, -0.07, -0.68), Vector3(0.7, 0.1, 0.2), -0.5],
		[0.28, Vector3(-0.12, -0.08, -0.56), Vector3(0.95, 0.1, 0.5), 1.1],
		[0.45, Vector3(-0.2, -0.2, -0.36), Vector3(0.9, 0.1, 0.7), 1.2],
	],
}
## В этих жестах участвуют обе руки.
const TWO_HANDED: Array[int] = [AbilityData.Gesture.RAISE, AbilityData.Gesture.SLAM]


## Возвращает {position, rotation, curl} для левой руки. Время в секундах.
static func sample(gesture: AbilityData.Gesture, time: float) -> Dictionary:
	var keys: Array = KEYS[gesture]
	for i in range(1, keys.size()):
		if time <= keys[i][0]:
			var share := smoothstep(keys[i - 1][0], keys[i][0], time)
			return _between(keys[i - 1], keys[i], share)
	return _between(keys[-1], keys[0], smoothstep(keys[-1][0], DURATION, time))


static func is_two_handed(gesture: AbilityData.Gesture) -> bool:
	return gesture in TWO_HANDED


static func _between(from: Array, to: Array, share: float) -> Dictionary:
	return {
		"position": (from[1] as Vector3).lerp(to[1], share),
		"rotation": (from[2] as Vector3).lerp(to[2], share),
		"curl": lerpf(from[3], to[3], share),
	}
