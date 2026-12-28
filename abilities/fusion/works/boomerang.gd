class_name BoomerangWork
extends Working
## Диск: летит туда, куда смотрит вампир, режет всех насквозь и возвращается в руку.
## Пойманный диск почти сразу готов к новому броску.

const SPEED := 24.0
const TURN := 5.0
const CATCH := 1.8
## Какая доля перезарядки остаётся, если диск пойман.
const CAUGHT := 0.35

var _velocity := Vector3.ZERO
var _flown := 0.0
var _disc: Node3D


func _begin() -> void:
	var line := context.launch_line(1.2)
	global_position = line[0]
	_velocity = line[1] * SPEED
	_disc = Node3D.new()
	add_child(_disc)
	var hub := orb(spec.size * 0.35)
	# Сплюснутая середина: это диск, а не шар.
	hub.scale.y *= 0.22
	_disc.add_child(hub)
	_disc.rotation.z = 0.25
	for i in 3:
		var mat := FxMaterials.two_color(FxMaterials.ARC, color_of(i), color_of(i + 1), 2.2)
		mat.set_shader_parameter(&"head", 1.05)
		var blade := Fx.part(_disc, FxShapes.arc(TAU / 3.0, 0.5), mat)
		blade.scale = Vector3.ONE * spec.size
		blade.rotation.y = TAU * i / 3.0
	lamp(self)
	add_child(Ribbon.create(self, color(), spec.size * 0.3))


func _work(delta: float) -> void:
	_disc.rotate_object_local(Vector3.UP, delta * 22.0)
	_flown += SPEED * delta
	var home := context.hand()
	var is_back := _flown > spec.reach
	var wanted := home if is_back else context.aim_point(spec.reach)
	var way := (wanted - global_position).normalized()
	_velocity = _velocity.lerp(way * SPEED, minf(delta * (TURN * 2.0 if is_back else TURN), 1.0))
	var next := global_position + _velocity * delta
	if not is_back and is_walled(global_position, next):
		_flown = spec.reach
		spark(global_position, 1.2, 1)
	global_position = next
	for enemy in foes(global_position, spec.size):
		if graze(enemy, 1.0, _velocity.normalized() * 4.0, 0.45):
			spark(enemy.center(), 1.0, int(_flown))
	if is_back and global_position.distance_to(home) < CATCH:
		_return()


func _return() -> void:
	Fx.sparks(world(), global_position, accent(), 0.7)
	context.source.cooldown_left *= CAUGHT
	queue_free()
