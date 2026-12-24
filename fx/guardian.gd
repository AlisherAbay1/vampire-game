class_name Guardian
extends Node3D
## Облик силы вокруг самого вампира: рёбра духа-великана или пламя внутренней энергии.

enum Kind { NONE, SPIRIT, FLAME }

const RIBS := 5

var kind := Kind.FLAME
var duration := 8.0
var color := Color.WHITE
var accent := Color.WHITE

var _time := 0.0


static func surround(
	owner_body: Node3D, look: Kind, seconds: float, tint: Color, second: Color
) -> void:
	if look == Kind.NONE:
		return
	var guardian := Guardian.new()
	guardian.kind = look
	guardian.duration = seconds
	guardian.color = tint
	guardian.accent = second
	owner_body.add_child(guardian)


func _ready() -> void:
	if kind == Kind.SPIRIT:
		_build_ribs()
	add_child(_build_flame())


func _process(delta: float) -> void:
	_time += delta
	if _time >= duration:
		queue_free()
		return
	var swell := minf(_time * 3.0, 1.0) * minf((duration - _time) * 3.0, 1.0)
	scale = Vector3.ONE * maxf(swell, 0.01) * (1.0 + sin(_time * 4.0) * 0.02)


## Рёбра расходятся от позвоночника за спиной и смыкаются перед лицом, не закрывая прицел.
func _build_ribs() -> void:
	var bone := FxMaterials.energy(color, 1.4, 0.25)
	var glow := FxMaterials.glow(Color(accent, 0.5), 1.2)
	for i in RIBS:
		for side: float in [-1.0, 1.0]:
			var points: PackedVector3Array = []
			for step in 11:
				var angle := lerpf(0.1, 2.35, step / 10.0)
				points.append(
					Vector3(
						sin(angle) * 1.75 * side,
						0.35 + i * 0.62 + sin(angle) * 0.18,
						cos(angle) * 1.6
					)
				)
			_tube(points, 0.09, bone)
	_tube(PackedVector3Array([Vector3(0, 0, 1.7), Vector3(0, 3.4, 1.7)]), 0.16, bone)
	for side: float in [-1.0, 1.0]:
		_tube(
			PackedVector3Array(
				[
					Vector3(0, 3.3, 1.7),
					Vector3(1.7 * side, 3.7, 0.6),
					Vector3(2.6 * side, 2.2, -0.9)
				]
			),
			0.2,
			glow
		)


func _tube(points: PackedVector3Array, radius: float, material: Material) -> void:
	for i in points.size() - 1:
		var part := MeshInstance3D.new()
		var mesh := CapsuleMesh.new()
		var way := points[i + 1] - points[i]
		mesh.radius = radius
		mesh.height = way.length() + radius * 2.0
		mesh.radial_segments = 8
		mesh.rings = 2
		part.mesh = mesh
		part.position = (points[i] + points[i + 1]) * 0.5
		part.quaternion = Quaternion(Vector3.UP, way.normalized())
		part.material_override = material
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(part)


func _build_flame() -> CPUParticles3D:
	var flame := CPUParticles3D.new()
	flame.mesh = FxMaterials.puff_mesh(0.55, Color(color, 0.45), 1.8)
	flame.amount = 44
	flame.lifetime = 0.8
	flame.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	flame.emission_ring_axis = Vector3.UP
	flame.emission_ring_radius = 1.5
	flame.emission_ring_inner_radius = 1.0
	flame.emission_ring_height = 0.4
	flame.gravity = Vector3.UP * 7.0
	return flame
