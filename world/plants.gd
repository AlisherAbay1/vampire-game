class_name Plants
## Сетки растений высотой в метр, корнем в начале координат. UV.y это высота:
## по ней sway.gdshader знает, как сильно качать.

const LEAVES := 8
const FAR_LEAVES := 3


## Стебель кукурузы или тростника. Вдалеке хватает трёх листьев.
static func stalk(leaves := LEAVES) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in 3:
		var here := _around(TAU * side / 3.0) * 0.02
		var next := _around(TAU * (side + 1) / 3.0) * 0.02
		_triangle(surface, [here, next, Vector3.UP], here)
	for i in leaves:
		var share := (i + 0.5) / leaves
		var out := _around(i * 2.4)
		var root := Vector3.UP * (0.12 + share * 0.72)
		var reach := 0.62 * (1.0 - share * 0.45)
		var bend := root + out * reach * 0.55 + Vector3.UP * 0.12
		var tip := root + out * reach + Vector3.DOWN * 0.04
		var wide := Vector3(out.z, 0, -out.x) * 0.04
		_triangle(surface, [root, bend + wide, bend - wide], Vector3.UP)
		_triangle(surface, [bend - wide, bend + wide, tip], Vector3.UP)
	return surface.commit()


static func _around(turn: float) -> Vector3:
	return Vector3(cos(turn), 0, sin(turn))


static func _triangle(surface: SurfaceTool, corners: Array[Vector3], normal: Vector3) -> void:
	for corner in corners:
		surface.set_normal(normal.normalized())
		surface.set_uv(Vector2(0, corner.y))
		surface.add_vertex(corner)
