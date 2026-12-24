class_name MonsterModel
extends Node3D
## Модель существа из assets/models и её движения.
## Все анимации считаются здесь по костям, отдельных файлов анимации нет.

## Позы атак: замах, затем удар. Поворот костей в радианах.
const ATTACKS := {
	&"swing":
	[
		{
			"arm_r": Vector3(2.7, 0, 0.35),
			"fore_r": Vector3(0.9, 0, 0),
			"chest": Vector3(0.15, -0.4, 0)
		},
		{
			"arm_r": Vector3(0.5, 0, -0.5),
			"fore_r": Vector3(0.15, 0, 0),
			"chest": Vector3(-0.4, 0.5, 0)
		}
	],
	&"claws":
	[
		{
			"arm_r": Vector3(1.6, 0, 1.2),
			"arm_l": Vector3(1.6, 0, -1.2),
			"arm2_r": Vector3(0.4, 0, 0.7),
			"arm2_l": Vector3(0.4, 0, -0.7),
			"fore_r": Vector3(0.6, 0, 0),
			"fore_l": Vector3(0.6, 0, 0),
			"chest": Vector3(0.2, 0, 0)
		},
		{
			"arm_r": Vector3(1.2, 0, -0.5),
			"arm_l": Vector3(1.2, 0, 0.5),
			"arm2_r": Vector3(0.2, 0, -0.6),
			"arm2_l": Vector3(0.2, 0, 0.6),
			"fore_r": Vector3(0.4, 0, 0),
			"fore_l": Vector3(0.4, 0, 0),
			"chest": Vector3(-0.35, 0, 0)
		}
	],
	&"slam":
	[
		{
			"arm_r": Vector3(2.8, 0, 0.3),
			"arm_l": Vector3(2.8, 0, -0.3),
			"fore_r": Vector3(0.6, 0, 0),
			"fore_l": Vector3(0.6, 0, 0),
			"chest": Vector3(0.3, 0, 0)
		},
		{
			"arm_r": Vector3(0.7, 0, -0.1),
			"arm_l": Vector3(0.7, 0, 0.1),
			"fore_r": Vector3(0.1, 0, 0),
			"fore_l": Vector3(0.1, 0, 0),
			"chest": Vector3(-0.7, 0, 0),
			"thigh_l": Vector3(0.6, 0, 0),
			"thigh_r": Vector3(0.6, 0, 0),
			"shin_l": Vector3(-0.9, 0, 0),
			"shin_r": Vector3(-0.9, 0, 0)
		}
	],
	&"cast":
	[
		{
			"arm_r": Vector3(2.2, 0, 0.8),
			"arm_l": Vector3(2.2, 0, -0.8),
			"fore_r": Vector3(0.8, 0, 0),
			"fore_l": Vector3(0.8, 0, 0),
			"chest": Vector3(0.2, 0, 0),
			"head": Vector3(0.2, 0, 0)
		},
		{
			"arm_r": Vector3(1.5, 0, -0.1),
			"arm_l": Vector3(1.5, 0, 0.1),
			"fore_r": Vector3(0.1, 0, 0),
			"fore_l": Vector3(0.1, 0, 0),
			"chest": Vector3(-0.2, 0, 0)
		}
	],
	&"shoot":
	[
		{
			"arm_l": Vector3(1.55, 0, -0.15),
			"fore_l": Vector3(0.05, 0, 0),
			"arm_r": Vector3(1.45, 0, -0.5),
			"fore_r": Vector3(0.6, 0, 0),
			"chest": Vector3(0, -0.5, 0),
			"head": Vector3(0, 0.45, 0)
		},
		{
			"arm_l": Vector3(1.55, 0, -0.15),
			"fore_l": Vector3(0.05, 0, 0),
			"arm_r": Vector3(1.3, 0, 0.9),
			"fore_r": Vector3(1.9, 0, 0),
			"chest": Vector3(0, -0.6, 0),
			"head": Vector3(0, 0.55, 0)
		}
	],
	&"draw":
	[
		{
			"arm_r": Vector3(0.7, 0, -0.9),
			"fore_r": Vector3(1.0, 0, 0),
			"arm_l": Vector3(0.6, 0, 0.3),
			"chest": Vector3(-0.35, 0.8, 0),
			"head": Vector3(0.2, -0.6, 0),
			"thigh_l": Vector3(0.8, 0, 0),
			"shin_l": Vector3(-1.0, 0, 0)
		},
		{
			"arm_r": Vector3(1.5, 0, 1.1),
			"fore_r": Vector3(0.1, 0, 0),
			"arm_l": Vector3(0.2, 0, -0.5),
			"chest": Vector3(-0.3, -0.6, 0),
			"head": Vector3(0.2, 0.4, 0),
			"thigh_l": Vector3(0.8, 0, 0),
			"shin_l": Vector3(-1.0, 0, 0)
		}
	],
	&"roar":
	[
		{
			"arm_r": Vector3(0.4, 0, 1.1),
			"arm_l": Vector3(0.4, 0, -1.1),
			"arm2_r": Vector3(0, 0, 0.6),
			"arm2_l": Vector3(0, 0, -0.6),
			"fore_r": Vector3(0.9, 0, 0),
			"fore_l": Vector3(0.9, 0, 0),
			"chest": Vector3(0.4, 0, 0),
			"head": Vector3(0.5, 0, 0),
			"wing_r": Vector3(0, 0, 0.35),
			"wing_l": Vector3(0, 0, -0.35)
		},
		{
			"arm_r": Vector3(0.4, 0, 1.1),
			"arm_l": Vector3(0.4, 0, -1.1),
			"fore_r": Vector3(0.9, 0, 0),
			"fore_l": Vector3(0.9, 0, 0),
			"chest": Vector3(0.3, 0, 0),
			"head": Vector3(0.4, 0, 0)
		}
	],
}
const HUMAN_HEIGHT := 1.85
const RECOVER := 0.4
const KNEEL := {
	"thigh_r": Vector3(1.45, 0, 0),
	"shin_r": Vector3(-1.5, 0, 0),
	"thigh_l": Vector3(-0.1, 0, 0),
	"shin_l": Vector3(-1.5, 0, 0),
	"spine": Vector3(-0.3, 0, 0),
	"chest": Vector3(-0.3, 0, 0),
	"head": Vector3(-0.35, 0, 0),
	"arm_l": Vector3(0.7, 0, 0),
	"arm_r": Vector3(0.7, 0, 0),
	"fore_l": Vector3(0.2, 0, 0),
	"fore_r": Vector3(0.2, 0, 0),
}

