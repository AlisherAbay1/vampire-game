class_name DesertBlock
extends CityBlock
## Общее для кварталов пустыни: песок без бордюров и факелы на бронзовых чашах.


func ground(_kit: CityKit, _center: Vector3) -> void:
	pass


func lamp(kit: CityKit, at: Vector3) -> void:
	DesertProps.torch(kit, at)


## Плиты, полузанесённые песком.
func _slabs(kit: CityKit, center: Vector3, wide: float) -> void:
	var tiles := kit.ground("slabs", CityKit.Ground.TILES, Color(0.45, 0.31, 0.2))
	kit.box(center + Vector3.UP * 0.03, Vector3(wide, 0.06, wide), tiles, false)


## Песок, наметённый у стен, и забытые кувшины.
func _drift(kit: CityKit, center: Vector3, count: int) -> void:
	for i in count:
		var turn := kit.rng.randf() * TAU
		var at := center + Vector3(cos(turn), 0, sin(turn)) * kit.rng.randf_range(8.0, 10.5)
		if kit.rng.randf() < 0.5:
			DesertProps.pot(kit, at, kit.rng.randf_range(0.7, 1.3))
		else:
			var size := kit.rng.randf_range(2.0, 4.0)
			kit.mound(at, Vector3(size * 1.6, size * 0.16, size), DesertProps.sand(kit))
