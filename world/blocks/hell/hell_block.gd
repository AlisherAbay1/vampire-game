class_name HellBlock
extends CityBlock
## Общее для кварталов преисподней: базальт с трещинами лавы и огненные чаши.


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("basalt", CityKit.Ground.BASALT, Color(0.1, 0.07, 0.075)))


func lamp(kit: CityKit, at: Vector3) -> void:
	HellProps.brazier(kit, at)


## Обычные мелочи по краям: клыки и черепа.
func _litter(kit: CityKit, center: Vector3, count: int) -> void:
	for i in count:
		var turn := kit.rng.randf() * TAU
		var at := center + Vector3(cos(turn), 0, sin(turn)) * kit.rng.randf_range(8.5, 10.5)
		if kit.rng.randf() < 0.5:
			HellProps.skull(kit, at, kit.rng.randf_range(0.6, 1.2), turn)
		else:
			HellProps.spire(kit, at, 0.7, kit.rng.randf_range(2.0, 4.5))
