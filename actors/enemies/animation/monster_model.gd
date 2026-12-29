class_name MonsterModel
extends Node3D
## Модель существа из assets/models и её движения.
## Кости двигаются кодом: походка (MonsterGait) даёт основу, поверх неё ложатся удар
## (MonsterStrike), взгляд, инерция и отдача от ран. Окраску тела ведёт MonsterSkin.

const HUMAN_HEIGHT := 1.85
## Дальше этих расстояний от камеры кости двигаются через кадр и раз в четыре кадра.
## За спиной игрока видна разве что тень, там хватает четверти.
const FAR := 30.0
const VERY_FAR := 55.0
const BEHIND_MARGIN := 1.5
const SLOWEST := 4
## Дальше этого вместо подробной фигуры видна простая. Обратно подробная возвращается чуть ближе,
## чтобы тварь на границе не мигала.
const SIMPLE := 26.0
const SIMPLE_MARGIN := 0.88
## В толпе больше этой границы сдвигаются к камере, но не дальше этой доли.
const CROWD := 18.0
const NEAREST_SHARE := 0.3
## Простая фигура ближе этой доли своей границы не появляется: подмену было бы видно.
const NEAREST_SIMPLE := 0.42
## Время, за которое тело сгорает в пепел.
const ASH_TIME := 0.9

var kneeling := false
## Отрыв от земли и карабканье сообщает хозяин.
var grounded := true
var climbing := false
## Куда повернуть голову: рыскание и наклон в радианах.
var gaze := Vector2.ZERO

## Высота существа относительно человека, от неё зависит длина шага.
var _size := 1.0
var _figure: Node3D
var _smoother := StepSmoother.new()
var _gait: MonsterGait
var _motion := MonsterMotion.new()
var _skeleton: Skeleton3D
var _skin: MonsterSkin
var _strike := MonsterStrike.new()
var _bones := {}
## Кости каждого щупальца: основание и кончик.
var _tentacles: Array[Vector2i] = []
var _hips_rest := Vector3.ZERO
var _kneel := 0.0
var _frozen := false
var _hold := 0.0
## Начало случайное: соседи считают кости в разные кадры.
var _skipped := randf() * 0.06
## Раз во сколько кадров двигать кости.
var _step := 1
var _hidden := false
var _is_far := false

## Пружина отдачи: x наклон назад, y в сторону.
var _recoil := Vector2.ZERO
var _recoil_speed := Vector2.ZERO
var _lean := 0.0
var _bank := 0.0
var _last_yaw := 0.0
var _look := Vector2.ZERO


func _ready() -> void:
	set_process(false)


## Монитор бывает быстрее физики, а дальние шагают через кадр: между шагами тело плывёт.
func _process(_delta: float) -> void:
	_figure.global_position = global_position + _smoother.lag(global_position)


## Хозяин начинает шаг. За спиной у игрока плавность не нужна.
func begin_step() -> void:
	_smoother.begin_step(global_position, stride())
	_step = _frame_step()
	if _hidden == is_processing():
		set_process(not _hidden)
		_figure.position = Vector3.ZERO


## Раз во сколько шагов физики хозяину достаточно думать и двигаться: вблизи каждый,
## поодаль и за спиной у игрока через один, а кто далеко за спиной, ещё реже.
func stride() -> int:
	if _step == 1:
		return 1
	return 3 if _hidden and _is_far else 2


func setup(data: EnemyData) -> void:
	for child in get_children():
		child.queue_free()
	_size = data.height / HUMAN_HEIGHT
	_gait = MonsterGait.create(data.gait)
	var instance := data.model.instantiate()
	instance.scale = Vector3.ONE * data.model_scale
	add_child(instance)
	_figure = instance
	_skeleton = instance.find_children("*", "Skeleton3D", true, false)[0]
	_skin = MonsterSkin.new(_skeleton.get_node("Body"), _skeleton.get_node("Far"))
	_bones.clear()
	for i in _skeleton.get_bone_count():
		_bones[_skeleton.get_bone_name(i)] = i
	_tentacles.clear()
	while _bones.has("tent%d" % _tentacles.size()):
		var tentacle := "tent%d" % _tentacles.size()
		_tentacles.append(Vector2i(_bones[tentacle], _bones[tentacle + "b"]))
	_hips_rest = _skeleton.get_bone_rest(_bones["hips"]).origin
	_strike.stop()


