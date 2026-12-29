class_name ZoneLook
## Внешность областей: земля под ними, частицы и то, что стоит в середине.

const SWAMP := preload("res://fx/shaders/swamp.gdshader")
const HANDS := 18
const SNOW := 260
## Высота смерча в его радиусах.
const FUNNEL := 2.6


## Лава и трясина меняют землю, остальные области только подсвечивают её.
static func ground(zone: Zone) -> MeshInstance3D:
	match zone.look:
		Zone.Look.BEER:
			return puddle(zone.radius, BeerFx.AMBER, BeerFx.FOAM)
		Zone.Look.SWAMP:
			return puddle(zone.radius, zone.color, zone.accent)
	var disk := _disk(zone.radius)
	match zone.look:
		Zone.Look.LAVA:
			var lava := ShaderMaterial.new()
			lava.shader = CityPalette.GROUND_SHADER
			lava.set_shader_parameter(&"style", CityKit.Ground.LAVA)
			lava.set_shader_parameter(&"color", zone.color)
			disk.material_override = lava
		_:
			disk.material_override = FxMaterials.glow(Color(zone.color, 0.12), 0.7)
	return disk


## Густая жижа, которая пузырится на земле.
static func puddle(radius: float, color: Color, accent: Color) -> MeshInstance3D:
	var disk := _disk(radius)
	var mud := FxMaterials.two_color(SWAMP, color, accent, 1.0)
	mud.set_shader_parameter(&"radius", radius)
	disk.material_override = mud
	return disk


static func _disk(radius: float) -> MeshInstance3D:
	var disk := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.03
	disk.mesh = mesh
	disk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return disk


## То, что крутится в середине области, или null.
static func core(zone: Zone) -> Node3D:
	match zone.look:
		Zone.Look.VORTEX:
			return _black_hole(zone)
		Zone.Look.TORNADO:
			return _funnel(zone)
		Zone.Look.GALE:
			var mat := FxMaterials.two_color(FxMaterials.SWIRL, zone.color, zone.accent, 1.0)
			mat.set_shader_parameter(&"core", 0.1)
			return _holder(FxMaterials.ball(), mat, Vector3.UP, Vector3.ONE * zone.radius * 1.7)
	return null


static func particles(zone: Zone) -> Array[CPUParticles3D]:
	var color := zone.color
	var accent := Matter.heart(zone.matter, zone.accent)
	var radius := zone.radius
	var wide := clampf(radius * 0.5, 1.6, 3.2)
	var result: Array[CPUParticles3D] = []
	match zone.look:
		Zone.Look.MIST:
			var fog := _spread(zone, Puffs.smoke_mesh(wide * 1.2, color, 0.5), radius * 4.0, 2.4)
			fog.gravity = Vector3.UP * 0.25
			fog.scale_amount_curve = FxMaterials.swell()
			result = [fog, _motes(zone, accent)]
		Zone.Look.FLAMES:
			var fire := _spread(zone, Puffs.flame_mesh(wide, color, accent), radius * 9.0, 0.9)
			fire.gravity = Vector3.UP * 2.5
			fire.position.y = wide * 0.35
			var soot := _spread(zone, Puffs.smoke_mesh(wide, Blast.SOOT, 0.4), radius * 2.0, 1.8)
			soot.gravity = Vector3.UP * 2.0
			soot.position.y = wide
			result = [fire, soot, _motes(zone, color)]
		Zone.Look.VORTEX:
			var dust := _ring(
				zone, FxMaterials.puff_mesh(0.3, Color(color, 0.9), 1.6), radius * 9.0
			)
			dust.position.y = 1.4
			dust.radial_accel_min = -14.0
			dust.radial_accel_max = -9.0
			dust.tangential_accel_min = 8.0
			dust.tangential_accel_max = 12.0
			result = [dust]
		Zone.Look.TORNADO:
			result = _debris(zone)
		Zone.Look.WEIGHT:
			var press := _spread(zone, FxMaterials.spark_mesh(color), radius * 10.0, 0.7)
			press.particle_flag_align_y = true
			press.position.y = 5.0
			press.gravity = Vector3.DOWN * 26.0
			press.scale_amount_min = 0.5
			press.scale_amount_max = 1.3
			result = [press]
		Zone.Look.LAVA:
			var tongues := _spread(
				zone, Puffs.flame_mesh(wide * 0.8, color, accent), radius * 1.7, 0.8
			)
			tongues.position.y = wide * 0.25
			tongues.gravity = Vector3.UP * 1.5
			result = [tongues, _motes(zone, accent)]
		Zone.Look.SWAMP:
			var reek := _spread(zone, Puffs.smoke_mesh(2.2, accent, 0.3), radius * 2.5, 2.4)
			reek.gravity = Vector3.UP * 0.4
			result = [reek, _motes(zone, accent)]
		Zone.Look.BEER:
			var froth := _spread(zone, Puffs.smoke_mesh(0.7, BeerFx.FOAM, 0.8), radius * 5.0, 1.4)
			froth.gravity = Vector3.UP * 0.3
			result = [froth]
		Zone.Look.BLIZZARD:
			result = _snow(zone)
		_:
			result = [_motes(zone, color)]
	return result


