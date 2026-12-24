class_name MonsterModel
extends Node3D
## Модель существа из assets/models и её движения.
## Кости двигаются кодом: походка (MonsterGait) даёт основу, поверх неё ложатся удар,
## взгляд, инерция и отдача от ран.

const HUMAN_HEIGHT := 1.85
const RECOVER := 0.45
## Дальше этих расстояний от камеры кости двигаются через кадр и раз в четыре кадра.
## За спиной игрока видна разве что тень, там хватает четверти.
const FAR := 30.0
const VERY_FAR := 55.0
const BEHIND_MARGIN := 5.0
## Полная высота падения при гибели и время, за которое тело сгорает в пепел.
const ASH_TIME := 0.9

var kneeling := false
## Отрыв от земли и карабканье сообщает хозяин.
var grounded := true
var climbing := false
## Куда повернуть голову: рыскание и наклон в радианах.
var gaze := Vector2.ZERO

## Высота существа относительно человека, от неё зависит длина шага.
var _size := 1.0
var _gait: MonsterGait
var _motion := MonsterMotion.new()
var _skeleton: Skeleton3D
var _mesh: MeshInstance3D
var _bones := {}
## Кости каждого щупальца: основание и кончик.
var _tentacles: Array[Vector2i] = []
var _hips_rest := Vector3.ZERO
var _overlay: StandardMaterial3D
var _kneel := 0.0
var _flash := 0.0
var _frozen := false
var _aura: ShaderMaterial
var _hold := 0.0
var _skipped := 0.0
## Соседи считают кости в разные кадры.
var _turn := randi() % 4

var _attack: Array = []
var _attack_kind: StringName
var _attack_time := 0.0
var _windup := 0.5

## Пружина отдачи: x наклон назад, y в сторону.
var _recoil := Vector2.ZERO
var _recoil_speed := Vector2.ZERO
var _lean := 0.0
var _bank := 0.0
var _last_yaw := 0.0
var _look := Vector2.ZERO


func setup(data: EnemyData) -> void:
	for child in get_children():
		child.queue_free()
	_size = data.height / HUMAN_HEIGHT
	_gait = MonsterGait.create(data.gait)
	var instance := data.model.instantiate()
	instance.scale = Vector3.ONE * data.model_scale
	add_child(instance)
	_skeleton = instance.find_children("*", "Skeleton3D", true, false)[0]
	_mesh = instance.find_children("*", "MeshInstance3D", true, false)[0]
	_bones.clear()
	for i in _skeleton.get_bone_count():
		_bones[_skeleton.get_bone_name(i)] = i
	_tentacles.clear()
	while _bones.has("tent%d" % _tentacles.size()):
		var tentacle := "tent%d" % _tentacles.size()
		_tentacles.append(Vector2i(_bones[tentacle], _bones[tentacle + "b"]))
	_hips_rest = _skeleton.get_bone_rest(_bones["hips"]).origin
	_overlay = StandardMaterial3D.new()
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	CreatureSkin.apply(_mesh)
	_attack = []


func attack(kind: StringName, windup: float) -> void:
	_attack = AttackPoses.pick(kind)
	_attack_kind = kind
	_attack_time = 0.0
	_windup = windup


func flash() -> void:
	_flash = 1.0


## Тело отшатывается от удара. push: сила в мировых координатах.
func flinch(push: Vector3, strength: float) -> void:
	var local := global_basis.orthonormalized().inverse() * push
	var dir := Vector2(local.z, local.x).normalized() if local.length() > 0.1 else Vector2.RIGHT
	_recoil_speed += dir * clampf(strength, 0.2, 1.6) * 7.0


## Замирает на миг: удар кажется тяжелее.
func hold_frame(time: float) -> void:
	_hold = maxf(_hold, time)


func set_frozen(frozen: bool) -> void:
	_frozen = frozen
	_update_overlay()


## Светящаяся кромка слуг и околдованных. Прозрачный цвет убирает её.
func set_aura(color: Color) -> void:
	_aura = null if color.a == 0.0 else FxMaterials.aura(color)
	_update_overlay()


