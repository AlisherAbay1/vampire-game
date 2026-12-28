class_name TrailWork
extends Working
## Тропа: по взгляду убегает горящая дорожка, вампир ускоряется, и земля под его ногами
## тоже остаётся гореть. Замкнёшь круг, и всё внутри него взорвётся.

const STEP := 1.3
const LIFE := 4.0
const SPEED_UP := 1.45
const TICK := 0.35
## Сколько шагов должно пройти, прежде чем тропа может замкнуться.
const LOOP := 7
## Дорожка вперёд: сколько следов и как быстро бежит.
const THROWN := 9
const THROW_GAP := 0.05


class Print:
	var at := Vector3.ZERO
	var left := LIFE
	var mark: Node3D


## Следы самого вампира. Из них складывается круг.
var _prints: Array[Print] = []
## Следы дорожки, брошенной вперёд. Пройти вдоль неё не значит замкнуть круг.
var _thrown: Array[Print] = []
var _next_thrown := 1
var _from := Vector3.ZERO
var _way := Vector3.FORWARD
var _tick := 0.0
var _count := 0


func _begin() -> void:
	_from = context.position()
	_way = context.forward()
	if not context.is_remote():
		context.caster.buffs.apply(context.ability.id, spec.duration, SPEED_UP, 1.0)


func _work(delta: float) -> void:
	_fade(_prints, delta)
	_fade(_thrown, delta)
	while _next_thrown <= THROWN and age >= _next_thrown * THROW_GAP:
		_throw()
	var here := ground(context.position())
	if _prints.is_empty() or _prints[-1].at.distance_to(here) > STEP:
		_leave(here)
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		_burn()


func _fade(steps: Array[Print], delta: float) -> void:
	for step in steps:
		step.left -= delta
		step.mark.scale = Vector3.ONE * clampf(step.left * 2.0, 0.01, 1.0)
	while not steps.is_empty() and steps[0].left <= 0.0:
		steps.pop_front().mark.queue_free()


## Ещё один след дорожки. Стена её обрывает.
func _throw() -> void:
	var at := _from + _way * STEP * _next_thrown
	_next_thrown += 1
	if is_walled(_from + Vector3.UP, at + Vector3.UP):
		_next_thrown = THROWN + 1
		return
	var step := _print(ground(at))
	_thrown.append(step)
	spark(step.at + Vector3.UP * 0.6, 1.3, _count)


func _leave(at: Vector3) -> void:
	_prints.append(_print(at))
	for i in _prints.size() - LOOP:
		if _prints[i].at.distance_to(at) < STEP * 1.1:
			_close(i)
			return


func _print(at: Vector3) -> Print:
	var step := Print.new()
	step.at = at
	step.mark = Node3D.new()
	step.mark.top_level = true
	add_child(step.mark)
	step.mark.global_position = at + Vector3.UP * 0.1
	_count += 1
	var disc := FxMaterials.two_color(FxMaterials.WAVE, color_of(_count), color_of(_count + 1), 1.6)
	Fx.part(step.mark, FxMaterials.plane(), disc).scale = Vector3.ONE * spec.size
	var tongue := token(0.22, _count)
	tongue.position.y = 0.35
	step.mark.add_child(tongue)
	return step


func _burn() -> void:
	for enemy in Targeting.all(get_tree()):
		for step: Print in _prints + _thrown:
			if enemy.gap_to(step.at) < spec.size and graze(enemy, 0.8, Vector3.ZERO, TICK):
				spark(step.at + Vector3.UP * 0.6, 1.0, _count)
				break


## Круг замкнулся: бьёт всё, что оказалось внутри.
func _close(first: int) -> void:
	var outline := PackedVector2Array()
	var middle := Vector3.ZERO
	for step: Print in _prints.slice(first):
		outline.append(Vector2(step.at.x, step.at.z))
		middle += step.at
		spark(step.at + Vector3.UP * 0.5, 1.2, outline.size())
	middle /= outline.size()
	for enemy in Targeting.all(get_tree()):
		var spot := Vector2(enemy.global_position.x, enemy.global_position.z)
		if Geometry2D.is_point_in_polygon(spot, outline):
			hit(enemy, 4.0, Vector3.UP * 8.0)
			Fx.pillar(world(), enemy.global_position, color(), accent(), 0.8, 8.0)
	burst(middle + Vector3.UP, 3.0)
	EventBus.impact.emit(middle, 0.9)
	for step in _prints:
		step.mark.queue_free()
	_prints.clear()


func _finish() -> void:
	for step: Print in _prints + _thrown:
		spark(step.at + Vector3.UP * 0.4, 0.8, _count)
