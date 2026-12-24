class_name GothicBlock
extends CityBlock
## Старый город: фахверковые дома с острыми крышами и башенками.

## Черепица: бордовая и сизая.
const TILES: Array[Color] = [Color(0.13, 0.07, 0.09), Color(0.075, 0.085, 0.13)]


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("cobbles", CityKit.Ground.COBBLES, Color(0.19, 0.17, 0.2)))


func build(kit: CityKit, center: Vector3) -> void:
	for at in _corners(center):
		if kit.rng.randf() < 0.25:
			_tower_house(kit, at)
		else:
			_house(kit, at)
	if kit.rng.randf() < 0.6:
		CityProps.barrel(kit, center + Vector3(0.6, 0, 9.5))
		CityProps.crate(kit, center + Vector3(-0.6, 0, 10.4), 0.9)


func _tiles(kit: CityKit, index: int) -> String:
	return kit.flat("tiles%d" % index, TILES[index], 0.85)


func _house(kit: CityKit, at: Vector3) -> void:
	var rng := kit.rng
	var size := Vector3(
		rng.randf_range(7.6, 9.0), rng.randf_range(6.5, 11.0), rng.randf_range(7.6, 9.0)
	)
	var turn := PI * 0.5 * (rng.randi() % 2)
	var tiles := _tiles(kit, rng.randi() % TILES.size())
	kit.box(at + Vector3.UP * size.y * 0.5, size, kit.random_facade(CityKit.Facade.GOTHIC))
	var tall := rng.randf_range(5.0, 7.5)
	var plan := size if turn == 0.0 else Vector3(size.z, size.y, size.x)
	var roof := Vector3(plan.x + 1.0, tall, plan.z + 1.0)
	kit.gable(at + Vector3.UP * (size.y + tall * 0.5), roof, tiles, Vector3(0, turn, 0))
	var brick := kit.flat("chimney", Color(0.2, 0.11, 0.1), 0.95)
	var pipe := (
		at + Vector3(rng.randf_range(-2.0, 2.0), size.y + tall * 0.75, rng.randf_range(-2, 2))
	)
	kit.box(pipe, Vector3(0.9, tall * 0.9, 0.9), brick, false)
	_lantern(kit, at + Vector3(size.x * 0.5 + 0.3, 3.0, 0))


func _tower_house(kit: CityKit, at: Vector3) -> void:
	var height := kit.rng.randf_range(12.0, 18.0)
	var tiles := _tiles(kit, 0)
	kit.box(
		at + Vector3.UP * height * 0.5,
		Vector3(6.5, height, 6.5),
		kit.random_facade(CityKit.Facade.GOTHIC)
	)
	kit.box(
		at + Vector3.UP * height,
		Vector3(7.6, 0.7, 7.6),
		kit.flat("trim", Color(0.24, 0.21, 0.24), 0.85),
		false
	)
	kit.pyramid(at + Vector3.UP * (height + 5.0), 5.2, 9.5, tiles)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			kit.cone(at + Vector3(x * 3.4, height + 1.8, z * 3.4), 0.6, 3.0, tiles)


func _lantern(kit: CityKit, at: Vector3) -> void:
	kit.box(at, Vector3(0.3, 0.45, 0.3), kit.glow("lantern", Color(1.0, 0.6, 0.25)), false)
	kit.pyramid(
		at + Vector3.UP * 0.35, 0.3, 0.3, kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	)
