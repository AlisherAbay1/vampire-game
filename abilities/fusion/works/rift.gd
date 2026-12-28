class_name RiftWork
extends Working
## Разрез: вампир проносится вперёд и оставляет за собой рассечённый воздух.
## Рана в воздухе раскрывается, тянет к себе врагов и захлопывается.

const DASH_TIME := 0.24
const DASH_SPEED := 46.0
const OPEN_AT := 0.5
const HEIGHT := 2.6

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _seams: Array[MeshInstance3D] = []
var _gap: MeshInstance3D
## Порезы поперёк пути: рану видно и с торца, оттуда, где остановился вампир.
var _cuts: Array[MeshInstance3D] = []


func _begin() -> void:
	_from = context.position()
	_to = _from
	if context.is_remote():
		var half := context.forward().cross(Vector3.UP) * spec.size * 1.5
		_from += half
		_to -= half
	elif not context.is_caster_busy():
		context.caster.motor.dash(DASH_SPEED * spec.size / 3.0, DASH_TIME, 1.4, _brush)
	var dark := FxMaterials.glow(Color(accent().darkened(0.85), 0.8), 0.6)
	dark.cull_mode = BaseMaterial3D.CULL_DISABLED
	_gap = Fx.part(self, FxMaterials.ball(), dark)
	_gap.top_level = true
	for i in 2:
		_seams.append(rod(i))
	for i in spec.amount:
		var mat := FxMaterials.two_color(FxMaterials.ARC, color_of(i), color_of(i + 1), 2.2)
		mat.set_shader_parameter(&"head", 1.05)
		var cut := Fx.part(self, FxShapes.arc(1.7, 0.6), mat)
		cut.top_level = true
		_cuts.append(cut)


## Метод, а не замыкание: рывок узнает, что разреза уже нет, и не тронет чужую память.
func _brush(enemy: Enemy, dir: Vector3) -> void:
	hit(enemy, 0.5, dir * 2.0)


func _work(_delta: float) -> void:
	if age < DASH_TIME + 0.05 and not context.is_remote():
		_to = context.position()
	var up := Vector3.UP * 1.2
	var open := smoothstep(OPEN_AT, OPEN_AT + 0.2, age) * smoothstep(0.0, 0.15, spec.duration - age)
	var middle := (_from + _to) * 0.5 + up
	var length := maxf(_from.distance_to(_to), 0.5)
	var way := (_to - _from) / length
	var side := way.cross(Vector3.UP).normalized()
	# Две светящиеся кромки расходятся вверх и вниз, между ними пустота.
	for i in 2:
		var bend := Vector3.UP * (0.02 + open * HEIGHT * 0.4) * (1.0 if i == 0 else -1.0)
		span(_seams[i], _from + up + bend * 0.2, _to + up + bend, 0.07 + open * 0.05)
	if side.length() > 0.5:
		var turn := Basis(way, Vector3.UP, -side)
		var stretch := Basis.from_scale(Vector3(length, maxf(open * HEIGHT, 0.02), 0.05))
		_gap.global_transform = Transform3D(turn * stretch, middle)
	for i in _cuts.size():
		var share := (i + 0.5) / _cuts.size()
		# Порезы появляются один за другим вслед за вампиром.
		var drawn := clampf((age - share * DASH_TIME) * 8.0, 0.01, 1.0)
		var turn := (
			Basis(Quaternion(Vector3.FORWARD, way)) if way.length() > 0.5 else Basis.IDENTITY
		)
		var tilt := Basis(Vector3.BACK, 0.9 if i % 2 else -0.9) * Basis(Vector3.RIGHT, PI * 0.5)
		var reach := drawn * (1.3 + open * 1.4)
		var cut := turn * tilt * Basis.from_scale(Vector3.ONE * reach)
		# Середина полумесяца лежит на самом пути.
		_cuts[i].global_transform = Transform3D(cut, _from.lerp(_to, share) + up + cut.z * 0.8)
	if open < 0.5:
		return
	for enemy in Targeting.all(get_tree()):
		var closest := Geometry3D.get_closest_point_to_segment(enemy.global_position, _from, _to)
		var gap := enemy.gap_to(closest)
		if gap < spec.size * 1.3:
			enemy.mover.push((closest - enemy.global_position).limit_length(1.0) * 9.0)
		if gap < spec.size * 0.6 and graze(enemy, 1.0, Vector3.ZERO, 0.25):
			spark(enemy.center(), 0.9, int(age * 5.0))


func _finish() -> void:
	var length := _from.distance_to(_to)
	var steps := maxi(int(length / 2.5), 1)
	for i in steps + 1:
		var at := _from.lerp(_to, float(i) / steps) + Vector3.UP * 1.2
		Slash.flurry(world(), at, color_of(i), spec.size * 0.8, 2)
		spark(at, spec.size * 0.7, i)
	EventBus.impact.emit((_from + _to) * 0.5, 0.6)
	for enemy in Targeting.all(get_tree()):
		var closest := Geometry3D.get_closest_point_to_segment(enemy.center(), _from, _to)
		if enemy.gap_to(closest) < spec.size:
			hit(enemy, 2.0, Vector3.UP * 6.0)
