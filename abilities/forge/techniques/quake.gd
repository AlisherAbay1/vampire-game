class_name QuakeTechnique
extends Technique
## Землетряс: молот вырастает до исполинского и бьёт оземь. От удара кольцами дыбится земля.

const MODEL := preload("res://assets/models/maul.glb")
const LENGTH := 0.95
const FALL_TIME := 0.2
const RING_DELAY := 0.13
const RAISED := -0.6
const AHEAD := 0.5
const RISE := 0.1
const SINK := 0.45

var _from := Vector3.ZERO
var _center := Vector3.ZERO
var _way := Vector3.FORWARD
var _maul: Node3D
var _rings := 0


func _begin() -> void:
	_way = context.forward()
	_from = ground(context.position() + _way * AHEAD)
	_center = ground(_from + _way * _size() * LENGTH)
	_maul = take(MODEL)
	topple(_maul, _from, _way, RAISED, _size())


## Молот вдвое меньше круга, который он поднимает.
func _size() -> float:
	return spec.size * 0.5


func _work(_delta: float) -> void:
	var fall := minf(age / FALL_TIME, 1.0)
	var gone := 1.0 - smoothstep(0.45, 0.7, age)
	topple(_maul, _from, _way, lerpf(RAISED, PI * 0.45, fall * fall), maxf(_size() * gone, 0.01))
	if _rings < spec.amount and age >= FALL_TIME + RING_DELAY * _rings:
		_raise_ring()
		_rings += 1


## Первое кольцо это сам удар, дальше волна идёт наружу.
func _raise_ring() -> void:
	var outer := spec.size * (_rings + 1.0) / spec.amount
	var inner := spec.size * float(_rings) / spec.amount
	if _rings == 0:
		burst(_center + Vector3.UP * 0.5, outer * 1.2)
		NovaFx.quake(world(), _center, color(), spec.size)
	EventBus.impact.emit(_center, 1.0 - 0.2 * _rings)
	var count := 6 + _rings * 5
	for i in count:
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 0.5 * _rings) / count)
		_raise_slab(_center + out * (inner + outer) * 0.5, out, i)
	for enemy in foes(_center, outer):
		if enemy.gap_to(_center) >= inner - 0.5:
			hit(enemy, 1.0, Vector3.UP * 8.0)


## Плита выворачивается из земли наружу, на изломе светится природа.
func _raise_slab(at: Vector3, out: Vector3, index: int) -> void:
	var spot := ground(at)
	if FxMaterials.blocks_view(world(), spot):
		return
	var slab := Node3D.new()
	add_child(slab)
	var height := randf_range(1.1, 1.9)
	var turn := Basis.looking_at(-out) * Basis(Vector3.RIGHT, -randf_range(0.35, 0.7))
	slab.global_transform = Transform3D(turn, spot + Vector3.DOWN * height)
	var stone := FxMaterials.stone(color_of(index).lerp(Color(0.3, 0.27, 0.25), 0.8))
	var plate := Fx.part(slab, FxMaterials.box(), stone)
	plate.scale = Vector3(randf_range(0.8, 1.3), height, 0.35)
	var seam := Fx.part(slab, FxMaterials.box(), FxMaterials.glow(color_of(index), 1.8))
	seam.scale = Vector3(plate.scale.x * 0.8, 0.07, 0.4)
	seam.position.y = height * randf_range(0.1, 0.35)
	var tween := slab.create_tween()
	tween.tween_property(slab, "global_position", spot + Vector3.UP * height * 0.25, RISE)
	tween.tween_interval(0.25)
	tween.tween_property(slab, "global_position", spot + Vector3.DOWN * height, SINK)
