class_name NeonBlock
extends CityBlock
## Неоновый квартал: стеклянные башни, вывески и голограммы.

const NEON: Array[Color] = [
	Color(1.0, 0.1, 0.55), Color(0.1, 0.8, 1.0), Color(0.65, 0.2, 1.0), Color(1.0, 0.55, 0.1)
]


func build(kit: CityKit, center: Vector3) -> void:
	for at in _corners(center):
		_tower(kit, at, (at - center).sign(), kit.rng.randf_range(16.0, 38.0))


func lamp_color() -> Color:
	return Color(0.45, 0.6, 1.0)


func _tower(kit: CityKit, at: Vector3, out: Vector3, height: float) -> void:
	var rng := kit.rng
	var base := Vector3(9.2, height * 0.55, 9.2)
	var top := Vector3(6.6, height * 0.45, 6.6)
	var glass := kit.random_facade(CityKit.Facade.GLASS)
	kit.box(at + Vector3.UP * base.y * 0.5, base, glass)
	kit.box(at + Vector3.UP * (base.y + top.y * 0.5), top, glass, false)
	var index := rng.randi() % NEON.size()
	var color := NEON[index]
	var tube := kit.glow("neon%d" % index, color, 4.5)
	for level: float in [base.y, height]:
		var wide := base.x if level < height else top.x
		_ring(kit, at + Vector3.UP * level, wide + 0.15, tube)
	kit.box(
		at + Vector3.UP * (height + 2.0),
		Vector3(0.14, 4.0, 0.14),
		kit.flat("iron", Color(0.05, 0.05, 0.06), 0.5, 0.6),
		false
	)
	kit.sphere(
		at + Vector3.UP * (height + 4.0),
		Vector3.ONE * 0.4,
		kit.glow("beacon", Color(1, 0.05, 0.05), 6.0)
	)
	_vertical_sign(
		kit, at + Vector3(out.x * 4.7, 0, out.z * rng.randf_range(0.0, 2.5)), out.x, tube
	)
	_screen(kit, at + Vector3(0, 5.5, out.z * 4.68), out.z)
	kit.light(at + Vector3(out.x * 5.6, 3.5, out.z * 2.0), color, 3.5, 13.0)


## Светящаяся рамка вокруг здания.
func _ring(kit: CityKit, at: Vector3, wide: float, tube: String) -> void:
	for side: float in [-0.5, 0.5]:
		kit.box(at + Vector3(side * wide, 0, 0), Vector3(0.12, 0.16, wide), tube, false)
		kit.box(at + Vector3(0, 0, side * wide), Vector3(wide, 0.16, 0.12), tube, false)


## Вертикальная вывеска с выдуманными знаками.
func _vertical_sign(kit: CityKit, at: Vector3, out: float, tube: String) -> void:
	var dark := kit.flat("sign_back", Color(0.03, 0.03, 0.05), 0.4)
	var panel := at + Vector3(out * 0.75, 6.0, 0)
	kit.box(panel, Vector3(1.5, 7.0, 0.3), dark, false)
	for face: float in [-0.18, 0.18]:
		for i in 5:
			var glyph := panel + Vector3(0, 2.7 - i * 1.35, face)
			for stroke in 4:
				var offset := Vector3(
					kit.rng.randf_range(-0.35, 0.35), kit.rng.randf_range(-0.4, 0.4), 0
				)
				var flat_stroke := kit.rng.randf() < 0.5
				var size := Vector3(0.8, 0.1, 0.05) if flat_stroke else Vector3(0.1, 0.8, 0.05)
				kit.box(
					glyph + offset * (Vector3.UP if flat_stroke else Vector3.RIGHT),
					size,
					tube,
					false
				)


## Экран с рекламой: цветные полосы вместо картинки.
func _screen(kit: CityKit, at: Vector3, out: float) -> void:
	kit.box(at, Vector3(6.4, 3.6, 0.2), kit.flat("sign_back", Color(0.03, 0.03, 0.05), 0.4), false)
	for i in 9:
		var index := kit.rng.randi() % NEON.size()
		var wide := kit.rng.randf_range(0.8, 4.6)
		var line := (
			at + Vector3((wide - 5.6) * 0.5 * (1 if i % 2 else -1), 1.45 - i * 0.36, out * 0.12)
		)
		kit.box(line, Vector3(wide, 0.22, 0.05), kit.glow("ad%d" % index, NEON[index], 1.8), false)