## Костяные руки тянутся из земли по всей площади.
static func hands(zone: Zone) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	var mesh := SpellFx.hand_mesh()
	var bone := FxMaterials.bone(zone.color)
	for i in HANDS:
		var hand := MeshInstance3D.new()
		var away := sqrt((i + 0.5) / HANDS) * zone.radius * 0.92
		hand.mesh = mesh
		hand.material_override = bone
		hand.position = Vector3(cos(i * 2.4) * away, -1.6, sin(i * 2.4) * away)
		hand.rotation = Vector3(randf_range(-0.4, 0.4), randf() * TAU, randf_range(-0.4, 0.4))
		hand.scale = Vector3.ONE * randf_range(1.5, 2.3)
		result.append(hand)
		zone.add_child(hand)
	return result


## Чёрная дыра: тёмный шар и раскалённый диск вокруг него.
static func _black_hole(zone: Zone) -> Node3D:
	var mat := FxMaterials.two_color(FxMaterials.VOID, zone.color, zone.accent, 3.0)
	var size := clampf(zone.radius * 0.3, 1.6, 5.0)
	var holder := _holder(FxMaterials.ball(), mat, Vector3.UP * 1.7, Vector3.ONE * size)
	for i in 2:
		var glow := FxMaterials.two_color(FxMaterials.WAVE, zone.color, zone.accent, 2.4 - i)
		var disk := MeshInstance3D.new()
		disk.mesh = FxMaterials.plane()
		disk.material_override = glow
		disk.position.y = 1.7
		disk.rotation = Vector3(0.22 - i * 0.4, 0, 0.12)
		disk.scale = Vector3.ONE * size * (1.15 + i * 0.5)
		holder.add_child(disk)
	return holder


## Смерч: несколько витых стенок, кверху шире, каждая чуть смещена.
static func _funnel(zone: Zone) -> Node3D:
	var funnel := Node3D.new()
	var tall := zone.radius * FUNNEL
	const BANDS := 5
	for i in BANDS:
		var low := float(i) / BANDS
		var band := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = zone.radius * _girth(low)
		mesh.top_radius = zone.radius * _girth(low + 1.35 / BANDS)
		mesh.height = tall * 1.35 / BANDS
		mesh.cap_top = false
		mesh.cap_bottom = false
		mesh.radial_segments = 24
		mesh.rings = 1
		var mat := FxMaterials.two_color(FxMaterials.SWIRL, zone.color, zone.accent, 0.7)
		mat.set_shader_parameter(&"core", 0.0)
		mat.set_shader_parameter(&"speed", 9.0 - i)
		band.mesh = mesh
		band.material_override = mat
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var shift := zone.radius * 0.1 * low
		band.position = Vector3(
			cos(i * 1.7) * shift, tall * (low + 0.5 / BANDS), sin(i * 1.7) * shift
		)
		funnel.add_child(band)
	return funnel


