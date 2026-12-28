class_name ObeliskBlock
extends DesertBlock
## Площадь обелиска со стражами и источником крови. Здесь начинается игра.


func build(kit: CityKit, center: Vector3) -> void:
	_slabs(kit, center, 21.0)
	var middle := center + Vector3(0, 0, -5.5)
	var stone := DesertProps.stone(kit)
	kit.cylinder(middle + Vector3.UP * 0.3, 4.0, 0.6, stone)
	DesertProps.obelisk(kit, middle + Vector3.UP * 0.5, 15.0)
	kit.attach(BloodSpring.create(middle + Vector3.UP * 0.64, 3.5))
	for side: float in [-1.0, 1.0]:
		DesertProps.jackal(kit, center + Vector3(8.5 * side, 0, -8.0), 0.0, 1.5)
		DesertProps.jackal(kit, center + Vector3(8.5 * side, 0, 1.0), -PI * 0.5 * side, 1.2)
		DesertProps.torch(kit, center + Vector3(5.6 * side, 0, -1.4), 2.6)
		DesertProps.palm(kit, center + Vector3(10.0 * side, 0, 7.6), 8.0)
	_drift(kit, center, 4)