## Превращает модель в тёмную тень с горящей кромкой.
func make_shadow(color: Color) -> void:
	_mesh.material_override = FxMaterials.energy(color, 3.0, 0.25)


## Гибель: тело валится по ходу удара и рассыпается пеплом.
func fall(time: float) -> Tween:
	var back := 1.0 if _recoil_speed.x >= 0.0 else -1.0
	_attack = []
	var tween := create_tween()
	tween.tween_property(self, "rotation:x", 1.5 * back, time).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_QUAD
	)
	tween.parallel().tween_property(self, "rotation:z", randf_range(-0.35, 0.35), time)
	tween.tween_property(self, "rotation:x", 1.42 * back, 0.08)
	tween.tween_property(self, "rotation:x", 1.52 * back, 0.1)
	tween.tween_interval(0.25)
	tween.tween_callback(func() -> void: CreatureSkin.burn(_mesh, ASH_TIME))
	tween.tween_interval(ASH_TIME)
	return tween


## speed: горизонтальная скорость в м/с.
func animate(speed: float, delta: float) -> void:
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * 6.0)
		_update_overlay()
	if _hold > 0.0:
		_hold -= delta
		return
	if _frozen or _skeleton == null:
		return
	_skipped += delta
	if (Engine.get_physics_frames() + _turn) % _frame_step() != 0:
		return
	delta = _skipped
	_skipped = 0.0
	_advance(speed, delta)
	var pose := _gait.pose(_motion)
	if not _attack.is_empty():
		_attack_time += delta
		_blend_attack(pose)
	_add_reactions(pose)
	if _kneel > 0.0:
		var weight := smoothstep(0.0, 1.0, _kneel)
		var kneel := _gait.kneel_pose()
		for bone: String in kneel:
			pose[bone] = pose.get(bone, Vector3.ZERO).lerp(kneel[bone], weight)
	for bone: String in pose:
		if _bones.has(bone):
			_skeleton.set_bone_pose_rotation(_bones[bone], Quaternion.from_euler(pose[bone]))
	_wave_tentacles()
	_place_hips()


## Раз во сколько кадров двигать кости.
func _frame_step() -> int:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return 1
	var to := global_position - camera.global_position
	if to.dot(-camera.global_basis.z) < -BEHIND_MARGIN:
		return 4
	var distance := to.length()
	return 4 if distance > VERY_FAR else 2 if distance > FAR else 1


func _advance(speed: float, delta: float) -> void:
	_motion.time += delta
	_motion.walk += speed * delta * 2.3 / _size
	_motion.grounded = grounded
	_motion.climbing = climbing
	var wanted := clampf(speed / (3.5 * _size), 0.0, 1.3)
	var before := _motion.move
	_motion.move = move_toward(before, wanted, delta * 5.0)
	_kneel = move_toward(_kneel, 1.0 if kneeling else 0.0, delta * 3.5)
	# Инерция: разгоняясь, тело клонится вперёд, поворачивая, в сторону.
	var smooth := minf(delta * 7.0, 1.0)
	_lean = lerpf(_lean, clampf((_motion.move - before) / delta * 0.05, -0.25, 0.25), smooth)
	var turn := angle_difference(_last_yaw, rotation.y) / delta
	_last_yaw = rotation.y
	_bank = lerpf(_bank, clampf(turn * 0.07 * _motion.move, -0.35, 0.35), smooth)
	_look = _look.lerp(gaze, smooth)
	var step := minf(delta, 0.03)
	_recoil_speed += (-_recoil * 160.0 - _recoil_speed * 13.0) * step
	_recoil += _recoil_speed * step


