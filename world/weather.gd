class_name Weather
extends CPUParticles3D
## Частицы в воздухе вокруг игрока: пепел, снег или искры.

enum Kind { ASH, SNOW, EMBERS }

const HEIGHT := 5.0

var _target: Node3D


func _physics_process(_delta: float) -> void:
	if _target:
		global_position = _target.global_position + Vector3.UP * HEIGHT


func start(kind: Kind, target: Node3D) -> void:
	_target = target
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(18, 7, 18)
	direction = Vector3.UP
	spread = 180.0
	initial_velocity_max = 0.5
	lifetime = 7.0
	match kind:
		Kind.ASH:
			mesh = FxMaterials.puff_mesh(0.09, Color(1.0, 0.45, 0.25, 0.8), 1.6)
			amount = 90
			gravity = Vector3(0.25, 0.06, 0.1)
		Kind.SNOW:
			mesh = FxMaterials.puff_mesh(0.1, Color(0.9, 0.95, 1.0, 0.85), 1.1)
			amount = 420
			gravity = Vector3(0.35, -0.55, 0.2)
			tangential_accel_max = 0.3
		Kind.EMBERS:
			mesh = FxMaterials.puff_mesh(0.11, Color(1.0, 0.4, 0.08, 0.95), 3.0)
			amount = 220
			gravity = Vector3(0.15, 0.55, -0.1)
	preprocess = lifetime
	emitting = true
