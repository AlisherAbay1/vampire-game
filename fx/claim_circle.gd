class_name ClaimCircle
extends Node3D
## Круг на земле, который понемногу заполняется: так видно, сколько осталось удерживать место.

## Обод чуть приподнят, чтобы не тонуть в бордюрах.
const LIFT := 0.14

var share := 0.0:
	set(new_share):
		share = clampf(new_share, 0.0, 1.0)
		_fill.scale = Vector3(share * _radius, 1.0, share * _radius)

var _radius := 1.0
var _fill: MeshInstance3D


static func create(radius: float, color: Color) -> ClaimCircle:
	var circle := ClaimCircle.new()
	circle._radius = radius
	var ring := Fx.part(circle, _ring(color))
	ring.scale = Vector3(radius, radius * 0.25, radius)
	ring.position.y = LIFT
	circle._fill = Fx.part(circle, _disk(color))
	circle._fill.position.y = LIFT * 0.6
	circle.share = 0.0
	return circle


static func _ring(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"claim_ring", color],
		func() -> Mesh:
			var torus := TorusMesh.new()
			torus.inner_radius = 0.97
			torus.outer_radius = 1.0
			torus.rings = 72
			torus.ring_segments = 6
			torus.material = FxMaterials.glow(color, 3.0)
			return torus
	)


static func _disk(color: Color) -> Mesh:
	return FxMaterials.cached(
		[&"claim_disk", color],
		func() -> Mesh:
			var disk := CylinderMesh.new()
			disk.top_radius = 1.0
			disk.bottom_radius = 1.0
			disk.height = 0.02
			disk.material = FxMaterials.glow(Color(color, 0.16), 0.9)
			return disk
	)