var kneeling := false

## Высота существа относительно человека, от неё зависит длина шага.
var _size := 1.0
var _gait := EnemyData.Gait.WALK
var _skeleton: Skeleton3D
var _mesh: MeshInstance3D
var _bones := {}
var _hips_rest := Vector3.ZERO
var _overlay: StandardMaterial3D
var _time := randf() * 10.0
var _walk := randf() * 6.0
var _move := 0.0
var _kneel := 0.0
var _flash := 0.0
var _frozen := false
var _attack: Array = []
var _attack_time := 0.0
var _windup := 0.5


func setup(data: EnemyData) -> void:
	for child in get_children():
		child.queue_free()
	_size = data.height / HUMAN_HEIGHT
	_gait = data.gait
	var instance := data.model.instantiate()
	instance.scale = Vector3.ONE * data.model_scale
	add_child(instance)
	_skeleton = instance.find_children("*", "Skeleton3D", true, false)[0]
	_mesh = instance.find_children("*", "MeshInstance3D", true, false)[0]
	_bones.clear()
	for i in _skeleton.get_bone_count():
		_bones[_skeleton.get_bone_name(i)] = i
	_hips_rest = _skeleton.get_bone_rest(_bones["hips"]).origin
	_overlay = StandardMaterial3D.new()
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# Лёгкая кромка света, чтобы силуэты читались ночью.
	for i in _mesh.mesh.get_surface_count():
		var mat := _mesh.mesh.surface_get_material(i) as BaseMaterial3D
		if mat and mat.resource_name != "glow":
			mat.rim_enabled = true
			mat.rim = 0.7
			mat.rim_tint = 0.4
	_attack = []


