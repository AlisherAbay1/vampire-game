class_name HitIndicator
extends Control
## Дуга вокруг прицела показывает, откуда ударили.

const RADIUS := 130.0
const DURATION := 0.9

## x: угол, y: оставшееся время.
var _hits: Array[Vector2] = []


func _ready() -> void:
	set_process(false)


func add(angle: float) -> void:
	_hits.append(Vector2(angle, DURATION))
	set_process(true)


func _process(delta: float) -> void:
	for i in range(_hits.size() - 1, -1, -1):
		_hits[i].y -= delta
		if _hits[i].y <= 0.0:
			_hits.remove_at(i)
	queue_redraw()
	set_process(not _hits.is_empty())


func _draw() -> void:
	for hit in _hits:
		var middle := hit.x - PI * 0.5
		var color := Color(1, 0.1, 0.1, hit.y)
		draw_arc(size * 0.5, RADIUS, middle - 0.35, middle + 0.35, 16, color, 9.0, true)
