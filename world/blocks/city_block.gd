class_name CityBlock
extends RefCounted
## Базовый строитель квартала. Наследники решают, что стоит внутри.
## Большая постройка занимает несколько клеток вместе с улицами между ними.

const SIZE := 24.0
const STREET := 12.0
const PITCH := SIZE + STREET


## Сколько клеток карты занимает квартал: на восток и на юг.
func span() -> Vector2i:
	return Vector2i.ONE


## Ширина и длина квартала без улиц вокруг.
func area() -> Vector2:
	return Vector2(span()) * PITCH - Vector2.ONE * STREET


## Земля под кварталом и половиной улиц вокруг него.
func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	var plan := Vector2(span()) * PITCH
	kit.box(center + Vector3.DOWN * 0.5, Vector3(plan.x, 1, plan.y), street)


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("sidewalk", CityKit.Ground.TILES, Color(0.2, 0.19, 0.23)))


func build(_kit: CityKit, _center: Vector3) -> void:
	pass


## Где внутри большого квартала могут появляться враги, от его середины.
func open_points() -> Array[Vector3]:
	return []


func lamp_color() -> Color:
	return Color(1.0, 0.68, 0.36)


func lamp(kit: CityKit, at: Vector3) -> void:
	CityProps.lamp(kit, at, lamp_color())


func _pave(kit: CityKit, center: Vector3, material: String) -> void:
	var size := area()
	kit.box(center + Vector3(0, 0.02, 0), Vector3(size.x, 0.04, size.y), material, false)
	var curb := kit.flat("curb", Color(0.27, 0.26, 0.3), 0.9)
	for side: float in [-0.5, 0.5]:
		var x := side * (size.x - 0.2)
		var z := side * (size.y - 0.2)
		kit.box(center + Vector3(x, 0.05, 0), Vector3(0.2, 0.1, size.y), curb, false)
		kit.box(center + Vector3(0, 0.05, z), Vector3(size.x, 0.1, 0.2), curb, false)


## Четыре места под дома, между ними остаются переулки.
func _corners(center: Vector3) -> Array[Vector3]:
	var places: Array[Vector3] = []
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			places.append(center + Vector3(x, 0, z) * SIZE * 0.2375)
	return places


## Ограда по периметру с воротами посередине каждой стороны.
func _fence_around(kit: CityKit, center: Vector3, gate := 5.0) -> void:
	var edge := SIZE * 0.5 - 0.6
	for turn in 4:
		var spin := Basis.from_euler(Vector3(0, turn * PI * 0.5, 0))
		for side: float in [-1.0, 1.0]:
			var from := center + spin * Vector3(gate * 0.5 * side, 0, edge)
			var to := center + spin * Vector3(edge * side, 0, edge)
			CityProps.fence(kit, from, to)
			var post := kit.flat("stone", Color(0.3, 0.28, 0.33))
			kit.box(from + Vector3.UP * 1.2, Vector3(0.6, 2.4, 0.6), post)
			kit.sphere(from + Vector3.UP * 2.6, Vector3.ONE * 0.6, post)