func attack(kind: StringName, windup: float) -> void:
	_attack = ATTACKS[kind]
	_attack_time = 0.0
	_windup = windup


func flash() -> void:
	_flash = 1.0


func set_frozen(frozen: bool) -> void:
	_frozen = frozen
	_update_overlay()


## Превращает модель в тёмную тень с горящей кромкой.
func make_shadow(color: Color) -> void:
	_mesh.material_override = Fx.energy_material(color, 3.0, 0.25)


func fall(time: float) -> Tween:
	var tween := create_tween()
	tween.tween_property(self, "rotation:x", 1.5, time).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_QUAD
	)
	tween.tween_property(self, "position:y", -1.2 * _size, 0.7).set_delay(0.5)
	return tween


## speed: горизонтальная скорость в м/с.
func animate(speed: float, delta: float) -> void:
	if _flash > 0.0:
		_flash = move_toward(_flash, 0.0, delta * 6.0)
		_update_overlay()
	if _frozen or _skeleton == null:
		return
	_time += delta
	_walk += speed * delta * 2.3 / _size
	_move = move_toward(_move, clampf(speed / (3.5 * _size), 0.0, 1.3), delta * 5.0)
	_kneel = move_toward(_kneel, 1.0 if kneeling else 0.0, delta * 3.5)

	var pose := _base_pose()
	if not _attack.is_empty():
		_attack_time += delta
		_blend_attack(pose)
	if _kneel > 0.0:
		var weight := smoothstep(0.0, 1.0, _kneel)
		for bone in KNEEL:
			pose[bone] = pose.get(bone, Vector3.ZERO).lerp(KNEEL[bone], weight)
	if _gait == EnemyData.Gait.CRAWL:
		_add_crawl(pose)
	for bone in pose:
		if _bones.has(bone):
			_skeleton.set_bone_pose_rotation(_bones[bone], Quaternion.from_euler(pose[bone]))
	_wave_tentacles()
	var bob := absf(cos(_walk)) * 0.05 * _move
	var kneel_depth := 0.43
	if _gait == EnemyData.Gait.HOVER:
		bob = 0.25 + sin(_time * 1.8) * 0.12
	elif _gait == EnemyData.Gait.CRAWL:
		kneel_depth = 0.3
	elif _gait == EnemyData.Gait.HOP:
		bob = _hop()
		kneel_depth = 0.0
	_skeleton.set_bone_pose_position(
		_bones["hips"], _hips_rest + Vector3.UP * (bob - kneel_depth * _kneel) * _size
	)


## Восемь паучьих ног: соседние шагают в противофазе.
func _add_crawl(pose: Dictionary) -> void:
	for i in 4:
		for side: String in ["_l", "_r"]:
			var mirror := -1.0 if side == "_l" else 1.0
			var phase := _walk * 1.6 + (PI if (i % 2 == 0) == (side == "_l") else 0.0) + i * 0.3
			var lift := maxf(sin(phase), 0.0) * 0.35 * _move + sin(_time * 1.5 + i) * 0.02
			var bend := _kneel * 0.5
			pose["leg%d%s" % [i, side]] = Vector3(
				0, cos(phase) * 0.3 * _move, mirror * (lift + bend)
			)
			pose["knee%d%s" % [i, side]] = Vector3(0, 0, mirror * (lift * 0.4 - bend * 0.6))


func _wave_tentacles() -> void:
	var i := 0
	while _bones.has("tent%d" % i):
		var sway := Vector3(sin(_time * 2.0 + i * 1.7), 0, cos(_time * 1.7 + i * 1.1))
		for part: String in ["tent%d" % i, "tent%db" % i]:
			_skeleton.set_bone_pose_rotation(_bones[part], Quaternion.from_euler(sway * 0.22))
		i += 1


