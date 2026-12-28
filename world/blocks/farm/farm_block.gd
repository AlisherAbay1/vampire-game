class_name FarmBlock
extends CityBlock
## Общее для фермы: земля без бордюров и тыквы вместо фонарей.


func ground(_kit: CityKit, _center: Vector3) -> void:
	pass


func lamp(kit: CityKit, at: Vector3) -> void:
	FarmProps.lamp(kit, at)


func _lawn(kit: CityKit, center: Vector3) -> void:
	var grass := kit.ground("farm_grass", CityKit.Ground.GRASS, Color(0.17, 0.19, 0.07))
	kit.box(center + Vector3.UP * 0.02, Vector3(area().x, 0.04, area().y), grass, false)


func _pumpkins(kit: CityKit, center: Vector3, count: int) -> void:
	for i in count:
		var turn := kit.rng.randf() * TAU
		var at := center + Vector3(cos(turn), 0, sin(turn)) * kit.rng.randf_range(8.5, 10.8)
		var size := kit.rng.randf_range(0.7, 1.5)
		FarmProps.pumpkin(kit, at, size, kit.rng.randf() * TAU, i % 2 == 0)
