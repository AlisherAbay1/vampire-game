class_name FieldBlock
extends FarmBlock
## Кукурузное поле: ряды выше головы, между ними кто-то ходит, над ними торчат пугала.


func build(kit: CityKit, center: Vector3) -> void:
	var turned := kit.rng.randf() < 0.5
	var gap := kit.rng.randi_range(3, 5)
	for row in 9:
		if row == gap:
			continue
		var away := -10.4 + row * 2.6
		var from := Vector3(away, 0, -11.2)
		var to := Vector3(away, 0, 11.2)
		if turned:
			from = Vector3(from.z, 0, from.x)
			to = Vector3(to.z, 0, to.x)
		FarmProps.corn_row(kit, center + from, center + to)
	for i in 2:
		var at := center + Vector3(kit.rng.randf_range(-7, 7), 0, kit.rng.randf_range(-7, 7))
		FarmProps.scarecrow(kit, at, kit.rng.randf() * TAU, kit.rng.randf_range(1.5, 2.0))
