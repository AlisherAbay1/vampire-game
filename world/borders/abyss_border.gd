class_name AbyssBorder
extends MapBorder
## Клыки чёрного камня, за которыми горит пропасть.


func _segment(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var rng := kit.rng
	var rock := kit.flat("obsidian", HellProps.OBSIDIAN, 0.35, 0.2)
	var fire := kit.glow("abyss_fire", Color(1.0, 0.22, 0.03), 1.6)
	var along := out.cross(Vector3.UP)
	for i in 3:
		var height := rng.randf_range(12.0, 40.0)
		var lean := out.rotated(Vector3.UP, PI * 0.5) * rng.randf_range(-0.2, 0.2)
		var place := at + out * rng.randf_range(2.0, 7.0) + along * (i - 1) * 4.5
		kit.cone(place + Vector3.UP * height * 0.45, rng.randf_range(2.6, 4.4), height, rock, lean)
	kit.box(at + out * 16.0 + Vector3.UP * 0.5, Vector3(18, 1, 18), fire, false)
