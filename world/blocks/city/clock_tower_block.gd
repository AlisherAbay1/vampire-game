class_name ClockTowerBlock
extends CityBlock
## Часовая башня: вокруг неё вьётся подъём до самого колокола, где бьёт источник крови.

const HALF := 4.5
const HEIGHT := 30.0
const RAMP := 2.4
const FACE := 3.2


func build(kit: CityKit, center: Vector3) -> void:
	var stone := kit.flat("stone", Color(0.3, 0.28, 0.33))
	var walls := kit.facade(CityKit.Facade.GOTHIC, 1)
	kit.box(center + Vector3.UP * HEIGHT * 0.5, Vector3(HALF * 2, HEIGHT, HALF * 2), walls)
	CityProps.spiral(kit, center, HALF, HEIGHT, 7, RAMP, stone)
	var deck := center + Vector3.UP * HEIGHT
	kit.box(deck + Vector3.UP * 0.2, Vector3(HALF * 2 + 1.2, 0.4, HALF * 2 + 1.2), stone)
	for turn in 4:
		var spin := Basis.from_euler(Vector3(0, turn * PI * 0.5, 0))
		_face(kit, center + spin * Vector3(0, HEIGHT - 5.0, HALF + 0.12), turn * PI * 0.5)
		var post := deck + spin * Vector3(HALF - 0.6, 3.4, HALF - 0.6)
		kit.box(post, Vector3(1.0, 6.4, 1.0), stone)
	kit.box(deck + Vector3.UP * 6.9, Vector3(HALF * 2 + 0.8, 0.8, HALF * 2 + 0.8), stone)
	kit.pyramid(deck + Vector3.UP * 12.0, 6.6, 9.6, kit.flat("tiles0", GothicBlock.TILES[0], 0.85))
	_bell(kit, deck + Vector3.UP * 4.9)
	kit.cylinder(deck + Vector3.UP * 0.55, 1.9, 0.5, stone, false)
	kit.attach(BloodSpring.create(deck + Vector3.UP * 0.82, 1.6))


## Светящийся циферблат, стрелки которого идут на глазах.
func _face(kit: CityKit, at: Vector3, turn: float) -> void:
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var glass := kit.glow("clock_face", Color(1.0, 0.86, 0.55), 1.5)
	var iron := kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	kit.disc(at, FACE + 0.3, 0.1, iron, turn + PI * 0.5)
	kit.disc(at + spin * Vector3(0, 0, 0.06), FACE, 0.12, glass, turn + PI * 0.5)
	for hour in 12:
		var share := TAU * hour / 12.0
		var mark := Vector3(sin(share), cos(share), 0) * FACE * 0.84
		kit.box(
			at + spin * (mark + Vector3(0, 0, 0.14)),
			Vector3(0.16, 0.62, 0.05),
			iron,
			false,
			(spin * Basis(Vector3.BACK, -share)).get_euler()
		)
	for hand: Array in [[2.6, 0.16, -0.32], [1.7, 0.26, -0.027]]:
		var node := Spinner.create(at + spin * Vector3(0, 0, 0.2), Vector3(0, 0, hand[2]))
		node.rotation.y = turn
		var part := kit.moving(node)
		part.box(Vector3(0, hand[0] * 0.42, 0), Vector3(hand[1], hand[0], 0.06), iron, false)
		part.finish()


func _bell(kit: CityKit, at: Vector3) -> void:
	var bronze := kit.flat("bronze", Color(0.45, 0.28, 0.1), 0.35, 0.8)
	kit.beam(at + Vector3(-3.6, 1.9, 0), at + Vector3(3.6, 1.9, 0), 0.18, bronze)
	kit.sphere(at + Vector3.UP * 0.9, Vector3(2.0, 2.0, 2.0), bronze)
	kit.cone(at, 1.5, 2.6, bronze)
	kit.sphere(at + Vector3.DOWN * 1.35, Vector3.ONE * 0.7, bronze)
