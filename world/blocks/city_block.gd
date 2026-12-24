class_name CityBlock
extends RefCounted
## Базовый строитель квартала. Наследники решают, что стоит внутри.

const SIZE := 24.0


func build(_kit: CityKit, _center: Vector3) -> void:
	pass


func ground(kit: CityKit, center: Vector3) -> void:
	kit.box(
		center + Vector3(0, 0.02, 0),
		Vector3(SIZE, 0.04, SIZE),
		kit.flat("sidewalk", Color(0.2, 0.19, 0.22), 0.9),
		false
	)
