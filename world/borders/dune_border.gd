class_name DuneBorder
extends MapBorder
## Скалы-столы и песчаные горы, за которыми чернеют далёкие пирамиды.


func _segment(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var rng := kit.rng
	var rock := kit.flat("mesa", Color(0.36, 0.19, 0.12), 0.98)
	var band := kit.flat("mesa_band", Color(0.48, 0.29, 0.18), 0.98)
	var height := rng.randf_range(12.0, 30.0)
	var wide := rng.randf_range(13.0, 18.0)
	var place := at + out * (wide * 0.5 + 1.0)
	var turn := Vector3(0, rng.randf_range(-0.3, 0.3), 0)
	for i in 4:
		var share := i / 4.0
		var size := Vector3(wide * (1.0 - share * 0.22), height * 0.27, wide * (1.0 - share * 0.22))
		var layer := band if i % 2 else rock
		kit.box(place + Vector3.UP * height * (share + 0.12), size, layer, false, turn)
	kit.mound(at + out * 3.0, Vector3(16, rng.randf_range(2.0, 5.0), 12), DesertProps.sand(kit))
	if rng.randf() < 0.05:
		var far := at + out * 90.0
		kit.pyramid(far + Vector3.UP * 26.0, 60.0, 56.0, DesertProps.dark_stone(kit))