static func _girth(height: float) -> float:
	return 0.16 + 0.75 * pow(minf(height, 1.2), 1.4)


## Пыль и обломки, которые смерч гоняет по кругу. Огненный смерч гоняет пламя.
static func _debris(zone: Zone) -> Array[CPUParticles3D]:
	var burning := zone.matter in [Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE]
	var mesh := Puffs.smoke_mesh(2.4, Blast.DUST.lerp(zone.color, 0.5), 0.4)
	if burning:
		mesh = Puffs.flame_mesh(2.4, zone.color, zone.accent)
	var result: Array[CPUParticles3D] = []
	for i in 3:
		var height := (i + 0.4) / 3.0
		var cloud := _ring(zone, mesh, 16.0)
		cloud.position.y = zone.radius * FUNNEL * height
		cloud.emission_ring_radius = zone.radius * _girth(height)
		cloud.emission_ring_inner_radius = cloud.emission_ring_radius * 0.6
		cloud.orbit_velocity_min = 0.0
		cloud.tangential_accel_min = 10.0
		cloud.tangential_accel_max = 16.0
		cloud.radial_accel_min = -9.0
		cloud.radial_accel_max = -5.0
		cloud.lifetime = 0.9
		result.append(cloud)
	var stones := _ring(zone, FxShapes.rock(Blast.DUST, 0.2), 18.0)
	stones.gravity = Vector3.UP * 7.0
	stones.tangential_accel_min = 16.0
	stones.tangential_accel_max = 24.0
	stones.radial_accel_min = -16.0
	stones.radial_accel_max = -12.0
	stones.emission_ring_radius = zone.radius * 0.8
	result.append(stones)
	return result


## Метель: снег летит вкось, понизу стелется позёмка.
static func _snow(zone: Zone) -> Array[CPUParticles3D]:
	var flakes := _ring(zone, FxMaterials.puff_mesh(0.28, Color(1, 1, 1, 0.95), 1.4), SNOW)
	flakes.emission_ring_inner_radius = 0.0
	flakes.emission_ring_height = 7.0
	flakes.position.y = 3.0
	flakes.gravity = Vector3.DOWN * 2.0
	flakes.tangential_accel_min = 14.0
	flakes.tangential_accel_max = 22.0
	var drift := _ring(zone, Puffs.smoke_mesh(3.4, Blast.MIST, 0.5), 60.0)
	drift.position.y = 0.9
	drift.tangential_accel_min = 9.0
	drift.tangential_accel_max = 14.0
	drift.gravity = Vector3.ZERO
	return [flakes, drift]


## Искры или пузырьки, которые медленно поднимаются.
static func _motes(zone: Zone, tint: Color) -> CPUParticles3D:
	var motes := _spread(
		zone, FxMaterials.puff_mesh(0.14, Color(tint, 0.95), 2.4), zone.radius * 5.0, 1.4
	)
	motes.gravity = Vector3.UP * 2.4
	return motes


## Частицы по всему кругу.
static func _spread(zone: Zone, mesh: Mesh, amount: float, time: float) -> CPUParticles3D:
	var p := _ring(zone, mesh, amount)
	p.emission_ring_inner_radius = 0.0
	p.emission_ring_radius = zone.radius * 0.9
	p.lifetime = time
	return p


static func _ring(zone: Zone, mesh: Mesh, amount: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = clampi(int(amount), 10, SNOW if zone.look == Zone.Look.BLIZZARD else 90)
	p.fixed_fps = Puffs.SOFT_FPS
	p.lifetime = 1.4
	p.preprocess = 0.3
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = zone.radius
	p.emission_ring_inner_radius = zone.radius * 0.8
	p.emission_ring_height = 0.5
	p.initial_velocity_max = 0.6
	p.spread = 40.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	p.scale_amount_curve = FxMaterials.linger()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	FxBudget.count(p)
	return p


static func _holder(mesh: Mesh, mat: Material, at: Vector3, size: Vector3) -> Node3D:
	var holder := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = mesh
	body.material_override = mat
	body.position = at
	body.scale = size
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(body)
	return holder
