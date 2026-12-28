class_name CrossroadBlock
extends FarmBlock
## Перекрёсток у колодца под присмотром великана-пугала. Здесь начинается игра.


func build(kit: CityKit, center: Vector3) -> void:
	var well := center + Vector3(0, 0, -5.0)
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	for i in 14:
		var turn := TAU * i / 14.0
		var at := well + Vector3(cos(turn), 0, sin(turn)) * 3.0
		kit.box(at + Vector3.UP * 0.3, Vector3(0.7, 0.6, 1.35), stone, true, Vector3(0, -turn, 0))
	kit.attach(BloodSpring.create(well + Vector3.UP * 0.44, 2.8))
	for side: float in [-1.0, 1.0]:
		var post := well + Vector3(3.2 * side, 2.0, 0)
		kit.box(post, Vector3(0.3, 4.0, 0.3), FarmProps.wood(kit))
	var roof := kit.flat("shingle", Color(0.13, 0.1, 0.1), 0.95)
	kit.gable(well + Vector3.UP * 4.7, Vector3(4.4, 1.6, 7.6), roof, Vector3(0, PI * 0.5, 0))
	FarmProps.scarecrow(kit, center + Vector3(-7.4, 0, -8.0), 0.5, 2.6)
	_sign(kit, center + Vector3(7.0, 0, -6.6))
	for side: float in [-1.0, 1.0]:
		for i in 3:
			FarmProps.bale(kit, center + Vector3((8.4 + i % 2) * side, 0, 1.0 + i * 2.4), i * 0.4)
		FarmProps.fence(
			kit, center + Vector3(11.2 * side, 0, -11), center + Vector3(11.2 * side, 0, 11)
		)
	FarmProps.pumpkin(kit, center + Vector3(6.0, 0, 9.6), 1.8, PI)
	FarmProps.pumpkin(kit, center + Vector3(4.0, 0, 10.4), 1.0, PI)
	FarmProps.pumpkin(kit, center + Vector3(-6.4, 0, 9.8), 1.4, PI)


## Указатель, доски которого смотрят во все стороны.
func _sign(kit: CityKit, at: Vector3) -> void:
	kit.box(at + Vector3.UP * 2.0, Vector3(0.24, 4.0, 0.24), FarmProps.wood(kit))
	for i in 4:
		var turn := Vector3(0, i * 1.3, kit.rng.randf_range(-0.08, 0.08))
		var board := (
			at + Basis.from_euler(turn) * Vector3(0.8, 0, 0) + Vector3.UP * (3.6 - i * 0.55)
		)
		kit.box(board, Vector3(1.9, 0.42, 0.08), FarmProps.white(kit), false, turn)
