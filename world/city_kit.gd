class_name CityKit
extends RefCounted
## Набор «кирпичиков» для строителей кварталов.
## Детали одного квартала собираются в MultiMesh: все одноцветные вместе, остальные по материалам.
## Вдалеке круглые детали сменяются такими же, но с меньшим числом граней.

enum Facade { FLATS, GLASS, GOTHIC, BRICK }
enum Ground {
	ASPHALT, TILES, COBBLES, GRASS, SNOW, ICE, BASALT, LAVA, WATER, SAND, DIRT, MOSS, PLANKS
}

const ROUND_MESHES: Array[String] = ["sphere", "crown", "cylinder", "cone", "stalk"]
## Дальше этого от середины квартала круглые детали рисуются проще.
const DETAIL_DISTANCE := 52.0
const DETAIL_MARGIN := 4.0
## Детали мельче этого вдали не видны: их там и не рисуем.
const SMALL_SIZE := 0.75
const SMALL_DISTANCE := 70.0

var rng: RandomNumberGenerator

var _parent: Node3D
var _palette := CityPalette.new()
var _meshes: Dictionary[String, Mesh] = {}
## "сетка|материал|размер" -> Array[Transform3D]
var _batches := {}
## "сетка|материал|размер" -> имена материалов деталей, по порядку.
var _names := {}
var _body: StaticBody3D
## На столько метров кусок шире обычного квартала: дальние детали сменяются позже.
var _reach := 0.0


func _init(parent: Node3D, random: RandomNumberGenerator) -> void:
	_parent = parent
	rng = random


## Начинает новый кусок города. Всё до finish() попадёт в него.
func begin(reach := 0.0) -> void:
	_reach = reach
	_batches.clear()
	_names.clear()
	_body = StaticBody3D.new()


func finish() -> void:
	if _body.get_child_count() > 0:
		_parent.add_child(_body)
	else:
		_body.free()
	_palette.commit()
	for key: String in _batches:
		var mesh := key.get_slice("|", 0)
		var material := key.get_slice("|", 1)
		var near := _build_batch(key, mesh, material)
		if key.ends_with("|small"):
			near.visibility_range_end = SMALL_DISTANCE + _reach
			near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif mesh in ROUND_MESHES:
			var far := _build_batch(key, mesh + "_far", material)
			near.visibility_range_end = DETAIL_DISTANCE + _reach
			near.visibility_range_end_margin = DETAIL_MARGIN
			far.visibility_range_begin = DETAIL_DISTANCE + _reach
			far.visibility_range_begin_margin = DETAIL_MARGIN
			_simplify_shadow(near, far)


## Тень рисуется несколько раз за кадр, а граней в ней не видно: её отбрасывают простые детали.
func _simplify_shadow(near: MultiMeshInstance3D, far: MultiMeshInstance3D) -> void:
	var shade := MultiMeshInstance3D.new()
	shade.multimesh = far.multimesh
	shade.material_override = far.material_override
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shade.visibility_range_end = near.visibility_range_end
	near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_parent.add_child(shade)


## Узел, где стоит всё место.
func root() -> Node3D:
	return _parent


## Набор для подвижной части места: краски общие, а детали живут в своём узле.
## Преград у таких деталей нет. В конце нужно вызвать finish().
func moving(node: Node3D) -> CityKit:
	_parent.add_child(node)
	var kit := CityKit.new(node, rng)
	kit._palette = _palette
	kit.begin(SMALL_DISTANCE)
	return kit


func _build_batch(key: String, mesh: String, material: String) -> MultiMeshInstance3D:
	var transforms: Array = _batches[key]
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = material == CityPalette.PAINT
	multi.mesh = _mesh(mesh)
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i, transforms[i])
		if material == CityPalette.PAINT:
			multi.set_instance_custom_data(i, _palette.finish(_names[key][i]))
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = _palette.material(material)
	_parent.add_child(node)
	return node


# --- Формы ---


func box(
	at: Vector3, size: Vector3, material: String, solid := true, angles := Vector3.ZERO
) -> void:
	_put("box", at, size, material, angles)
	if solid:
		var shape := BoxShape3D.new()
		shape.size = size
		_collide(shape, at, angles)


## Готовый узел со своим поведением, например лава.
func attach(node: Node3D) -> void:
	_parent.add_child(node)


## Невидимая преграда для составных предметов.
func wall(at: Vector3, size: Vector3, angles := Vector3.ZERO) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_collide(shape, at, angles)


