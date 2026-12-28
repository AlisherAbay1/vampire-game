class_name Weather
extends CPUParticles3D
## Частицы в воздухе вокруг игрока: от пепла до ливня.

enum Kind { ASH, SNOW, EMBERS, RAIN, SAND, LEAVES, SPORES }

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
		Kind.RAIN:
			mesh = _streak(Color(0.62, 0.78, 0.86, 0.34), 0.9)
			amount = 520
			lifetime = 1.1
			direction = Vector3(0.12, -1.0, 0.05)
			spread = 2.0
			initial_velocity_min = 17.0
			initial_velocity_max = 22.0
			gravity = Vector3.ZERO
			particle_flag_align_y = true
			emission_box_extents.y = 3.0
		Kind.SAND:
			mesh = _streak(Color(0.95, 0.7, 0.42, 0.42), 0.32)
			amount = 340
			lifetime = 3.0
			direction = Vector3(1.0, 0.03, 0.35)
			spread = 7.0
			initial_velocity_min = 6.0
			initial_velocity_max = 12.0
			gravity = Vector3.ZERO
			particle_flag_align_y = true
		Kind.LEAVES:
			mesh = _leaf(Color(0.85, 0.36, 0.08))
			amount = 90
			gravity = Vector3(0.7, -0.5, 0.25)
			angle_max = 360.0
			angular_velocity_min = -160.0
			angular_velocity_max = 160.0
			particle_flag_rotate_y = true
			tangential_accel_max = 0.7
		Kind.SPORES:
			mesh = FxMaterials.puff_mesh(0.085, Color(0.35, 1.0, 0.8, 0.95), 2.6)
			amount = 200
			gravity = Vector3(0.08, 0.13, -0.06)
			tangential_accel_max = 0.2
	preprocess = lifetime
	emitting = true


## Капля или песчинка, вытянутая по полёту.
static func _streak(color: Color, length: float) -> Mesh:
	var drop := BoxMesh.new()
	drop.size = Vector3(0.012, length, 0.012)
	var mat := FxMaterials.glow(color, 0.25)
	drop.material = mat
	return drop


static func _leaf(color: Color) -> Mesh:
	var leaf := PrismMesh.new()
	leaf.size = Vector3(0.09, 0.14, 0.008)
	leaf.material = FxMaterials.sheet(color, 0.25)
	return leaf