## Взгляд на жертву, наклон на бегу и отдача от ударов.
func _add_reactions(pose: Dictionary) -> void:
	_add(pose, "spine", Vector3(_recoil.x * 0.5 - _lean, 0, -_recoil.y * 0.5 + _bank))
	_add(pose, "chest", Vector3(_recoil.x * 0.7, _recoil.y * 0.4, -_recoil.y * 0.5))
	_add(pose, "neck", Vector3(_look.y * 0.35, _look.x * 0.35, 0))
	_add(pose, "head", Vector3(_recoil.x * -0.6 + _look.y * 0.5, _look.x * 0.5, _recoil.y * 0.4))
	_add(pose, "arm_l", Vector3(-_recoil.x * 0.8, 0, -absf(_recoil.x)))
	_add(pose, "arm_r", Vector3(-_recoil.x * 0.8, 0, absf(_recoil.x)))


func _add(pose: Dictionary, bone: String, turn: Vector3) -> void:
	pose[bone] = pose.get(bone, Vector3.ZERO) + turn


func _place_hips() -> void:
	var hips: int = _bones["hips"]
	var offset := Vector3.UP * (_gait.lift(_motion) - _gait.kneel_depth() * _kneel)
	offset += Vector3.FORWARD * _lunge()
	_skeleton.set_bone_pose_position(hips, _hips_rest + offset * _size)
	var squash := _gait.body_scale(_motion)
	if _gait is HopGait:
		squash += Vector3(0.2, -0.4, 0.2) * _kneel
		_skeleton.set_bone_pose_scale(hips, squash)


## Тело подаётся назад в замахе и вперёд в ударе.
func _lunge() -> float:
	if _attack.is_empty():
		return 0.0
	var reach: float = AttackPoses.LUNGE.get(_attack_kind, 0.0)
	return reach * (_strike_share() * 1.4 - 0.4 * _raise_share()) * _release_share()


func _wave_tentacles() -> void:
	var time := _motion.time
	for i in _tentacles.size():
		var sway := Vector3(sin(time * 2.0 + i * 1.7), 0, cos(time * 1.7 + i * 1.1))
		var turn := Quaternion.from_euler(sway * 0.24)
		_skeleton.set_bone_pose_rotation(_tentacles[i].x, turn)
		_skeleton.set_bone_pose_rotation(_tentacles[i].y, turn)


func _raise_share() -> float:
	return smoothstep(0.0, _windup * 0.7, _attack_time)


func _strike_share() -> float:
	return smoothstep(_windup - 0.05, _windup + 0.06, _attack_time)


func _release_share() -> float:
	return 1.0 - smoothstep(_windup + 0.22, _windup + RECOVER, _attack_time)


func _blend_attack(pose: Dictionary) -> void:
	if _attack_time > _windup + RECOVER:
		_attack = []
		return
	var strike := _strike_share()
	var follow := smoothstep(_windup + 0.04, _windup + 0.24, _attack_time)
	var weight := _raise_share() * _release_share()
	# В конце замаха тело чуть дрожит от напряжения.
	var tremble := sin(_attack_time * 55.0) * 0.02 * _raise_share() * (1.0 - strike)
	var bones := {}
	for stage: Dictionary in _attack:
		bones.merge(stage)
	for bone: String in bones:
		var base: Vector3 = pose.get(bone, Vector3.ZERO)
		var from: Vector3 = _attack[0].get(bone, base)
		var to: Vector3 = _attack[1].get(bone, base)
		var after: Vector3 = _attack[2].get(bone, to)
		var wanted := from.lerp(to, strike).lerp(after, follow) + Vector3.ONE * tremble
		pose[bone] = base.lerp(wanted, weight)
	if _gait.steps_into_blows() and grounded:
		var legs := AttackPoses.legs(_attack_kind)
		for bone: String in legs:
			pose[bone] = pose.get(bone, Vector3.ZERO).lerp(legs[bone], strike * weight)


func _update_overlay() -> void:
	if _mesh == null:
		return
	if _flash > 0.0:
		_overlay.albedo_color = Color(1.0, 0.45, 0.4, _flash * 0.38)
	elif _frozen:
		_overlay.albedo_color = Color(0.55, 0.85, 1.0, 0.55)
	else:
		_overlay.albedo_color = Color.TRANSPARENT
	_mesh.material_overlay = _overlay if _overlay.albedo_color.a > 0.0 else _aura
