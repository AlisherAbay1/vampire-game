class_name AttackPoses
## Позы ударов: замах, удар и проводка. Поворот костей в радианах.
## У одного приёма несколько вариантов, чтобы враги не повторялись.

const STEP := {
	"thigh_l": Vector3(0.65, 0, 0),
	"shin_l": Vector3(-0.6, 0, 0),
	"thigh_r": Vector3(-0.35, 0, 0),
	"shin_r": Vector3(-0.35, 0, 0),
}
const CROUCH := {
	"thigh_l": Vector3(0.75, 0, -0.12),
	"thigh_r": Vector3(0.75, 0, 0.12),
	"shin_l": Vector3(-1.15, 0, 0),
	"shin_r": Vector3(-1.15, 0, 0),
}
## Насколько тело подаётся вперёд в момент удара, доля роста.
const LUNGE := {
	&"swing": 0.16,
	&"claws": 0.18,
	&"slam": 0.12,
	&"draw": 0.2,
	&"bite": 0.35,
}
const POSES := {
	&"swing":
	[
		# Сверху наискось.
		[
			{
				"arm_r": Vector3(2.8, 0, 0.45),
				"fore_r": Vector3(1.1, 0, 0),
				"arm_l": Vector3(0.6, 0, -0.6),
				"chest": Vector3(0.22, -0.5, 0.1),
				"spine": Vector3(0.1, -0.25, 0),
				"head": Vector3(-0.1, 0.55, 0),
			},
			{
				"arm_r": Vector3(0.75, 0, -0.45),
				"fore_r": Vector3(0.1, 0, 0),
				"arm_l": Vector3(-0.7, 0, -0.4),
				"chest": Vector3(-0.4, 0.5, -0.1),
				"spine": Vector3(-0.2, 0.3, 0),
				"head": Vector3(0.35, -0.5, 0),
			},
			{
				"arm_r": Vector3(-0.1, 0, -0.75),
				"fore_r": Vector3(0.3, 0, 0),
				"arm_l": Vector3(-0.5, 0, -0.3),
				"chest": Vector3(-0.5, 0.65, -0.1),
				"spine": Vector3(-0.25, 0.35, 0),
				"head": Vector3(0.45, -0.6, 0),
			},
		],
		# Вдоль горизонта.
		[
			{
				"arm_r": Vector3(1.35, 0, 1.45),
				"fore_r": Vector3(1.0, 0, 0),
				"arm_l": Vector3(1.0, 0, 0.3),
				"chest": Vector3(0, -0.75, 0),
				"spine": Vector3(0, -0.4, 0),
				"head": Vector3(0, 0.95, 0),
			},
			{
				"arm_r": Vector3(1.45, 0, -0.35),
				"fore_r": Vector3(0.1, 0, 0),
				"arm_l": Vector3(-0.3, 0, -0.9),
				"chest": Vector3(-0.15, 0.55, 0),
				"spine": Vector3(-0.1, 0.3, 0),
				"head": Vector3(0.1, -0.6, 0),
			},
			{
				"arm_r": Vector3(1.2, 0, -1.0),
				"fore_r": Vector3(0.6, 0, 0),
				"arm_l": Vector3(-0.5, 0, -0.9),
				"chest": Vector3(-0.15, 0.85, 0),
				"spine": Vector3(-0.1, 0.4, 0),
				"head": Vector3(0.1, -0.95, 0),
			},
		],
		# Снизу вверх.
		[
			{
				"arm_r": Vector3(-0.8, 0, 0.55),
				"fore_r": Vector3(0.3, 0, 0),
				"arm_l": Vector3(0.9, 0, -0.2),
				"chest": Vector3(-0.35, -0.6, 0),
				"spine": Vector3(-0.3, -0.25, 0),
				"head": Vector3(0.45, 0.7, 0),
			},
			{
				"arm_r": Vector3(1.6, 0, -0.1),
				"fore_r": Vector3(0.1, 0, 0),
				"arm_l": Vector3(-0.6, 0, -0.5),
				"chest": Vector3(0.05, 0.45, 0),
				"spine": Vector3(0, 0.25, 0),
				"head": Vector3(0, -0.5, 0),
			},
			{
				"arm_r": Vector3(2.7, 0, -0.35),
				"fore_r": Vector3(0.4, 0, 0),
				"arm_l": Vector3(-0.8, 0, -0.5),
				"chest": Vector3(0.25, 0.6, 0),
				"spine": Vector3(0.1, 0.3, 0),
				"head": Vector3(-0.1, -0.7, 0),
			},
		],
	],
	&"claws":
	[
		# Обеими лапами крест-накрест.
		[
			{
				"arm_r": Vector3(1.9, 0, 1.3),
				"arm_l": Vector3(1.9, 0, -1.3),
				"arm2_r": Vector3(0.4, 0, 0.7),
				"arm2_l": Vector3(0.4, 0, -0.7),
				"fore_r": Vector3(0.8, 0, 0),
				"fore_l": Vector3(0.8, 0, 0),
				"chest": Vector3(0.3, 0, 0),
				"head": Vector3(0.25, 0, 0),
			},
			{
				"arm_r": Vector3(1.4, 0, -0.45),
				"arm_l": Vector3(1.4, 0, 0.45),
				"arm2_r": Vector3(0.2, 0, -0.6),
				"arm2_l": Vector3(0.2, 0, 0.6),
				"fore_r": Vector3(0.3, 0, 0),
				"fore_l": Vector3(0.3, 0, 0),
				"chest": Vector3(-0.4, 0, 0),
				"spine": Vector3(-0.2, 0, 0),
				"head": Vector3(0.35, 0, 0),
			},
			{
				"arm_r": Vector3(0.6, 0, -0.75),
				"arm_l": Vector3(0.6, 0, 0.75),
				"fore_r": Vector3(0.6, 0, 0),
				"fore_l": Vector3(0.6, 0, 0),
				"chest": Vector3(-0.55, 0, 0),
				"spine": Vector3(-0.25, 0, 0),
				"head": Vector3(0.5, 0, 0),
			},
		],
		# Правой лапой.
		[
			{
				"arm_r": Vector3(2.4, 0, 0.9),
				"fore_r": Vector3(1.0, 0, 0),
				"arm_l": Vector3(0.9, 0, -0.5),
				"arm2_r": Vector3(0.5, 0, 0.8),
				"fore_l": Vector3(1.0, 0, 0),
				"chest": Vector3(0.1, -0.7, 0),
				"spine": Vector3(0, -0.3, 0),
				"head": Vector3(0, 0.85, 0),
			},
			{
				"arm_r": Vector3(1.3, 0, -0.5),
				"fore_r": Vector3(0.15, 0, 0),
				"arm_l": Vector3(-0.5, 0, -0.7),
				"arm2_r": Vector3(0.3, 0, -0.6),
				"chest": Vector3(-0.35, 0.6, 0),
				"spine": Vector3(-0.15, 0.3, 0),
				"head": Vector3(0.3, -0.7, 0),
			},
			{
				"arm_r": Vector3(0.4, 0, -0.9),
				"fore_r": Vector3(0.5, 0, 0),
				"arm_l": Vector3(-0.6, 0, -0.8),
				"chest": Vector3(-0.45, 0.8, 0),
				"spine": Vector3(-0.2, 0.35, 0),
				"head": Vector3(0.35, -0.9, 0),
			},
		],
	],
	&"slam":
	[
		[
			{
				"arm_r": Vector3(2.95, 0, 0.3),
				"arm_l": Vector3(2.95, 0, -0.3),
				"fore_r": Vector3(0.8, 0, 0),
				"fore_l": Vector3(0.8, 0, 0),
				"chest": Vector3(0.4, 0, 0),
				"spine": Vector3(0.2, 0, 0),
				"head": Vector3(0.1, 0, 0),
			},
			{
				"arm_r": Vector3(0.95, 0, -0.1),
				"arm_l": Vector3(0.95, 0, 0.1),
				"fore_r": Vector3(0.1, 0, 0),
				"fore_l": Vector3(0.1, 0, 0),
				"chest": Vector3(-0.65, 0, 0),
				"spine": Vector3(-0.35, 0, 0),
				"head": Vector3(0.7, 0, 0),
			},
			{
				"arm_r": Vector3(0.6, 0, -0.1),
				"arm_l": Vector3(0.6, 0, 0.1),
				"fore_r": Vector3(0.3, 0, 0),
				"fore_l": Vector3(0.3, 0, 0),
				"chest": Vector3(-0.75, 0, 0),
				"spine": Vector3(-0.4, 0, 0),
				"head": Vector3(0.9, 0, 0),
			},
		],
	],
	&"cast":
	[
		# Собирает силу над головой и бросает.
		[
			{
				"arm_r": Vector3(2.4, 0, 0.9),
				"arm_l": Vector3(2.4, 0, -0.9),
				"fore_r": Vector3(1.0, 0, 0),
				"fore_l": Vector3(1.0, 0, 0),
				"chest": Vector3(0.3, 0, 0),
				"head": Vector3(0.3, 0, 0),
			},
			{
				"arm_r": Vector3(1.6, 0, -0.15),
				"arm_l": Vector3(1.6, 0, 0.15),
				"fore_r": Vector3(0.05, 0, 0),
				"fore_l": Vector3(0.05, 0, 0),
				"chest": Vector3(-0.3, 0, 0),
				"head": Vector3(0.25, 0, 0),
			},
			{
				"arm_r": Vector3(1.4, 0, 0.1),
				"arm_l": Vector3(1.4, 0, -0.1),
				"fore_r": Vector3(0.25, 0, 0),
				"fore_l": Vector3(0.25, 0, 0),
				"chest": Vector3(-0.2, 0, 0),
				"head": Vector3(0.15, 0, 0),
			},
		],
		# Одной рукой от плеча.
		[
			{
				"arm_r": Vector3(0.7, 0, 1.2),
				"fore_r": Vector3(1.9, 0, 0),
				"arm_l": Vector3(1.3, 0, -0.1),
				"fore_l": Vector3(0.3, 0, 0),
				"chest": Vector3(0.1, -0.7, 0),
				"head": Vector3(0, 0.7, 0),
			},
			{
				"arm_r": Vector3(1.6, 0, -0.1),
				"fore_r": Vector3(0.05, 0, 0),
				"arm_l": Vector3(-0.3, 0, -0.6),
				"chest": Vector3(-0.2, 0.55, 0),
				"head": Vector3(0.1, -0.5, 0),
			},
			{
				"arm_r": Vector3(1.5, 0, -0.25),
				"fore_r": Vector3(0.2, 0, 0),
				"arm_l": Vector3(-0.3, 0, -0.6),
				"chest": Vector3(-0.2, 0.6, 0),
				"head": Vector3(0.1, -0.55, 0),
			},
		],
	],
	&"shoot":
	[
		[
			{
				"arm_l": Vector3(1.55, 0, -0.15),
				"fore_l": Vector3(0.05, 0, 0),
				"arm_r": Vector3(1.45, 0, -0.5),
				"fore_r": Vector3(0.6, 0, 0),
				"chest": Vector3(0, -0.5, 0),
				"head": Vector3(0, 0.45, 0),
			},
			{
				"arm_l": Vector3(1.6, 0, -0.15),
				"fore_l": Vector3(0.05, 0, 0),
				"arm_r": Vector3(1.3, 0, 0.9),
				"fore_r": Vector3(1.9, 0, 0),
				"chest": Vector3(0.08, -0.6, 0),
				"head": Vector3(0, 0.55, 0),
			},
			{
				"arm_l": Vector3(1.75, 0, -0.2),
				"fore_l": Vector3(0.15, 0, 0),
				"arm_r": Vector3(1.0, 0, 1.2),
				"fore_r": Vector3(1.6, 0, 0),
				"chest": Vector3(0.15, -0.5, 0),
				"head": Vector3(0, 0.45, 0),
			},
		],
	],
	&"draw":
	[
		[
			{
				"arm_r": Vector3(0.7, 0, -0.9),
				"fore_r": Vector3(1.0, 0, 0),
				"arm_l": Vector3(0.6, 0, 0.3),
				"chest": Vector3(-0.45, 0.8, 0),
				"spine": Vector3(-0.3, 0.2, 0),
				"head": Vector3(0.5, -0.8, 0),
			},
			{
				"arm_r": Vector3(1.5, 0, 1.1),
				"fore_r": Vector3(0.1, 0, 0),
				"arm_l": Vector3(0.2, 0, -0.5),
				"chest": Vector3(-0.3, -0.6, 0),
				"spine": Vector3(-0.2, -0.2, 0),
				"head": Vector3(0.4, 0.6, 0),
			},
			{
				"arm_r": Vector3(1.2, 0, 1.6),
				"fore_r": Vector3(0.1, 0, 0),
				"arm_l": Vector3(0.1, 0, -0.7),
				"chest": Vector3(-0.3, -0.8, 0),
				"spine": Vector3(-0.2, -0.3, 0),
				"head": Vector3(0.4, 0.85, 0),
			},
		],
	],
	&"roar":
	[
		[
			{
				"arm_r": Vector3(0.9, 0, 0.3),
				"arm_l": Vector3(0.9, 0, -0.3),
				"fore_r": Vector3(1.4, 0, 0),
				"fore_l": Vector3(1.4, 0, 0),
				"chest": Vector3(-0.45, 0, 0),
				"spine": Vector3(-0.2, 0, 0),
				"head": Vector3(-0.2, 0, 0),
			},
			{
				"arm_r": Vector3(0.3, 0, 1.25),
				"arm_l": Vector3(0.3, 0, -1.25),
				"arm2_r": Vector3(0, 0, 0.7),
				"arm2_l": Vector3(0, 0, -0.7),
				"fore_r": Vector3(0.9, 0, 0),
				"fore_l": Vector3(0.9, 0, 0),
				"chest": Vector3(0.45, 0, 0),
				"spine": Vector3(0.15, 0, 0),
				"neck": Vector3(0.1, 0, 0),
				"head": Vector3(0.5, 0, 0),
				"wing_r": Vector3(0, 0, 0.45),
				"wing_l": Vector3(0, 0, -0.45),
			},
			{
				"arm_r": Vector3(0.4, 0, 1.1),
				"arm_l": Vector3(0.4, 0, -1.1),
				"fore_r": Vector3(0.9, 0, 0),
				"fore_l": Vector3(0.9, 0, 0),
				"chest": Vector3(0.35, 0, 0),
				"head": Vector3(0.4, 0, 0),
			},
		],
	],
	# Для четвероногих: укус и огненное дыхание.
	&"bite":
	[
		[
			{
				"neck": Vector3(0.35, 0, 0),
				"head": Vector3(0.3, 0, 0),
				"chest": Vector3(0.12, 0, 0),
				"spine": Vector3(-0.1, 0, 0),
			},
			{
				"neck": Vector3(-0.35, 0, 0.2),
				"head": Vector3(0.15, 0, 0.3),
				"chest": Vector3(-0.1, 0, 0),
				"arm_l": Vector3(0.7, 0, 0),
				"arm_r": Vector3(0.7, 0, 0),
			},
			{
				"neck": Vector3(-0.3, 0.35, -0.2),
				"head": Vector3(0.05, 0.3, -0.35),
				"chest": Vector3(-0.1, 0, 0),
			},
		],
	],
	&"breath":
	[
		[
			{
				"neck": Vector3(0.55, 0, 0),
				"head": Vector3(0.35, 0, 0),
				"chest": Vector3(0.2, 0, 0),
			},
			{
				"neck": Vector3(-0.15, 0.25, 0),
				"head": Vector3(0.1, 0.15, 0),
				"chest": Vector3(-0.05, 0, 0),
			},
			{
				"neck": Vector3(-0.15, -0.3, 0),
				"head": Vector3(0.1, -0.2, 0),
			},
		],
	],
}
## Приёмы без оружия можно бить и с другой руки.
const MIRRORED: Array[StringName] = [&"claws", &"cast"]


## Случайный вариант приёма: три позы.
static func pick(kind: StringName) -> Array:
	var stages: Array = POSES[kind].pick_random()
	if kind in MIRRORED and randf() < 0.5:
		stages = stages.map(_mirror)
	return stages


## Ноги под удар: шаг вперёд, для удара по земле присед.
static func legs(kind: StringName) -> Dictionary:
	match kind:
		&"slam":
			return CROUCH
		&"swing", &"claws", &"draw":
			return STEP
	return {}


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