## Круглая балка между двумя точками.
func beam(from: Vector3, to: Vector3, radius: float, material: String) -> void:
	var dir := to - from if to.y > from.y else from - to
	var angles := Quaternion(Vector3.UP, dir.normalized()).get_euler()
	var size := Vector3(radius * 2, dir.length(), radius * 2)
	_put("cylinder", (from + to) * 0.5, size, material, angles)


## Диск на ребре: колесо или закруглённый верх плиты. turn поворачивает вокруг вертикали.
func disc(at: Vector3, radius: float, width: float, material: String, turn := 0.0) -> void:
	var angles := Vector3(0, turn, PI * 0.5)
	_put("cylinder", at, Vector3(radius * 2, width, radius * 2), material, angles)


func pyramid(at: Vector3, radius: float, height: float, material: String) -> void:
	_put("pyramid", at, Vector3(radius * 2, height, radius * 2), material, Vector3(0, PI * 0.25, 0))
	# Крышечки фонарей и столбов не мешают, а по кровле можно ходить.
	if radius > 1.0:
		var foot := radius * sqrt(0.5)
		_collide_roof(at, Vector3(foot * 2, height, foot * 2), 0.0, Vector3.ZERO)


func cylinder(at: Vector3, radius: float, height: float, material: String, solid := true) -> void:
	_put("cylinder", at, Vector3(radius * 2, height, radius * 2), material, Vector3.ZERO)
	if solid:
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		_collide(shape, at, Vector3.ZERO)


func cone(
	at: Vector3, radius: float, height: float, material: String, angles := Vector3.ZERO
) -> void:
	_put("cone", at, Vector3(radius * 2, height, radius * 2), material, angles)


func sphere(at: Vector3, size: Vector3, material: String, angles := Vector3.ZERO) -> void:
	var mesh := "crown" if _palette.is_leafy(material) else "sphere"
	_put(mesh, at, size, material, angles)


## Пологий холм, по которому можно ходить: дюна, сугроб, остров. size: ширина, высота, длина.
func mound(at: Vector3, size: Vector3, material: String) -> void:
	_put("sphere", at, Vector3(size.x, size.y * 2.0, size.z), material, Vector3.ZERO)
	var points := PackedVector3Array([Vector3.UP * size.y])
	for level: float in [0.0, 0.45, 0.8]:
		var wide := sqrt(1.0 - level * level) * 0.5
		for i in 12:
			var turn := TAU * i / 12.0
			points.append(
				Vector3(cos(turn) * wide * size.x, level * size.y, sin(turn) * wide * size.z)
			)
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	_collide(shape, at, Vector3.ZERO)


## Наклонная плита от точки к точке: пандус, сходни, скат. Верх плиты проходит через обе.
func ramp(from: Vector3, to: Vector3, width: float, material: String, thick := 0.3) -> void:
	var slope := _slope(from, to, thick)
	box(slope.origin, Vector3(width, thick, from.distance_to(to)), material, true, _angles(slope))


## Лестница: ступени только для вида, ведёт по ним невидимый скат.
## Иначе вампир застревал бы у каждой.
func stairs(from: Vector3, to: Vector3, width: float, material: String, step := 0.4) -> void:
	var count := maxi(int(absf(to.y - from.y) / step), 1)
	var flat := Vector3(to.x - from.x, 0, to.z - from.z)
	var turn := Vector3(0, atan2(flat.x, flat.z), 0)
	var deep := flat.length() / count
	var foot := minf(from.y, to.y)
	for i in count:
		var share := (i + 0.5) / count
		var tall := lerpf(from.y, to.y, (i + 1.0) / count) - foot
		var at := Vector3(lerpf(from.x, to.x, share), foot + tall * 0.5, lerpf(from.z, to.z, share))
		box(at, Vector3(width, tall, deep + 0.02), material, false, turn)
	var slope := _slope(from, to, 0.4)
	wall(slope.origin, Vector3(width, 0.4, from.distance_to(to)), _angles(slope))


## Полукруглая арка над проёмом. turn поворачивает её вокруг вертикали.
func arch(at: Vector3, radius: float, thick: float, material: String, turn := 0.0) -> void:
	var spin := Basis.from_euler(Vector3(0, turn, 0))
	var count := 9
	for i in count:
		var share := PI * (i + 0.5) / count
		var place := at + spin * Vector3(cos(share) * radius, sin(share) * radius, 0)
		var size := Vector3(thick, PI * radius / count * 1.12, thick)
		_put("box", place, size, material, (spin * Basis(Vector3.BACK, share)).get_euler())


