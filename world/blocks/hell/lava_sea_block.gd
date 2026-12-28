class_name LavaSeaBlock
extends HellBlock
## Лавовое озеро на четыре квартала: каменные острова, мосты из цепей
## и череп-крепость, в пасти которого бьёт источник крови.

const HOLE := Vector2(50.0, 50.0)
const ISLANDS := 26


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [Vector3(28, 0.1, 0), Vector3(-28, 0.1, 0), Vector3(0, 0.1, 28), Vector3(0, 0.1, -28)]


func foundation(kit: CityKit, center: Vector3, street: String) -> void:
	Basin.dig(kit, center, Vector2(span()) * PITCH, HOLE, street, HellProps.rock(kit))


func ground(_kit: CityKit, _center: Vector3) -> void:
	pass


func build(kit: CityKit, center: Vector3) -> void:
	var rock := HellProps.rock(kit)
	Basin.fill(kit, center, HOLE, kit.ground("lava", CityKit.Ground.LAVA, Color(1.0, 0.25, 0.03)))
	kit.attach(LavaPool.new().spread(center + Vector3.DOWN * 0.15, HOLE))
	kit.cylinder(center, 9.5, 2.4, rock)
	_fortress(kit, center + Vector3.UP * 1.2)
	for turn in 4:
		var spin := Basis.from_euler(Vector3(0, turn * PI * 0.5, 0))
		_causeway(kit, center, spin, rock)
	for i in ISLANDS:
		var turn := i * 2.4
		var away := 11.5 + sqrt(float(i) / ISLANDS) * 12.0
		var at := center + Vector3(cos(turn), 0, sin(turn)) * away
		if absf(at.x - center.x) < 3.5 or absf(at.z - center.z) < 3.5:
			continue
		var height := kit.rng.randf_range(1.3, 3.6)
		kit.cylinder(
			at + Vector3.UP * (height * 0.5 - 0.9), kit.rng.randf_range(1.1, 2.0), height, rock
		)
		if i % 4 == 0:
			HellProps.spire(kit, at + Vector3.UP * (height - 1.0), 0.8, 6.0)
	for spot: Vector3 in [Vector3(16, 0, 16), Vector3(-17, 0, 14), Vector3(-15, 0, -17)]:
		var accent := Color(1.0, 0.8, 0.25)
		kit.attach(Geyser.create(center + spot, Matter.Kind.FIRE, HellProps.FIRE, accent, 14.0))
	kit.light(center + Vector3(0, 4, 18), HellProps.FIRE, 5.0, 26.0)
	kit.light(center + Vector3(0, 4, -18), HellProps.FIRE, 5.0, 26.0)


## Гряда плит от берега к острову: между ними приходится прыгать.
func _causeway(kit: CityKit, center: Vector3, spin: Basis, rock: String) -> void:
	for i in 5:
		var at := center + spin * Vector3(kit.rng.randf_range(-0.5, 0.5), -0.35, 11.6 + i * 3.1)
		var size := Vector3(3.8, 1.1, 2.3)
		kit.box(at, size, rock, true, spin.get_euler() + Vector3(0, kit.rng.randf() * 0.3, 0))
	for side: float in [-1.0, 1.0]:
		var post := center + spin * Vector3(3.2 * side, 0, 25.6)
		kit.cone(post + Vector3.UP * 2.4, 0.7, 5.6, rock)
		var far := center + spin * Vector3(3.2 * side, 3.4, 8.8)
		HellProps.chain(kit, post + Vector3.UP * 4.0, far)


## Череп, в который можно войти. Смотрит на юг.
func _fortress(kit: CityKit, at: Vector3) -> void:
	var bone := HellProps.bone(kit)
	var dark := kit.flat("socket", Color(0.01, 0.0, 0.0), 1.0)
	var skull := at + Vector3(0, 0, -1.5)
	for side: float in [-1.0, 1.0]:
		kit.box(skull + Vector3(4.6 * side, 2.2, 0), Vector3(1.6, 4.4, 8.0), bone)
		kit.sphere(skull + Vector3(2.4 * side, 6.4, 3.3), Vector3(3.0, 3.0, 2.6), dark)
		kit.sphere(skull + Vector3(2.4 * side, 6.3, 4.2), Vector3.ONE * 1.1, HellProps.fire(kit))
		var root := skull + Vector3(3.6 * side, 9.6, -1.0)
		var bend := skull + Vector3(8.6 * side, 12.5, 0.5)
		kit.beam(root, bend, 1.0, bone)
		kit.cone(
			bend + Vector3(0.6 * side, 2.6, 0.6), 0.95, 6.4, bone, Vector3(0.2, 0, -0.25 * side)
		)
	kit.box(skull + Vector3(0, 2.2, -4.4), Vector3(10.6, 4.4, 1.4), bone)
	kit.sphere(skull + Vector3(0, 7.4, -0.6), Vector3(11.5, 9.0, 11.0), bone)
	kit.wall(skull + Vector3(0, 7.6, -0.6), Vector3(9.0, 6.4, 8.6))
	kit.cone(skull + Vector3(0, 5.0, 4.9), 0.9, 1.7, dark)
	for i in 6:
		var tooth := skull + Vector3(-3.0 + i * 1.2, 3.9, 4.0)
		kit.cone(tooth, 0.42, 1.7, bone, Vector3(PI, 0, 0))
	kit.attach(BloodSpring.create(at + Vector3(0, 0.12, -1.5), 2.6))
