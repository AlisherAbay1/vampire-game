class_name Spinner
extends Node3D
## Часть постройки, которая всё время крутится: крылья мельницы, колесо обозрения, луч маяка.

## Обороты вокруг осей, радиан в секунду.
var speed := Vector3.ZERO
## Подвешенное к колесу: как его ни крути, висит ровно.
var _hanging: Array[Node3D] = []


static func create(at: Vector3, turns: Vector3) -> Spinner:
	var spinner := Spinner.new()
	spinner.position = at
	spinner.speed = turns
	return spinner


func hang(thing: Node3D, at: Vector3) -> void:
	thing.reparent(self, false)
	thing.position = at
	_hanging.append(thing)


func _process(delta: float) -> void:
	basis *= Basis.from_euler(speed * delta)
	for thing in _hanging:
		thing.global_basis = Basis.IDENTITY