func attack(kind: StringName, windup: float) -> void:
	_strike.start(kind, windup)


## Делает тело призрачным, от 0 до 1. Светящиеся глаза и жилы видны всегда.
func fade(share: float) -> void:
	_skin.fade(share)


func faded() -> float:
	return _skin.faded


## Часть, висящая на отдельной кости, отваливается: расколотый щит, сбитый шлем.
func drop_part(bone: String) -> void:
	if _bones.has(bone):
		_skeleton.set_bone_pose_scale(_bones[bone], Vector3.ONE * 0.001)


func flash() -> void:
	_skin.flash()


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
	_skin.set_frozen(frozen)


## Светящаяся кромка слуг и околдованных. Прозрачный цвет убирает её.
func set_aura(color: Color) -> void:
	_skin.set_aura(color)


## Природа чужой способности проступает на теле.
func set_coat(essence: AbilityData, second: AbilityData) -> void:
	_skin.set_coat(MatterCoat.material(essence, second))
	var bounds := AABB(Vector3(-0.5, 0.1, -0.5) * _size, Vector3(1.0, 1.6, 1.0) * _size)
	add_child(MatterCoat.haze(essence, bounds))


## Превращает модель в тёмную тень с горящей кромкой.
func make_shadow(color: Color) -> void:
	_skin.make_shadow(color)


## Гибель: тело валится по ходу удара и рассыпается пеплом.
func fall(time: float) -> Tween:
	var back := 1.0 if _recoil_speed.x >= 0.0 else -1.0
	_strike.stop()
	var tween := create_tween()
	tween.tween_property(self, "rotation:x", 1.5 * back, time).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_QUAD
	)
	tween.parallel().tween_property(self, "rotation:z", randf_range(-0.35, 0.35), time)
	tween.tween_property(self, "rotation:x", 1.42 * back, 0.08)
	tween.tween_property(self, "rotation:x", 1.52 * back, 0.1)
	tween.tween_interval(0.25)
	tween.tween_callback(func() -> void: _skin.burn(ASH_TIME))
	tween.tween_interval(ASH_TIME)
	return tween


## speed: горизонтальная скорость в м/с.
func animate(speed: float, delta: float) -> void:
	if _skin:
		_skin.update(delta)
	if _hold > 0.0:
		_hold -= delta
		return
	if _frozen or _skeleton == null:
		return
	_skipped += delta
	if _skipped < (_step - 0.5) * get_physics_process_delta_time():
		return
	delta = _skipped
	_skipped = 0.0
	_advance(speed, delta)
	var pose := _gait.pose(_motion)
	_strike.blend(pose, delta, _gait.steps_into_blows() and grounded)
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


## Дальним хватает редкого шага, а совсем далёкие ещё и не отбрасывают тени.
func _frame_step() -> int:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return 1
	var to := global_position - camera.global_position
	var distance := to.length()
	var share := CROWD / maxf(Targeting.all(get_tree()).size(), CROWD)
	share = maxf(share, NEAREST_SHARE)
	_is_far = distance > VERY_FAR * share
	_skin.cast_shadow(not _is_far)
	var edge := SIMPLE * maxf(share, NEAREST_SIMPLE) * maxf(_size, 1.0)
	_skin.simplify(distance > (edge * SIMPLE_MARGIN if _skin.is_simple() else edge))
	_hidden = to.dot(-camera.global_basis.z) < -BEHIND_MARGIN or distance > VERY_FAR
	if _hidden:
		return SLOWEST
	return SLOWEST if _is_far else 2 if distance > FAR * share else 1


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
	offset += Vector3.FORWARD * _strike.lunge()
	_skeleton.set_bone_pose_position(hips, _hips_rest + offset * _size)
	var squash := _gait.body_scale(_motion)
	if _gait is HopGait:
		squash += Vector3(0.2, -0.4, 0.2) * _kneel
		_skeleton.set_bone_pose_scale(hips, squash)


func _wave_tentacles() -> void:
	var time := _motion.time
	for i in _tentacles.size():
		var sway := Vector3(sin(time * 2.0 + i * 1.7), 0, cos(time * 1.7 + i * 1.1))
		var turn := Quaternion.from_euler(sway * 0.24)
		_skeleton.set_bone_pose_rotation(_tentacles[i].x, turn)
		_skeleton.set_bone_pose_rotation(_tentacles[i].y, turn)
