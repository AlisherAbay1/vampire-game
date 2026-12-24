class_name AttackMove
extends Resource
## Приём: как тело замахивается, бьёт и провожает удар. Новый приём это файл в moves.
## У приёма бывает несколько вариантов, чтобы враги не повторялись.

enum Stance { STILL, STEP, CROUCH }

const PATH := "res://actors/enemies/animation/moves/%s.tres"
const LEGS: Dictionary[Stance, Dictionary] = {
	Stance.STILL: {},
	Stance.STEP:
	{
		"thigh_l": Vector3(0.65, 0, 0),
		"shin_l": Vector3(-0.6, 0, 0),
		"thigh_r": Vector3(-0.35, 0, 0),
		"shin_r": Vector3(-0.35, 0, 0),
	},
	Stance.CROUCH:
	{
		"thigh_l": Vector3(0.75, 0, -0.12),
		"thigh_r": Vector3(0.75, 0, 0.12),
		"shin_l": Vector3(-1.15, 0, 0),
		"shin_r": Vector3(-1.15, 0, 0),
	},
}

static var _known: Dictionary[StringName, AttackMove] = {}

@export var variants: Array[AttackVariant] = []
## Насколько тело подаётся вперёд в момент удара, доля роста.
@export var lunge := 0.0
## Что делают ноги: шаг вперёд или присед для удара по земле.
@export var stance := Stance.STILL
## Без оружия бить можно и с другой руки.
@export var mirrored := false


static func exists(kind: StringName) -> bool:
	return ResourceLoader.exists(PATH % kind)


static func named(kind: StringName) -> AttackMove:
	if not _known.has(kind):
		_known[kind] = load(PATH % kind)
	return _known[kind]


## Случайный вариант: позы замаха, удара и проводки.
func pick() -> Array[Dictionary]:
	var stages := (variants.pick_random() as AttackVariant).stages()
	if mirrored and randf() < 0.5:
		stages.assign(stages.map(_mirror))
	return stages


func legs() -> Dictionary:
	return LEGS[stance]


static func _mirror(pose: Dictionary) -> Dictionary:
	var result := {}
	for bone: String in pose:
		var other := bone
		if bone.ends_with("_l"):
			other = bone.trim_suffix("_l") + "_r"
		elif bone.ends_with("_r"):
			other = bone.trim_suffix("_r") + "_l"
		result[other] = pose[bone] * Vector3(1, -1, -1)
	return result
