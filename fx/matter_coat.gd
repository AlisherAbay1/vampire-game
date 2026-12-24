class_name MatterCoat
## Чужая природа поверх тела: так жаба становится ледяной, а клинок грозовым.

enum Pattern { CRACKS, FROST, ARCS, ROCK, GLOOM, FLOW, STEEL }

const SHADER := preload("res://fx/shaders/coat.gdshader")
## Руки и клинки у самых глаз: рисунок на них мельче, чем на теле зверя.
const NEAR_DETAIL := 4.0

const PATTERNS: Dictionary[Matter.Kind, Pattern] = {
	Matter.Kind.ENERGY: Pattern.FLOW,
	Matter.Kind.FIRE: Pattern.CRACKS,
	Matter.Kind.WATER: Pattern.FLOW,
	Matter.Kind.ICE: Pattern.FROST,
	Matter.Kind.LIGHTNING: Pattern.ARCS,
	Matter.Kind.EARTH: Pattern.ROCK,
	Matter.Kind.WIND: Pattern.FLOW,
	Matter.Kind.BLOOD: Pattern.FLOW,
	Matter.Kind.SHADOW: Pattern.GLOOM,
	Matter.Kind.STEEL: Pattern.STEEL,
	Matter.Kind.SPIRIT: Pattern.FLOW,
	Matter.Kind.DEATH: Pattern.GLOOM,
	Matter.Kind.POISON: Pattern.FLOW,
	Matter.Kind.BLACK_FIRE: Pattern.GLOOM,
	Matter.Kind.CORN: Pattern.ROCK,
}


## second: природа, которая добавилась последней, она даёт второй цвет.
static func material(essence: AbilityData, second: AbilityData = null) -> ShaderMaterial:
	var accent := second.color if second and second != essence else essence.second_color()
	return painted(Matter.of(essence), essence.color, accent)


static func painted(matter: Matter.Kind, color: Color, accent: Color) -> ShaderMaterial:
	var coat := ShaderMaterial.new()
	coat.shader = SHADER
	coat.set_shader_parameter(&"pattern", PATTERNS[matter])
	coat.set_shader_parameter(&"tint", color)
	coat.set_shader_parameter(&"accent", accent)
	return coat


## Что поднимается от тела: пламя, морозный пар, капли, тьма. bounds: где стоит тело.
static func haze(essence: AbilityData, bounds: AABB) -> CPUParticles3D:
	return cloud(Matter.of(essence), essence.color, essence.second_color(), bounds)


static func cloud(matter: Matter.Kind, color: Color, accent: Color, bounds: AABB) -> CPUParticles3D:
	var size := clampf(bounds.size.y * 0.3, 0.1, 0.9)
	var p := Puffs.trail(_wisp(matter, color, accent, size), 14, 0.8)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = bounds.size * 0.5
	p.position = bounds.get_center()
	p.gravity = Vector3.UP * bounds.size.y * 0.8
	if matter in [Matter.Kind.ICE, Matter.Kind.WATER, Matter.Kind.BLOOD]:
		p.gravity = Vector3.DOWN * bounds.size.y * 0.7
	return p


static func _wisp(matter: Matter.Kind, color: Color, accent: Color, size: float) -> Mesh:
	match matter:
		Matter.Kind.FIRE, Matter.Kind.BLACK_FIRE:
			return Puffs.flame_mesh(size, color, Matter.heart(matter, accent))
		Matter.Kind.SHADOW, Matter.Kind.DEATH:
			return Puffs.flame_mesh(size, color, Color(0.02, 0, 0.03), 1.1)
		Matter.Kind.ICE:
			return Puffs.smoke_mesh(size, Blast.MIST, 0.25)
		Matter.Kind.WATER, Matter.Kind.BLOOD:
			return FxShapes.drop(color)
		Matter.Kind.EARTH, Matter.Kind.CORN:
			return Puffs.smoke_mesh(size, Blast.DUST.lerp(color, 0.3), 0.3)
		Matter.Kind.POISON:
			return Puffs.smoke_mesh(size, color, 0.35)
	return FxMaterials.puff_mesh(snappedf(size * 0.35, 0.05) + 0.05, Color(color, 0.8), 1.4)
