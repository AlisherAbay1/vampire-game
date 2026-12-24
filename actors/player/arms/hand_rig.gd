class_name HandRig
extends Node3D
## Модель одной кисти: пальцы сгибаются и растопыриваются.

const FINGERS := 4
## Свой слой: лампы на вампире светят на мир, но не слепят на его руках.
const LAYER := 1 << 1

## Пальцы: -0.5 растопырены, 0 расслаблены, 1 сжаты в кулак.
var curl := 0.0

var _skeleton: Skeleton3D
var _meshes: Array[MeshInstance3D] = []
var _side := 1.0
var _time := randf() * 10.0


## mirrored: левая рука из модели правой.
static func create(model: PackedScene, side: float, mirrored := false) -> HandRig:
	var rig := HandRig.new()
	rig._side = side
	var instance: Node3D = model.instantiate()
	if mirrored:
		instance.scale.x = -1.0
	rig.add_child(instance)
	for mesh: MeshInstance3D in instance.find_children("*", "MeshInstance3D", true, false):
		prepare(mesh)
		rig._meshes.append(mesh)
	rig._skeleton = instance.find_children("*", "Skeleton3D", true, false)[0]
	return rig


## То, что держат перед камерой, не бросает тень и не отсекается.
static func prepare(mesh: MeshInstance3D) -> void:
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.layers = LAYER
	mesh.extra_cull_margin = 2.0
	CreatureSkin.apply(mesh)


## Чужая природа поверх кожи, null возвращает обычную.
func wear(coat: ShaderMaterial) -> void:
	for mesh in _meshes:
		mesh.material_overlay = coat


func _process(delta: float) -> void:
	_time += delta
	for i in FINGERS:
		var idle := sin(_time * 1.4 + i * 0.7) * 0.05
		var bend := curl * (0.9 + 0.12 * i) + idle
		var spread := maxf(-curl, 0.0) * (i - 1.5) * 0.4 * _side
		_bend("finger%d" % i, Vector3(-bend, spread, 0))
		_bend("finger%db" % i, Vector3(-maxf(bend, -0.2) * 1.1, 0, 0))
	_bend("thumb", Vector3(-curl * 0.4, -curl * 0.35 * _side, 0))


func _bend(bone: String, angles: Vector3) -> void:
	var index := _skeleton.find_bone(bone)
	if index >= 0:
		_skeleton.set_bone_pose_rotation(index, Quaternion.from_euler(angles))
