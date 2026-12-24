class_name SkyscraperBlock
extends NeonBlock
## Самая высокая башня города, видна отовсюду.

const TIERS := 5


func build(kit: CityKit, center: Vector3) -> void:
	var glass := kit.facade(CityKit.Facade.GLASS, 1)
	var tube := kit.glow("neon0", NEON[0], 4.5)
	var second := kit.glow("neon1", NEON[1], 4.5)
	var base := 0.0
	for i in TIERS:
		var wide := 16.0 - i * 2.6
		var tall := 20.0 - i * 2.2
		kit.box(center + Vector3.UP * (base + tall * 0.5), Vector3(wide, tall, wide), glass, i == 0)
		base += tall
		_ring(kit, center + Vector3.UP * base, wide + 0.2, tube if i % 2 == 0 else second)
	kit.pyramid(
		center + Vector3.UP * (base + 6.0),
		3.4,
		12.0,
		kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6)
	)
	kit.sphere(center + Vector3.UP * (base + 12.5), Vector3.ONE * 1.6, tube)
	for turn in 4:
		var spin := Basis.from_euler(Vector3(0, turn * PI * 0.5, 0))
		for side: float in [-1.0, 1.0]:
			kit.box(
				center + spin * Vector3(side * 8.1, 10, 8.1), Vector3(0.2, 20, 0.2), second, false
			)
		var place := center + spin * Vector3(0, 0, 9.8)
		kit.light(place + Vector3.UP * 3.0, NEON[turn], 3.5, 12.0)
		kit.box(
			center + spin * Vector3(0, 3.4, 8.9),
			spin.get_scale() * Vector3(5, 0.2, 5),
			second,
			false
		)
