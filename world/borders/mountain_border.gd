class_name MountainBorder
extends MapBorder
## Заснеженные горы вокруг долины.


func _segment(kit: CityKit, at: Vector3, out: Vector3) -> void:
	var rng := kit.rng
	var rock := kit.flat("mountain", Color(0.16, 0.18, 0.24), 0.95)
	var snow := kit.flat("mountain_snow", Color(0.62, 0.7, 0.84), 0.9)
	var height := rng.randf_range(20.0, 46.0)
	var radius := rng.randf_range(11.0, 17.0)
	var place := at + out * (radius * 0.75)
	kit.cone(place + Vector3.UP * height * 0.5, radius, height, rock)
	# Снежная шапка чуть шире склона под ней.
	kit.cone(place + Vector3.UP * height * 0.79, radius * 0.45, height * 0.44, snow)
	kit.sphere(at + out * 2.0, Vector3(14, rng.randf_range(2.0, 5.0), 14), snow)
	if rng.randf() < 0.7:
		SnowProps.pine(kit, at + out * 1.5, rng.randf_range(6.0, 10.0))
