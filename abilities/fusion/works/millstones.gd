class_name MillstonesWork
extends Working
## Жернова: два кольца лезвий крутятся навстречу друг другу, затягивают врагов и мелют.

const HEIGHTS: Array[float] = [0.5, 1.6]
const SPIN := 5.5
const TICK := 0.28

var _rings: Array[Node3D] = []
var _tick := 0.0
var _count := 0


func _begin() -> void:
	global_position = ground(context.landing_point(spec.reach))
	for i in 2:
		var ring := Node3D.new()
		ring.position.y = HEIGHTS[i]
		add_child(ring)
		var teeth := spec.amount
		for tooth in teeth:
			var angle := TAU * tooth / teeth
			var blade := token(0.42, i)
			blade.position = Vector3(cos(angle), 0, sin(angle)) * spec.size
			blade.rotation.y = -angle
			ring.add_child(blade)
		var mat := FxMaterials.two_color(FxMaterials.ARC, color_of(i), color_of(i + 1), 1.8)
		mat.set_shader_parameter(&"head", 1.05)
		Fx.part(ring, FxShapes.arc(TAU * 0.97, 0.72), mat).scale = Vector3.ONE * spec.size * 1.12
		_rings.append(ring)
	lamp(self, 12.0)


func _work(delta: float) -> void:
	# Кольца сжимаются к концу, и мелют всё чаще.
	var grip := lerpf(1.0, 0.45, smoothstep(0.4, 1.0, age / spec.duration))
	var shown := minf(age * 4.0, 1.0) * grip
	for i in 2:
		_rings[i].rotation.y += delta * SPIN * (1.0 if i == 0 else -1.0) / grip
		_rings[i].scale = Vector3(shown, 1.0, shown)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = TICK * grip
	_count += 1
	var radius := spec.size * grip
	for enemy in foes(global_position, spec.size * 1.2):
		var to := global_position - enemy.global_position
		to.y = 0.0
		var around := to.normalized().cross(Vector3.UP) * (5.0 if _count % 2 else -5.0)
		enemy.mover.push(to.limit_length(1.0) * 6.0 + around)
		if enemy.gap_to(global_position) <= radius + 0.4:
			hit(enemy, 1.0, to.limit_length(1.0) * 6.0 + around)
			spark(enemy.center(), 0.8, _count)


func _finish() -> void:
	burst(global_position + Vector3.UP, spec.size * 0.8)
	Slash.flurry(world(), global_position + Vector3.UP, color(), spec.size, 5)
	hit_area(global_position, spec.size, 2.0, 12.0)
