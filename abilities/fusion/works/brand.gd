class_name BrandWork
extends Working
## Клеймо: один взмах метит всех перед вампиром. Метки ждут, а потом рвутся цепью,
## и каждая следующая сильнее предыдущей.

const FUSE := 1.1
const GAP := 0.13
const HALF_ANGLE := 1.0
const GROWTH := 0.12
const MOST_SHARE := 2.0


class Mark:
	var enemy: Enemy
	var sign: Node3D
	var at := Vector3.ZERO


var _marks: Array[Mark] = []
var _torn := 0


func _begin() -> void:
	var from := context.position()
	var forward := context.forward()
	var eyes := from + Vector3.UP * 1.35
	for i in 2:
		Slash.cut(world(), eyes, forward, 0.5 - i, color_of(i), spec.reach * 0.6)
	context.shake(0.2)
	var struck := Targeting.in_cone(get_tree(), from, forward, spec.reach, HALF_ANGLE)
	for enemy in struck.slice(0, spec.amount):
		hit(enemy, 0.4)
		_brand(enemy)


func _brand(enemy: Enemy) -> void:
	var mark := Mark.new()
	mark.enemy = enemy
	mark.sign = Node3D.new()
	mark.sign.top_level = true
	add_child(mark.sign)
	mark.sign.add_child(token(0.26, _marks.size()))
	var ring := FxMaterials.two_color(FxMaterials.ARC, accent(), color(), 2.0)
	ring.set_shader_parameter(&"head", 1.05)
	Fx.part(mark.sign, FxShapes.arc(TAU * 0.95, 0.8), ring).scale = Vector3.ONE * 0.6
	_marks.append(mark)


func _work(delta: float) -> void:
	for mark in _marks:
		if is_instance_valid(mark.enemy):
			mark.at = mark.enemy.center()
			if is_instance_valid(mark.sign):
				var lift := mark.enemy.data.height * 0.5 + 0.8
				mark.sign.global_position = mark.at + Vector3.UP * lift
		if is_instance_valid(mark.sign):
			mark.sign.rotate_y(delta * 6.0)
	while _torn < _marks.size() and age > FUSE + _torn * GAP:
		_tear(_torn)
		_torn += 1
	if _torn >= _marks.size():
		queue_free()


func _tear(index: int) -> void:
	var mark := _marks[index]
	mark.sign.queue_free()
	burst(mark.at, spec.size * 0.7)
	EventBus.impact.emit(mark.at, 0.3)
	if index > 0:
		Lightning.strike(world(), _marks[index - 1].at, mark.at, color_of(index), 0.1, 0.3)
	hit_area(mark.at, spec.size, minf(1.0 + GROWTH * index, MOST_SHARE), 6.0)
