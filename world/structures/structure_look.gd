class_name StructureLook
## Внешность преград: груды камней, ледяные кристаллы, терновник или кости.

const COLORS := {
	Structure.Kind.STONE: Color(0.34, 0.29, 0.26),
	Structure.Kind.ICE: Color(0.55, 0.85, 1.0),
	Structure.Kind.THORNS: Color(0.16, 0.1, 0.08),
	Structure.Kind.BONES: Color(0.7, 0.66, 0.55),
}


static func build(structure: Structure) -> void:
	structure.color = COLORS[structure.kind]
	match structure.kind:
		Structure.Kind.STONE:
			_stones(structure)
		Structure.Kind.ICE:
			_spikes(structure, _ice(), 0.36, 0.12)
		Structure.Kind.THORNS:
			_spikes(structure, _bark(), 0.2, 0.55)
		Structure.Kind.BONES:
			_spikes(structure, FxMaterials.bone(Color(0.3, 1.0, 0.5)), 0.24, 0.3)


## Кладка из глыб чуть разного размера и поворота.
static func _stones(structure: Structure) -> void:
	var size := structure.size
	var rows := maxi(int(size.y / 0.95), 1)
	var columns := maxi(int(size.x / 1.15), 1)
	var material := StandardMaterial3D.new()
	material.albedo_color = structure.color
	material.roughness = 0.95
	material.emission_enabled = true
	material.emission = Color(1.0, 0.5, 0.15)
	material.emission_energy_multiplier = 0.06
	var block := Vector3(size.x / columns, size.y / rows, size.z)
	for row in rows:
		for column in columns:
			var extents := (
				block
				* Vector3(randf_range(0.94, 1.1), randf_range(0.94, 1.08), randf_range(0.85, 1.2))
			)
			var shift := (0.5 if row % 2 else 0.0) * block.x * 0.4
			var at := Vector3(
				(column - (columns - 1) * 0.5) * block.x + shift, (row + 0.5) * block.y, 0
			)
			_part(structure, FxMaterials.box(), material, at, _jitter(0.07)).scale = extents


## Частокол из острых шипов вдоль всей длины.
static func _spikes(structure: Structure, material: Material, width: float, lean: float) -> void:
	var size := structure.size
	var count := maxi(int(size.x * size.z * 2.4), 5)
	for i in count:
		var girth := width * randf_range(1.6, 3.0)
		var height := size.y * randf_range(0.7, 1.15)
		var across := randf_range(-0.42, 0.42) * size.z
		var along := (float(i) / maxi(count - 1, 1) - 0.5) * size.x * 0.95
		var place := Vector3(along, height * 0.46, across)
		var part := _part(structure, FxMaterials.spike(), material, place, _jitter(lean))
		part.scale = Vector3(girth, height, girth)


static func _part(
	structure: Structure, mesh: Mesh, material: Material, at: Vector3, angles: Vector3
) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	part.rotation = angles
	structure.add_child(part)
	return part


static func _jitter(amount: float) -> Vector3:
	return Vector3(
		randf_range(-amount, amount), randf_range(-amount, amount), randf_range(-amount, amount)
	)


static func _ice() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(COLORS[Structure.Kind.ICE], 0.82)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness = 0.05
	material.rim_enabled = true
	material.emission_enabled = true
	material.emission = Color(0.2, 0.55, 0.9)
	material.emission_energy_multiplier = 0.5
	return material


static func _bark() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = COLORS[Structure.Kind.THORNS]
	material.roughness = 0.9
	material.emission_enabled = true
	material.emission = Color(0.8, 0.05, 0.15)
	material.emission_energy_multiplier = 0.12
	return material
