class_name ColossusBlock
extends HellBlock
## Демон-исполин на четыре квартала: выбрался из земли по грудь, да так и окаменел.
## По рукам можно взойти до самых рогов.


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	return [Vector3(0, 0.1, 22), Vector3(-24, 0.1, 24), Vector3(24, 0.1, 24), Vector3(0, 0.1, -26)]


func build(kit: CityKit, center: Vector3) -> void:
	var rock := HellProps.rock(kit)
	var hide := kit.flat("colossus", Color(0.21, 0.09, 0.08), 0.75, 0.1)
	var at := center + Vector3(0, 0, -6.0)
	kit.sphere(at + Vector3.UP * 5.0, Vector3(26, 24, 16), hide)
	kit.wall(at + Vector3.UP * 5.0, Vector3(20, 14, 11))
	for i in 6:
		var rib := at + Vector3(0, 9.0 - i * 1.6, 7.6 + i * 0.1)
		kit.box(rib, Vector3(12.0 - i, 0.35, 0.6), HellProps.fire(kit), false)
	for side: float in [-1.0, 1.0]:
		_arm(kit, at, side, hide, rock)
	_head(kit, at + Vector3(0, 17.5, 3.0), hide, rock)
	for i in 20:
		var turn := TAU * i / 20.0
		var out := Vector3(cos(turn) * 17.0, 0, sin(turn) * 11.0)
		HellProps.spire(kit, at + out, 1.3, kit.rng.randf_range(3.0, 7.0))
	for side: float in [-1.0, 1.0]:
		HellProps.brazier(kit, center + Vector3(9.0 * side, 0, 25.0), 3.6)
		for i in 3:
			HellProps.skull(kit, center + Vector3((14 + i * 4) * side, 0, 22 + i), 1.6, i * 0.7)


## Плечо, локоть и ладонь, упёртая в землю.
func _arm(kit: CityKit, at: Vector3, side: float, hide: String, rock: String) -> void:
	var shoulder := at + Vector3(12.0 * side, 11.5, 1.0)
	var elbow := at + Vector3(20.0 * side, 9.0, 11.0)
	var wrist := at + Vector3(12.5 * side, 1.6, 22.0)
	kit.sphere(shoulder, Vector3(9, 8, 9), hide)
	for part: Array in [[shoulder, elbow, 2.6], [elbow, wrist, 2.1]]:
		var from: Vector3 = part[0]
		var to: Vector3 = part[1]
		kit.beam(from, to, part[2], hide)
		var girth: float = part[2] * 1.6
		var way := Basis.looking_at(to - from).get_euler()
		kit.wall((from + to) * 0.5, Vector3(girth, girth, from.distance_to(to)), way)
	kit.sphere(elbow, Vector3.ONE * 5.4, hide)
	kit.cone(elbow + Vector3(2.0 * side, 2.0, 1.0), 1.0, 5.0, rock, Vector3(0.3, 0, -0.9 * side))
	kit.mound(wrist + Vector3(0, -1.6, 1.0), Vector3(7.0, 2.8, 7.0), hide)
	for i in 4:
		var knuckle := wrist + Vector3((-2.4 + i * 1.6) * 1.1, 0.2, 3.4)
		var tip := knuckle + Vector3(-0.6 + i * 0.4, -1.5, 3.4)
		kit.beam(knuckle, tip, 0.75, hide)
		kit.cone(tip + Vector3(0, -0.2, 0.7), 0.6, 2.4, rock, Vector3(PI * 0.5 + 0.35, 0, 0))
	kit.wall(wrist + Vector3(0, -0.8, 5.2), Vector3(7.0, 1.8, 4.0))


func _head(kit: CityKit, at: Vector3, hide: String, rock: String) -> void:
	var fire := HellProps.fire(kit)
	kit.sphere(at, Vector3(9.5, 10.5, 9.5), hide)
	kit.wall(at, Vector3(7.4, 8.4, 7.4))
	kit.box(at + Vector3(0, 1.9, 4.2), Vector3(8.0, 1.3, 1.6), hide, false, Vector3(0.35, 0, 0))
	kit.box(at + Vector3(0, -4.2, 3.6), Vector3(5.6, 2.4, 4.0), hide)
	kit.sphere(at + Vector3(0, -2.3, 4.0), Vector3(4.6, 1.8, 2.4), fire)
	for i in 5:
		var tooth := at + Vector3(-1.8 + i * 0.9, -2.0, 5.1)
		kit.cone(tooth, 0.34, 1.6, HellProps.bone(kit), Vector3(PI, 0, 0))
	for side: float in [-1.0, 1.0]:
		kit.sphere(at + Vector3(2.0 * side, 0.9, 4.4), Vector3(1.9, 1.0, 1.2), fire)
		var root := at + Vector3(3.4 * side, 3.6, 0)
		var bend := at + Vector3(9.0 * side, 6.5, 1.5)
		var tip := at + Vector3(10.5 * side, 12.5, 4.5)
		kit.beam(root, bend, 1.3, rock)
		kit.sphere(bend, Vector3.ONE * 2.5, rock)
		var way := Quaternion(Vector3.UP, (tip - bend).normalized()).get_euler()
		kit.cone((bend + tip) * 0.5, 1.2, bend.distance_to(tip) + 1.0, rock, way)
		kit.wall((root + bend) * 0.5, Vector3(6.0, 2.0, 2.0), Vector3(0, 0, 0.48 * side))
	kit.light(at + Vector3(0, 0, 8.0), HellProps.FIRE, 7.0, 30.0)
