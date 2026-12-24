class_name Structure
extends StaticBody3D
## Временная преграда, выросшая из земли: стена, столп или кольцо глыб.
## Её видят снаряды и ноги, а крупные твари проламывают.

enum Kind { STONE, ICE, THORNS, BONES }

const RISE_TIME := 0.22
const BREAK_REACH := 0.7

var size := Vector3(3, 4, 1)
var duration := 10.0
var kind := Kind.STONE
var color := Color(0.6, 0.5, 0.4)

var _time := 0.0
var _sinking := false


static func raise(
	parent: Node, at: Vector3, turn: float, extents: Vector3, look: Kind, seconds: float
) -> Structure:
	var structure := Structure.new()
	structure.size = extents
	structure.kind = look
	structure.duration = seconds
	structure.position = at + Vector3.DOWN * extents.y
	structure.rotation.y = turn
	parent.add_child(structure)
	EventBus.impact.emit(at, 0.3)
	return structure


func _ready() -> void:
	collision_layer = Layers.WORLD
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position.y = size.y * 0.5
	add_child(collision)
	StructureLook.build(self)
	var top := position + Vector3.UP * size.y
	_move_to(top, RISE_TIME)
	Fx.dust(get_parent(), top, maxf(size.x, size.z), color)


func _physics_process(delta: float) -> void:
	_time += delta
	if not _sinking and (_time >= duration or (_time > 1.0 and _is_being_rammed())):
		crumble()


func crumble() -> void:
	_sinking = true
	Fx.dust(get_parent(), global_position, maxf(size.x, size.z), color)
	_move_to(position + Vector3.DOWN * (size.y + 0.5), 0.5).tween_callback(queue_free)


func _is_being_rammed() -> bool:
	var reach := maxf(size.x, size.z) * 0.5 + BREAK_REACH
	return Targeting.in_radius(get_tree(), global_position, reach).any(
		func(enemy: Enemy) -> bool: return enemy.data.is_big() and enemy.is_on_wall()
	)


func _move_to(place: Vector3, time: float) -> Tween:
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", place, time).set_trans(Tween.TRANS_BACK).set_ease(
		Tween.EASE_OUT
	)
	return tween