## Слизень прыгает и сплющивается, приземляясь. Возвращает высоту прыжка.
func _hop() -> float:
	var jump := absf(sin(_walk)) * _move
	var squash := (0.5 - absf(sin(_walk))) * 0.35 * _move + sin(_time * 3.0) * 0.04 + _kneel * 0.4
	var hips: int = _bones["hips"]
	_skeleton.set_bone_pose_scale(
		hips, Vector3(1.0 + squash * 0.5, 1.0 - squash, 1.0 + squash * 0.5)
	)
	return jump * 0.45


func _base_pose() -> Dictionary:
	var swing := sin(_walk) * 0.65 * _move
	var lift := cos(_walk)
	var breath := sin(_time * 2.0) * 0.03
	var flap := sin(_time * 3.2)
	var legs := 0.0 if _gait == EnemyData.Gait.HOVER else 1.0
	var pose := {
		"thigh_l": Vector3(swing * legs, 0, 0),
		"thigh_r": Vector3(-swing * legs, 0, 0),
		"shin_l": Vector3((-maxf(lift, 0.0) * 1.1 * _move - 0.05) * legs, 0, 0),
		"shin_r": Vector3((-maxf(-lift, 0.0) * 1.1 * _move - 0.05) * legs, 0, 0),
		"arm_l": Vector3(-swing * 0.8 + breath, 0, -0.08),
		"arm_r": Vector3(swing * 0.8 + breath, 0, 0.08),
		"fore_l": Vector3(0.3 + 0.35 * _move, 0, 0),
		"fore_r": Vector3(0.3 + 0.35 * _move, 0, 0),
		"arm2_l": Vector3(sin(_time * 2.3) * 0.15, sin(_time * 1.7) * 0.2, 0),
		"arm2_r": Vector3(sin(_time * 2.3 + 1.0) * 0.15, -sin(_time * 1.7) * 0.2, 0),
		"spine": Vector3(-0.08 * _move, sin(_walk) * 0.12 * _move, sin(_walk) * 0.04 * _move),
		"chest": Vector3(breath, -sin(_walk) * 0.2 * _move, 0),
		"head": Vector3(-breath, sin(_time * 0.9) * 0.08, 0),
		"wing_l": Vector3(0, 0.25 * flap, 0.16 * flap),
		"wing_r": Vector3(0, -0.25 * flap, -0.16 * flap),
		"wing2_l": Vector3(0, 0.3 * sin(_time * 3.2 - 0.8), 0),
		"wing2_r": Vector3(0, -0.3 * sin(_time * 3.2 - 0.8), 0),
		"cape": Vector3(-0.35 * _move - 0.05 + sin(_time * 2.6) * 0.04, 0, sin(_time * 1.3) * 0.03),
		"cape2": Vector3(-0.3 * _move + sin(_time * 2.6 - 0.9) * 0.08, 0, 0),
		"tail": Vector3(0, sin(_time * 1.6) * 0.3, 0),
		"tail2": Vector3(sin(_time * 1.2) * 0.15, sin(_time * 1.6 - 0.8) * 0.4, 0),
	}
	return pose


func _blend_attack(pose: Dictionary) -> void:
	var t := _attack_time
	if t > _windup + RECOVER:
		_attack = []
		return
	var raise := smoothstep(0.0, _windup * 0.75, t)
	var strike := smoothstep(_windup - 0.06, _windup + 0.08, t)
	var release := 1.0 - smoothstep(_windup + 0.15, _windup + RECOVER, t)
	var first: Dictionary = _attack[0]
	var second: Dictionary = _attack[1]
	for bone in first.keys() + second.keys():
		var base: Vector3 = pose.get(bone, Vector3.ZERO)
		var from: Vector3 = first.get(bone, base)
		var to: Vector3 = second.get(bone, base)
		pose[bone] = base.lerp(from.lerp(to, strike), raise * release)


func _update_overlay() -> void:
	if _mesh == null:
		return
	if _flash > 0.0:
		_overlay.albedo_color = Color(1.0, 0.35, 0.3, _flash * 0.6)
	elif _frozen:
		_overlay.albedo_color = Color(0.55, 0.85, 1.0, 0.55)
	else:
		_overlay.albedo_color = Color.TRANSPARENT
	_mesh.material_overlay = _overlay if _overlay.albedo_color.a > 0.0 else null
