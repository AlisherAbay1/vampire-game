class_name TempestTechnique
extends Technique
## Смерч: цеп раскручивается над землёй, засасывает врагов, кружит их и расшвыривает.
## Идёт туда, куда смотрит вампир.

const MODEL := preload("res://assets/models/chainstaff.glb")
const LENGTH := 1.03
const HEIGHT := 1.0
const FUNNEL := 4
const SPEED := 9.0
const SPIN := 22.0
const PASS := 0.24
const PULL := 11.0

var _hub: Node3D
var _rings: Array[MeshInstance3D] = []


func _begin() -> void:
	global_position = ground(ahead(5.0))
	_hub = rotor(MODEL, LENGTH)
	_hub.position.y = HEIGHT
	# Воронка: дуги обеих природ поднимаются от цепа и расширяются.
	for i in FUNNEL:
		var mat := FxMaterials.two_color(FxMaterials.ARC, color_of(i), color_of(i + 1), 1.3)
		mat.set_shader_parameter(&"head", 1.05)
		var ring := Fx.part(self, FxShapes.arc(4.6, 0.72), mat)
		ring.position.y = HEIGHT + 0.9 * (i + 1)
		ring.rotation = Vector3(randf_range(-0.12, 0.12), randf() * TAU, 0)
		_rings.append(ring)
	Fx.dust(world(), global_position, spec.size, color())
	lamp(_hub, 12.0)


func _process(delta: float) -> void:
	super(delta)
	var grown := smoothstep(0.0, 0.2, age) * smoothstep(0.0, 0.15, spec.duration - age)
	_hub.rotate_object_local(Vector3.UP, -SPIN * delta)
	_hub.scale = Vector3.ONE * maxf(spec.size * grown, 0.01)
	for i in _rings.size():
		_rings[i].rotate_y(-SPIN * delta * (0.75 - 0.1 * i))
		_rings[i].scale = Vector3.ONE * maxf(spec.size * grown * (0.45 + 0.17 * i), 0.01)


func _work(delta: float) -> void:
	if not context.is_remote():
		var goal := ground(context.aim_point(spec.reach))
		global_position = ground(global_position.move_toward(goal, SPEED * delta))
	pull(global_position, spec.size * 1.8, PULL)
	for enemy in foes(global_position, spec.size):
		if graze(enemy, 1.0, Vector3.UP * 2.5, PASS):
			spark(enemy.center(), 0.8, int(age * 9.0))


func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size)
	Fx.shockwave(world(), global_position, accent(), spec.size * 1.6, color())
	EventBus.impact.emit(global_position, 0.6)
	hit_area(global_position, spec.size * 1.2, 1.5, 20.0)
