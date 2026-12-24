class_name CityBorder
extends MapBorder
## Сплошная стена домов.


func _segment(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var height := kit.rng.randf_range(14.0, 34.0)
	var size := Vector3(STEP, height, 10) if out.x == 0.0 else Vector3(10, height, STEP)
	kit.box(
		at + out * 5.0 + Vector3.UP * height * 0.5, size, kit.random_facade(CityKit.Facade.FLATS)
	)
