class_name ResidentialBlock
extends CityBlock
## Жилой квартал: дома с балконами, магазинами внизу и баками на крышах.

const SHOP_COLORS: Array[Color] = [
	Color(1.0, 0.3, 0.2), Color(0.3, 0.8, 1.0), Color(1.0, 0.75, 0.25), Color(0.5, 1.0, 0.5)
]


func build(kit: CityKit, center: Vector3) -> void:
	for at in _corners(center):
		if kit.rng.randf() < 0.1:
			CityProps.tree(kit, at, 5.0)
			CityProps.bench(kit, at + Vector3(2, 0, 0), PI * 0.5)
		else:
			_house(kit, at, (at - center).sign())


func _house(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var rng := kit.rng
	var size := Vector3(
		rng.randf_range(8.0, 9.4), rng.randf_range(9.0, 26.0), rng.randf_range(8.0, 9.4)
	)
	var trim := kit.flat("trim", Color(0.24, 0.21, 0.24), 0.85)
	var roof := kit.flat("roof", Color(0.06, 0.055, 0.075), 0.9)
	kit.box(at + Vector3.UP * size.y * 0.5, size, kit.random_facade(CityKit.Facade.FLATS))
	kit.box(
		at + Vector3.UP * (size.y + 0.2),
		size * Vector3(1, 0, 1) + Vector3(0.7, 0.5, 0.7),
		trim,
		false
	)
	kit.box(
		at + Vector3.UP * (size.y + 0.7),
		size * Vector3(1, 0, 1) + Vector3(0.1, 0.6, 0.1),
		roof,
		false
	)
	_balconies(kit, at, size, out)
	_shop(kit, at, size, out)
	if rng.randf() < 0.6:
		var tank := at + Vector3(rng.randf_range(-2, 2), size.y + 2.6, rng.randf_range(-2, 2))
		kit.cylinder(tank, 1.1, 2.0, kit.flat("wood", Color(0.22, 0.13, 0.08), 0.8), false)
		kit.cone(tank + Vector3.UP * 1.4, 1.25, 0.8, roof)
		for side: float in [-0.7, 0.7]:
			kit.box(tank + Vector3(side, -1.5, 0), Vector3(0.12, 1.2, 1.4), roof, false)


func _balconies(kit: CityKit, at: Vector3, size: Vector3, out: Vector3) -> void:
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	var slab := kit.flat("trim", Color(0.24, 0.21, 0.24), 0.85)
	var floors := int((size.y - 4.0) / 2.9)
	for i in range(1, floors):
		if kit.rng.randf() < 0.45:
			continue
		var side := kit.rng.randf_range(-2.0, 2.0)
		var place := at + Vector3(out.x * (size.x * 0.5 + 0.5), 0.8 + i * 2.9, side)
		kit.box(place, Vector3(1.0, 0.14, 2.6), slab, false)
		kit.box(place + Vector3(out.x * 0.47, 0.95, 0), Vector3(0.05, 0.06, 2.6), iron, false)
		for k in 8:
			var bar := place + Vector3(out.x * 0.47, 0.48, -1.27 + k * 0.363)
			kit.box(bar, Vector3(0.04, 0.95, 0.04), iron, false)


func _shop(kit: CityKit, at: Vector3, size: Vector3, out: Vector3) -> void:
	if kit.rng.randf() < 0.35:
		return
	var index := kit.rng.randi() % SHOP_COLORS.size()
	var color := SHOP_COLORS[index]
	var front := at + Vector3(0, 0, out.z * size.z * 0.5)
	var wide := size.x * 0.75
	var awning := kit.flat("awning%d" % index, color.darkened(0.55), 0.9)
	var window := kit.glow("shop%d" % index, color.lerp(Color(1, 0.85, 0.6), 0.6), 0.9)
	kit.box(front + Vector3(0, 1.35, out.z * 0.04), Vector3(wide, 1.7, 0.1), window, false)
	kit.box(
		front + Vector3(0, 2.75, out.z * 0.7),
		Vector3(wide + 0.4, 0.1, 1.5),
		awning,
		false,
		Vector3(out.z * 0.35, 0, 0)
	)
	kit.box(
		front + Vector3(0, 3.5, out.z * 0.08),
		Vector3(wide * 0.8, 0.55, 0.14),
		kit.glow("sign%d" % index, color, 2.5),
		false
	)
	kit.light(front + Vector3(0, 2.2, out.z * 1.6), color, 1.4, 8.0)
