class_name WeaponJoints
extends RefCounted
## Подвижные части оружия в руке: цепь гнётся и отстаёт от кулака, лезвия ножниц щёлкают.
## Какие части есть, видно по именам костей модели. У цельного клинка их нет.

## Цепь: имя звеньев и кость груза на конце.
const CHAINS: Dictionary[StringName, StringName] = {&"chain": &"head", &"tail": &"tail_head"}
const JAWS: Array[StringName] = [&"jaw_a", &"jaw_b"]
## Насколько туго груз тянется туда, куда его ведёт рука, и как быстро гаснет качание.
const PULL := 260.0
const DRAG := 15.0
const MAX_BEND := 2.7
const MAX_STEP := 1.0 / 30.0
const JAWS_OPEN := 0.62
const JAWS_IDLE := 0.09


class Chain:
	var bones: PackedInt32Array = []
	## Вдоль рукояти вперёд или назад.
	var rest := Vector3.UP
	## Куда груз смотрит сейчас, в мире, и как быстро поворачивается.
	var heading := Vector3.DOWN
	var speed := Vector3.ZERO


## Кость груза, к ней крепится дым. -1, если оружие цельное.
var head := -1

var _model: Node3D
var _skeleton: Skeleton3D
var _chains: Array[Chain] = []
var _jaws: PackedInt32Array = []
var _time := 0.0


func _init(model: Node3D) -> void:
	_model = model
	var found := model.find_children("*", "Skeleton3D", true, false)
	if found.is_empty():
		return
	_skeleton = found[0]
	for jaw in JAWS:
		if _skeleton.find_bone(jaw) >= 0:
			_jaws.append(_skeleton.find_bone(jaw))
	for link in CHAINS:
		var load_bone := _skeleton.find_bone(CHAINS[link])
		if load_bone >= 0:
			_chains.append(_chain(link, load_bone))
	if not _chains.is_empty():
		head = _skeleton.find_bone(CHAINS[&"chain"])


func skeleton() -> Skeleton3D:
	return _skeleton


## strike: насколько рука сейчас ведёт удар, progress: какая его доля прошла.
func update(delta: float, strike: float, progress: float) -> void:
	_time += delta
	for chain in _chains:
		_swing(chain, minf(delta, MAX_STEP), strike)
	if not _jaws.is_empty():
		_snap(strike, progress)


## Без дела груз висит, в ударе вытягивается вслед за рукой.
func _swing(chain: Chain, delta: float, strike: float) -> void:
	var turn := _model.global_basis.orthonormalized()
	var wanted := Vector3.DOWN.lerp(turn * chain.rest, strike)
	chain.speed += ((wanted - chain.heading) * PULL - chain.speed * DRAG) * delta
	chain.heading = (chain.heading + chain.speed * delta).limit_length(1.4)
	if chain.heading.length() < 0.05:
		return
	var local := turn.inverse() * chain.heading.normalized()
	var axis := chain.rest.cross(local)
	axis = axis.normalized() if axis.length() > 0.01 else Vector3.RIGHT
	var bend := minf(chain.rest.angle_to(local), MAX_BEND) / chain.bones.size()
	for bone in chain.bones:
		_skeleton.set_bone_pose_rotation(bone, Quaternion(axis, bend))


## На замахе ножницы раскрываются, на ударе смыкаются.
func _snap(strike: float, progress: float) -> void:
	var idle := JAWS_IDLE * (1.0 + 0.4 * sin(_time * 1.7))
	var open := smoothstep(0.02, ArmSwing.WINDUP, progress)
	open *= 1.0 - smoothstep(ArmSwing.WINDUP + 0.08, ArmSwing.WINDUP + 0.2, progress)
	open_jaws(lerpf(idle, JAWS_OPEN * open, strike))


## Насколько разведены лезвия ножниц, в радианах от сомкнутых.
func open_jaws(angle: float) -> void:
	for i in _jaws.size():
		var side := -1.0 if i == 0 else 1.0
		_skeleton.set_bone_pose_rotation(_jaws[i], Quaternion(Vector3.BACK, angle * side))


func _chain(link: StringName, load_bone: int) -> Chain:
	var chain := Chain.new()
	while _skeleton.find_bone("%s%d" % [link, chain.bones.size()]) >= 0:
		chain.bones.append(_skeleton.find_bone("%s%d" % [link, chain.bones.size()]))
	chain.bones.append(load_bone)
	chain.rest = _skeleton.get_bone_rest(load_bone).origin.normalized()
	return chain
