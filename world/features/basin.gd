class_name Basin
## Котлован с пологими берегами: озеро, гавань, болото или лава.
## Сквозь него можно пройти вброд, и никто не застрянет на дне.

const DEPTH := 0.9
## Длина берега по горизонтали: чем больше, тем он положе.
const SHORE := 1.8


## plan: вся земля вокруг вместе с улицами. hole: сам котлован. Земля вокруг и берега из rim.
static func dig(
	kit: CityKit, center: Vector3, plan: Vector2, hole: Vector2, rim: String, shore: String
) -> void:
	var margin := (plan - hole) * 0.5
	for side: float in [-1.0, 1.0]:
		var x := center + Vector3(side * (hole.x + margin.x) * 0.5, -0.5, 0)
		var z := center + Vector3(0, -0.5, side * (hole.y + margin.y) * 0.5)
		kit.box(x, Vector3(margin.x, 1, hole.y), rim)
		kit.box(z, Vector3(plan.x, 1, margin.y), rim)
		var edge_x := center + Vector3(side * hole.x * 0.5, 0, 0)
		var edge_z := center + Vector3(0, 0, side * hole.y * 0.5)
		var down_x := Vector3(-side * SHORE, -DEPTH, 0)
		var down_z := Vector3(0, -DEPTH, -side * SHORE)
		kit.ramp(edge_x + down_x * 1.2, edge_x, hole.y, shore)
		kit.ramp(edge_z + down_z * 1.2, edge_z, hole.x, shore)
	kit.box(center + Vector3.DOWN * (DEPTH + 0.5), Vector3(hole.x, 1, hole.y), shore)


## Гладь озера чуть ниже берегов.
static func fill(
	kit: CityKit, center: Vector3, hole: Vector2, surface: String, level := -0.22
) -> void:
	kit.box(center + Vector3.UP * (level - 0.03), Vector3(hole.x, 0.06, hole.y), surface, false)
