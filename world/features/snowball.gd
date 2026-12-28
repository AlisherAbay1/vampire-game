class_name Snowball
extends Express
## Снежный ком с гору: срывается со склона и катится через всю деревню.

const RADIUS := 2.6


func _init() -> void:
	speed = 21.0
	size = Vector3(RADIUS * 2.0, RADIUS * 2.0, RADIUS * 2.0)
	horn = &"rumble"
	color = Color(0.55, 0.8, 1.0)


func _dress(kit: CityKit) -> void:
	var ball := Spinner.create(Vector3.UP * RADIUS, Vector3(speed / RADIUS, 0, 0))
	var part := kit.moving(ball)
	part.sphere(Vector3.ZERO, Vector3.ONE * RADIUS * 2.0, SnowProps.snow(kit))
	for i in 40:
		var out := Vector3.ONE.rotated(Vector3.UP, i * 2.4).rotated(Vector3.RIGHT, i * 1.3)
		out = out.normalized() * RADIUS
		var lump := kit.rng.randf_range(0.7, 1.5)
		part.sphere(out * 0.95, Vector3(lump, lump, lump), SnowProps.snow(kit))
		if i % 5 == 0:
			var stick := SnowProps.timber(kit)
			part.beam(out * 0.9, out * 1.25 + Vector3(0.3, 0.2, 0), 0.07, stick)
	part.finish()
