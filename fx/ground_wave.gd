class_name GroundWave
extends Node3D
## Кольцо, бегущее по земле. Ранит один раз тех, кто не успел подпрыгнуть.

const WIDTH := 0.9
## Чьи ноги выше этого, того волна не задевает.
const CLEARANCE := 0.7
const HEIGHT := 0.8

var reach := 16.0
var speed := 13.0
var wait := 0.0
var color := Color.WHITE
var hit: Hit
var against_monsters := false

var _radius := 0.5
var _struck: Array[Actor] = []
var _ring: MeshInstance3D


func place(parent: Node, at: Vector3) -> void:
	parent.add_child(self)
	global_position = Surface.below(get_world_3d(), at) + Vector3.UP * 0.05


func _ready() -> void:
	_ring = MeshInstance3D.new()
	_ring.mesh = FxMaterials.tube()
	_ring.material_override = FxMaterials.glow(Color(color, 0.45), 1.5)
	_ring.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ring.position.y = HEIGHT * 0.5
	_ring.visible = false
	add_child(_ring)


func _physics_process(delta: float) -> void:
	wait -= delta
	if wait > 0.0:
		return
	_radius += speed * delta
	if _radius >= reach:
		queue_free()
		return
	_ring.visible = true
	_ring.scale = Vector3(_radius, HEIGHT * (1.0 - _radius / reach * 0.6), _radius)
	for victim in Targeting.victims(get_tree(), against_monsters):
		if victim not in _struck and _reaches(victim):
			_struck.append(victim)
			hit.source = global_position
			victim.take_hit(hit)


func _reaches(victim: Actor) -> bool:
	var to := victim.global_position - global_position
	var away := Vector2(to.x, to.z).length() - victim.girth()
	return absf(away - _radius) < WIDTH and to.y < CLEARANCE and to.y > -2.0
