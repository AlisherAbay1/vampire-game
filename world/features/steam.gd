class_name Steam
## Пар над горячей водой, туман над болотом или дым из трубы: клубы, которые всё время идут.


static func create(at: Vector3, radius: float, color: Color, amount := 9) -> CPUParticles3D:
	var steam := Puffs.trail(Puffs.smoke_mesh(radius * 1.3, color, 0.2), amount, 4.5, radius * 0.6)
	steam.position = at
	steam.gravity = Vector3.UP * 0.35
	steam.scale_amount_curve = FxMaterials.swell()
	steam.visibility_range_end = 60.0
	steam.visibility_aabb = AABB(
		Vector3(-1, -0.3, -1) * radius * 2.0, Vector3(4, 5, 4) * maxf(radius, 1.5)
	)
	steam.preprocess = 4.0
	return steam
