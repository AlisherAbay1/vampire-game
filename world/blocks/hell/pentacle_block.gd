class_name PentacleBlock
extends HellBlock
## Площадь с пылающей пентаграммой. Здесь начинается игра.

const RADIUS := 8.0


func build(kit: CityKit, center: Vector3) -> void:
	var fire := kit.glow("rune", Color(1.0, 0.12, 0.05), 3.0)
	for i in 5:
		var from := TAU * i / 5.0
		var to := TAU * (i + 2) / 5.0
		_line(kit, center + _on_circle(from), center + _on_circle(to), fire)
		HellProps.brazier(kit, center + _on_circle(from) * 1.22, 1.8)
	for i in 40:
		var turn := TAU * i / 40.0
		_line(kit, center + _on_circle(turn), center + _on_circle(turn + TAU / 40.0), fire)
	var rim := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	kit.cylinder(center + Vector3.UP * 0.06, 2.9, 0.12, rim, false)
	kit.attach(BloodSpring.create(center + Vector3.UP * 0.16, 2.4))
	kit.light(center + Vector3.UP * 2.0, Color(1.0, 0.15, 0.08), 3.0, 16.0)


func _on_circle(turn: float) -> Vector3:
	return Vector3(sin(turn), 0, -cos(turn)) * RADIUS


func _line(kit: CityKit, from: Vector3, to: Vector3, material: String) -> void:
	var size := Vector3(0.22, 0.03, from.distance_to(to))
	var turn := atan2(to.x - from.x, to.z - from.z)
	kit.box((from + to) * 0.5 + Vector3.UP * 0.07, size, material, false, Vector3(0, turn, 0))
