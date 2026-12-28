class_name SentinelWork
extends Working
## Око: глаз поднимается над улицей и сам жжёт взглядом всех, кого видит.

const PAUSE := 0.4
const RAY_WIDTH := 0.09
const HEIGHT := 4.4
const EYE := preload("res://fx/shaders/eye.gdshader")

var _eye: Node3D
var _lid: ShaderMaterial
var _rays: Array[MeshInstance3D] = []
var _pause := 0.6


func _begin() -> void:
	global_position = ground(ahead(6.0))
	_eye = Node3D.new()
	_eye.position.y = HEIGHT
	add_child(_eye)
	_lid = ShaderMaterial.new()
	_lid.shader = EYE
	_lid.set_shader_parameter(&"tint", Color(color(), 1.0))
	_lid.set_shader_parameter(&"drops", 0.0)
	var ball := Fx.part(_eye, FxMaterials.plane(), _lid)
	ball.rotation.x = PI * 0.5
	ball.scale = Vector3.ONE * spec.size * 2.0
	var ring := FxMaterials.two_color(FxMaterials.ARC, accent(), color(), 1.6)
	ring.set_shader_parameter(&"head", 1.05)
	var halo := Fx.part(_eye, FxShapes.arc(TAU * 0.95, 0.9), ring)
	halo.rotation.x = PI * 0.5
	halo.scale = Vector3.ONE * spec.size * 2.3
	lamp(_eye, 14.0)
	for i in spec.amount:
		var ray := rod(i)
		ray.visible = false
		_rays.append(ray)


func _work(delta: float) -> void:
	_pause -= delta
	_blink()
	for ray in _rays:
		ray.visible = ray.visible and _pause > PAUSE * 0.45
	if _pause > 0.0:
		return
	_pause = PAUSE
	var from := _eye.global_position
	var seen: Array[Enemy] = []
	for i in _rays.size():
		var enemy := Targeting.nearest(get_tree(), from, spec.reach, seen)
		if enemy == null:
			return
		seen.append(enemy)
		if is_walled(from, enemy.center()):
			continue
		_rays[i].visible = true
		span(_rays[i], from, enemy.center(), RAY_WIDTH)
		spark(enemy.center(), 0.9, i)
		hit(enemy)


## Веки расходятся и смыкаются, а сам глаз всегда виден вампиру.
func _blink() -> void:
	_lid.set_shader_parameter(
		&"open", minf(age * 3.0, 1.0) * minf((spec.duration - age) * 5.0, 1.0)
	)
	var camera := get_viewport().get_camera_3d()
	if camera and camera.global_position.distance_to(_eye.global_position) > 0.5:
		_eye.look_at(camera.global_position)


func _finish() -> void:
	burst(_eye.global_position, spec.size * 2.0)