## Положение плиты, верх которой идёт от точки к точке.
func _slope(from: Vector3, to: Vector3, thick: float) -> Transform3D:
	var facing := Basis.looking_at(from - to)
	return Transform3D(facing, (from + to) * 0.5 - facing.y * thick * 0.5)


func _angles(at: Transform3D) -> Vector3:
	return at.basis.get_euler()


## Стебель с листьями, сквозь который можно пройти.
func stalk(at: Vector3, height: float, material: String) -> void:
	var size := Vector3(minf(height, 2.0), height, minf(height, 2.0))
	_put("stalk", at, size, material, Vector3(0, rng.randf() * TAU, 0))


## Двускатная крыша. size: ширина, высота конька, длина.
func gable(at: Vector3, size: Vector3, material: String, angles := Vector3.ZERO) -> void:
	_put("prism", at, size, material, angles)
	_collide_roof(at, size, size.z, angles)


func light(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var node := OmniLight3D.new()
	node.position = at
	node.light_color = color
	node.light_energy = energy
	node.omni_range = reach
	node.distance_fade_enabled = true
	node.distance_fade_begin = 60.0
	_parent.add_child(node)


# --- Материалы ---


func flat(name: String, color: Color, roughness := 0.8, metallic := 0.0, shine := 0.0) -> String:
	return _palette.flat(name, color, roughness, metallic, shine)


func glow(name: String, color: Color, energy := 4.0) -> String:
	return _palette.glow(name, color, energy)


func facade(style: Facade, index: int) -> String:
	return _palette.facade(style, index)


func random_facade(style: Facade) -> String:
	return facade(style, rng.randi() % CityPalette.WALLS[style].size())


func masonry(name: String, color: Color) -> String:
	return _palette.masonry(name, color)


func foliage(name: String, color: Color) -> String:
	return _palette.foliage(name, color)


func sway(name: String, color: Color, tip: Color) -> String:
	return _palette.sway(name, color, tip)


func ground(name: String, style: Ground, color: Color) -> String:
	return _palette.ground(name, style, color)


func _put(mesh: String, at: Vector3, size: Vector3, material: String, angles: Vector3) -> void:
	var key := mesh + "|" + _palette.batch(material)
	if maxf(maxf(size.x, size.y), size.z) < SMALL_SIZE:
		key += "|small"
	if not _batches.has(key):
		_batches[key] = []
		_names[key] = []
	_names[key].append(material)
	var turned := Basis.from_euler(angles) * Basis.from_scale(size)
	_batches[key].append(Transform3D(turned, at))


## Скат крыши, по которому можно ходить. ridge: длина конька, 0 даёт пирамиду.
func _collide_roof(at: Vector3, size: Vector3, ridge: float, angles: Vector3) -> void:
	var half := size * 0.5
	var points := PackedVector3Array()
	for side: float in [-1.0, 1.0]:
		points.append(Vector3(half.x, -half.y, half.z * side))
		points.append(Vector3(-half.x, -half.y, half.z * side))
		points.append(Vector3(0, half.y, ridge * 0.5 * side))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	_collide(shape, at, angles)


func _collide(shape: Shape3D, at: Vector3, angles: Vector3) -> void:
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	collision.rotation = angles
	_body.add_child(collision)


func _mesh(name: String) -> Mesh:
	if not _meshes.has(name):
		_meshes[name] = _unit_mesh(name.trim_suffix("_far"), name.ends_with("_far"))
	return _meshes[name]


## Сетки единичного размера, нужный размер задаёт масштаб.
func _unit_mesh(name: String, far: bool) -> Mesh:
	match name:
		"cylinder", "cone", "pyramid":
			var round_mesh := CylinderMesh.new()
			round_mesh.top_radius = 0.5 if name == "cylinder" else 0.0
			round_mesh.bottom_radius = 0.5
			round_mesh.height = 1.0
			round_mesh.radial_segments = 4 if name == "pyramid" else (7 if far else 12)
			round_mesh.rings = 1
			return round_mesh
		"sphere":
			return _ball(10 if far else 20)
		"crown":
			return _ball(8 if far else 12)
		"stalk":
			return Plants.stalk(Plants.FAR_LEAVES if far else Plants.LEAVES)
		"prism":
			var prism := PrismMesh.new()
			prism.size = Vector3.ONE
			return prism
	return BoxMesh.new()


func _ball(segments: int) -> SphereMesh:
	var ball := SphereMesh.new()
	ball.radial_segments = segments
	ball.rings = segments / 2
	return ball
