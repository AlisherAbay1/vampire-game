class_name DragonLakeBlock
extends SnowBlock
## Замёрзшее озеро на четыре квартала. Из льда выходит окаменевший дракон:
## по его хребту можно пробежать над водой.

const ICE := Color(0.2, 0.42, 0.58)
const COILS := 46
const HALF := 26.0


func span() -> Vector2i:
	return Vector2i(2, 2)


func open_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for i in 6:
		var turn := TAU * i / 6.0
		points.append(Vector3(cos(turn) * 21.0, 0.1, sin(turn) * 21.0))
	return points


func build(kit: CityKit, center: Vector3) -> void:
	var ice := kit.ground("pond_ice", CityKit.Ground.ICE, ICE)
	kit.cylinder(center + Vector3.UP * 0.05, HALF, 0.06, ice, false)
	var shell := kit.flat("dragon_ice", Color(0.42, 0.66, 0.85), 0.12, 0.25)
	var ridge := kit.flat("dragon_ridge", Color(0.72, 0.86, 0.95), 0.3)
	for i in COILS:
		_vertebra(kit, center, i, shell, ridge)
	_head(kit, center + _path(1.0), shell, ridge)
	for i in 26:
		var turn := TAU * i / 26.0
		var at := center + Vector3(cos(turn), 0, sin(turn)) * (HALF + 1.4)
		var size := kit.rng.randf_range(1.6, 3.4)
		kit.sphere(at, Vector3(size * 1.4, size * 0.7, size), SnowProps.snow(kit))
	for i in 14:
		var turn := kit.rng.randf() * TAU
		var away := kit.rng.randf_range(12.0, 24.0)
		var at := center + Vector3(cos(turn), 0, sin(turn)) * away
		kit.cone(at + Vector3.UP * 0.8, 0.5, kit.rng.randf_range(1.6, 3.4), ridge)
	for side: float in [-1.0, 1.0]:
		SnowProps.torii(kit, center + Vector3(0, 0, 27.5 * side), 1.3)
		for depth: float in [-1.0, 1.0]:
			SnowProps.pine(kit, center + Vector3(26.0 * side, 0, 25.0 * depth), 10.0)
			SnowProps.pine(kit, center + Vector3(22.5 * side, 0, 27.5 * depth), 7.5)
	kit.light(center + Vector3.UP * 5.0, Color(0.45, 0.8, 1.0), 4.0, 30.0)


## Тело идёт кольцом и трижды выныривает изо льда. share: от хвоста до головы.
func _path(share: float) -> Vector3:
	var turn := share * TAU * 0.92
	var wave := sin(share * PI * 6.0 - PI * 0.5)
	var rise := wave * 5.0 + 1.5 if share < 0.95 else 6.5
	return Vector3(cos(turn) * 15.0, rise, sin(turn) * 15.0)


func _vertebra(kit: CityKit, center: Vector3, index: int, shell: String, ridge: String) -> void:
	var share := float(index) / COILS
	var from := center + _path(share)
	var to := center + _path(float(index + 1) / COILS)
	var girth := lerpf(0.7, 1.9, minf(share * 2.4, 1.0))
	if maxf(from.y, to.y) < -girth:
		return
	kit.beam(from, to, girth, shell)
	kit.sphere(to, Vector3.ONE * girth * 2.1, shell)
	kit.cone(from + Vector3.UP * girth * 1.1, girth * 0.4, girth * 1.5, ridge)
	var way := Basis.looking_at(to - from).get_euler()
	kit.wall((from + to) * 0.5, Vector3(girth * 1.5, girth * 1.6, from.distance_to(to) + 0.4), way)


func _head(kit: CityKit, at: Vector3, shell: String, ridge: String) -> void:
	var eye := kit.glow("dragon_eye", Color(0.4, 0.95, 1.0), 5.0)
	kit.sphere(at, Vector3(4.2, 3.6, 4.6), shell)
	kit.box(at + Vector3(0, -0.2, -3.0), Vector3(2.6, 1.3, 4.2), shell)
	kit.box(at + Vector3(0, -1.7, -2.6), Vector3(2.2, 0.6, 3.6), shell, true, Vector3(0.28, 0, 0))
	for side: float in [-1.0, 1.0]:
		kit.sphere(at + Vector3(1.5 * side, 0.8, -1.7), Vector3.ONE * 0.7, eye)
		kit.beam(at + Vector3(1.0 * side, 1.4, 0), at + Vector3(2.8 * side, 5.0, 3.0), 0.32, ridge)
		kit.beam(at + Vector3(2.0 * side, 3.4, 1.7), at + Vector3(3.9 * side, 4.4, 1.0), 0.2, ridge)
		kit.beam(
			at + Vector3(1.0 * side, -0.4, -4.8), at + Vector3(4.2 * side, -1.8, -6.6), 0.09, ridge
		)
		for i in 4:
			var tooth := at + Vector3(1.0 * side, -1.05, -4.8 + i * 0.9)
			kit.cone(tooth, 0.18, 0.8, ridge, Vector3(PI, 0, 0))
	kit.light(at + Vector3(0, 0.5, -4.0), Color(0.4, 0.95, 1.0), 4.0, 14.0)
