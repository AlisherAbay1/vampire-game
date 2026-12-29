class_name Crystals
extends MultiMeshInstance3D
## Роща ледяных кристаллов: встаёт от середины к краям и осыпается.

const RISE := 0.12
## Сколько секунд холод добирается до края.
const REACH_TIME := 0.45

var stay := 1.8

var _time := 0.0
var _delays: PackedFloat32Array = []
var _places: Array[Transform3D] = []


static func grow(parent: Node, at: Vector3, color: Color, radius: float, amount: int) -> void:
	var grove := Crystals.new()
	grove.material_override = FxMaterials.ice(color)
	grove.multimesh = MultiMesh.new()
	grove.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	grove.multimesh.mesh = FxMaterials.spike()
	parent.add_child(grove)
	grove.global_position = at
	grove._scatter(radius, amount)


func _scatter(radius: float, amount: int) -> void:
	for i in amount:
		var share := sqrt((i + 1.0) / amount)
		var dir := Vector3.FORWARD.rotated(Vector3.UP, i * 2.4 + randf() * 0.5)
		var spot := dir * share * radius
		# Вокруг самого вампира чисто, иначе лёд закрыл бы обзор.
		if spot.length() < FxMaterials.VIEW_GAP * 1.6:
			continue
		var tall := randf_range(0.5, 1.7) * (0.8 + share * 0.7)
		var lean := Basis(dir.cross(Vector3.UP), randf_range(-0.55, 0.1))
		var size := Vector3(tall * 0.34, tall, tall * 0.34)
		_places.append(Transform3D(lean * Basis.from_scale(size), spot + Vector3.UP * tall * 0.4))
		_delays.append(share * REACH_TIME)
	multimesh.instance_count = _places.size()
	_pose()


func _process(delta: float) -> void:
	_time += delta
	if _time > stay + REACH_TIME + 0.5:
		queue_free()
		return
	# Пока роща стоит, двигать нечего.
	if _time < REACH_TIME + RISE + 0.1 or _time > stay:
		_pose()


func _pose() -> void:
	for i in _places.size():
		var up := clampf((_time - _delays[i]) / RISE, 0.001, 1.0)
		var down := clampf((_time - stay - _delays[i]) / 0.4, 0.0, 0.999)
		var place := _places[i]
		var share := up * (1.0 - down)
		place.origin.y *= share * 2.0 - 1.0
		multimesh.set_instance_transform(i, place.scaled_local(Vector3(share, share, share)))
