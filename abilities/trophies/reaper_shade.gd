class_name ReaperShadeWork
extends Working
## Тень жнеца: великан с косой встаёт перед вампиром, идёт вперёд и косит всё вокруг себя.
## Почти мёртвых жнёт насмерть, а их души бросаются на живых.

const MODEL := preload("res://assets/models/reaper_3.glb")
const HEIGHT_SCALE := 1.7
const RISE := 0.5
const DEPTH := 7.0
const PACE := 3.2
## Кого он жнёт насмерть и во сколько раз сильнее обычного удара.
const DOOMED := 0.35
const REAPING := 8.0
const SWING := 0.22
## Насколько сквозь него видно врагов.
const HAUNT := 0.3

var _shade: Node3D
var _way := Vector3.FORWARD
var _rest := RISE
var _swings := 0
var _turn := 0.0
var _souls := Volley.new()


func _begin() -> void:
	_way = context.forward()
	global_position = ground(ahead(6.0))
	_souls.speed = 15.0
	_souls.on_land = _on_soul_landed
	add_child(_souls)
	_shade = Node3D.new()
	add_child(_shade)
	var figure: Node3D = MODEL.instantiate()
	figure.scale = Vector3.ONE * HEIGHT_SCALE
	_shade.add_child(figure)
	for part: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
		CreatureSkin.apply(part)
		CreatureSkin.haunt(part)
		part.set_instance_shader_parameter(&"fade", HAUNT)
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shade.basis = Basis.looking_at(_way)
	_shade.position.y = -DEPTH
	var smoke := Puffs.trail(Puffs.flame_mesh(1.3, accent(), color()), 34, 1.1, 1.8)
	smoke.gravity = Vector3.UP * 2.5
	add_child(smoke)
	lamp(self, 13.0)
	Fx.runes(world(), global_position + Vector3.UP * 0.1, color(), accent(), 4.0, 1.2)
	Fx.pillar(world(), global_position, color(), accent(), 2.0, 14.0)


func _work(delta: float) -> void:
	_shade.position.y = move_toward(_shade.position.y, 0.0, DEPTH / RISE * delta)
	if spec.duration - age < 0.4:
		_shade.position.y = -DEPTH * (1.0 - (spec.duration - age) / 0.4)
		return
	_turn = move_toward(_turn, 0.0, delta * TAU / SWING * 0.25)
	_shade.basis = Basis.looking_at(_way) * Basis(Vector3.UP, _turn)
	_step(delta)
	_rest -= delta
	if _rest <= 0.0:
		_rest = (spec.duration - RISE - 0.4) / spec.amount
		_swing()


## Идёт к ближайшей толпе, но не сквозь стены.
func _step(delta: float) -> void:
	var prey := quarry(global_position + _way * 4.0, spec.reach)
	if prey:
		var to := prey.global_position - global_position
		to.y = 0.0
		if to.length() > 1.5:
			_way = _way.slerp(to.normalized(), minf(delta * 3.0, 1.0)).normalized()
	var next := global_position + _way * PACE * delta
	if not is_walled(global_position + Vector3.UP, next + Vector3.UP + _way):
		global_position = ground(next)


func _swing() -> void:
	var side := 1.0 if _swings % 2 == 0 else -1.0
	_turn = side * PI * 0.8
	var at := global_position + Vector3.UP * 1.7
	for i in 2:
		var tilt := Basis.looking_at(_way) * Basis(Vector3.BACK, side * (0.14 - i * 0.2))
		Slash.arc(world(), at, tilt, color_of(i), spec.size * (1.0 - i * 0.25), 4.4, 0.5, 0.35)
	EventBus.impact.emit(global_position, 0.5)
	for enemy in foes(global_position, spec.size):
		_reap(enemy)
	_swings += 1


func _reap(enemy: Enemy) -> void:
	var is_doomed := enemy.health.share() < DOOMED and enemy is not Boss
	var from := enemy.center()
	hit(enemy, REAPING if is_doomed else 1.0, (from - global_position).normalized() * 8.0)
	if not is_doomed:
		spark(from, 0.9, _swings)
		return
	Streams.soul(world(), from, context.caster, color(), accent())
	var skip: Array[Enemy] = [enemy]
	var next := Targeting.nearest(get_tree(), from, spec.reach, skip)
	if next:
		var skull := MeshInstance3D.new()
		skull.mesh = ProjectileLook.skull(0.34, color())
		skull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_souls.launch(skull, from, next, _swings)


func _on_soul_landed(prey: Enemy, at: Vector3, index: int) -> void:
	spark(at, 1.4, index)
	if prey:
		hit(prey, 1.0)


func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size * 0.5)
	for enemy in foes(global_position, spec.size):
		_reap(enemy)
