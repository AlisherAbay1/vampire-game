class_name Ash
extends CPUParticles3D
## Тлеющий пепел в воздухе вокруг игрока.

@export var target: Node3D


func _ready() -> void:
	mesh = Fx.puff_mesh(0.09, Color(1.0, 0.45, 0.25, 0.8), 1.6)
	amount = 90
	lifetime = 7.0
	preprocess = 7.0
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(18, 6, 18)
	gravity = Vector3(0.25, 0.06, 0.1)
	direction = Vector3.UP
	spread = 180.0
	initial_velocity_max = 0.5


func _physics_process(_delta: float) -> void:
	global_position = target.global_position + Vector3.UP * 5.0
