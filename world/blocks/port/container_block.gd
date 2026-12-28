class_name ContainerBlock
extends PortBlock
## Контейнерная площадка: штабели разной высоты, по которым удобно прыгать.


func build(kit: CityKit, center: Vector3) -> void:
	for x in 4:
		for z in 3:
			var height := kit.rng.randi_range(0, 4)
			for level in height:
				var shift := Vector3(
					kit.rng.randf_range(-0.2, 0.2), 0, kit.rng.randf_range(-0.3, 0.3)
				)
				var spot := Vector3(-8.7 + x * 5.8, level * 2.6, -7.4 + z * 7.4)
				var turn := PI * 0.5 if level == 3 else 0.0
				PortProps.container(kit, center + spot + shift, turn)
	PortProps.barrels(kit, center + Vector3(0.2, 0, 3.7), 5)
