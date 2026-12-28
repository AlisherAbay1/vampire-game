class_name ArenaBlock
extends CityBlock
## Арена на четыре квартала: трибуны, четыре ворот и песок, где есть место для боя с толпой.

const FLOOR := 18.0
const TIERS := 4
const SEGMENTS := 36
const TIER_DEPTH := 2.3
const TIER_HEIGHT := 1.25
const GATE := 0.2
const STONE := Color(0.36, 0.29, 0.27)


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for i in 8:
		var turn := TAU * i / 8.0
		points.append(Vector3(cos(turn) * 13.0, 0.1, sin(turn) * 13.0))
	return points


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.masonry("arena", STONE)
	var sand := kit.ground("arena_sand", CityKit.Ground.SAND, Color(0.42, 0.3, 0.24))
	kit.cylinder(center + Vector3.UP * 0.05, FLOOR + 0.5, 0.06, sand, false)
	for i in SEGMENTS:
		var turn := TAU * i / SEGMENTS
		if _is_gate(turn):
			continue
		for tier in TIERS:
			_step(kit, center, turn, tier, stone)
		_wall(kit, center, turn, i, stone)
	for i in 4:
		_gate(kit, center, PI * 0.5 * i, stone)
	for i in 8:
		var turn := TAU * (i + 0.5) / 8.0
		var at := center + _out(turn) * (FLOOR - 1.0)
		HellProps.brazier(kit, at, 2.6)
	for side: float in [-1.0, 1.0]:
		CityProps.statue(kit, center + Vector3(5.0 * side, 0, 0), PI * 0.5 * side)


func _is_gate(turn: float) -> bool:
	return absf(wrapf(turn, -PI * 0.25, PI * 0.25)) < GATE


func _out(turn: float) -> Vector3:
	return Vector3(cos(turn), 0, sin(turn))


func _step(kit: CityKit, center: Vector3, turn: float, tier: int, stone: String) -> void:
	var away := FLOOR + (tier + 0.5) * TIER_DEPTH
	var tall := (tier + 1) * TIER_HEIGHT
	var size := Vector3(TIER_DEPTH, tall, TAU * (away + TIER_DEPTH * 0.5) / SEGMENTS + 0.05)
	kit.box(center + _out(turn) * away + Vector3.UP * tall * 0.5, size, stone, true, _facing(turn))


## Внешняя стена с арками, местами обрушенная.
func _wall(kit: CityKit, center: Vector3, turn: float, index: int, stone: String) -> void:
	var away := FLOOR + TIERS * TIER_DEPTH + 0.6
	var wide := TAU * away / SEGMENTS
	var ruined := 1 if index % 9 in [3, 4] else 0
	for level in 2 - ruined:
		var base := center + _out(turn) * away + Vector3.UP * (TIERS * TIER_HEIGHT + level * 5.2)
		for side: float in [-0.5, 0.5]:
			var pier := base + _out(turn + PI * 0.5) * wide * side + Vector3.UP * 2.0
			kit.box(pier, Vector3(1.2, 4.0, 0.9), stone, true, _facing(turn))
		kit.arch(base + Vector3.UP * 2.6, wide * 0.36, 0.6, stone, -turn + PI * 0.5)
		kit.box(base + Vector3.UP * 4.6, Vector3(1.5, 1.2, wide + 0.1), stone, true, _facing(turn))
	kit.box(
		center + _out(turn) * away + Vector3.UP * TIERS * TIER_HEIGHT * 0.5,
		Vector3(1.4, TIERS * TIER_HEIGHT, wide + 0.1),
		stone,
		true,
		_facing(turn)
	)


func _gate(kit: CityKit, center: Vector3, turn: float, stone: String) -> void:
	var along := _out(turn + PI * 0.5)
	var at := center + _out(turn) * (FLOOR + TIERS * TIER_DEPTH * 0.5)
	for side: float in [-1.0, 1.0]:
		var tower := at + along * side * 6.2
		kit.box(tower + Vector3.UP * 5.5, Vector3(9.8, 11.0, 2.2), stone, true, _facing(turn))
		kit.pyramid(tower + Vector3.UP * 12.4, 2.0, 2.8, stone)
		var cloth := kit.flat("arena_banner", Color(0.55, 0.03, 0.06), 0.9)
		var front := tower + _out(turn) * 4.96 + Vector3.UP * 6.0
		kit.box(front, Vector3(0.08, 6.5, 1.3), cloth, false, _facing(turn))
	kit.box(at + Vector3.UP * 9.0, Vector3(9.0, 2.0, 10.6), stone, true, _facing(turn))


func _facing(turn: float) -> Vector3:
	return Vector3(0, -turn, 0)
