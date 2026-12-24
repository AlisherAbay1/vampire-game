class_name Matter
## Из чего сделана сила. От этого зависит, как она летит, взрывается и оставляет след.

enum Kind {
	## Решает стихия способности.
	AUTO,
	ENERGY,
	FIRE,
	WATER,
	ICE,
	LIGHTNING,
	EARTH,
	WIND,
	BLOOD,
	SHADOW,
	STEEL,
	SPIRIT,
	DEATH,
	POISON,
	BLACK_FIRE,
	CORN,
}

## Порядок тот же, что в AbilityData.Element.
const BY_ELEMENT: Array[Kind] = [
	Kind.FIRE,
	Kind.ICE,
	Kind.LIGHTNING,
	Kind.EARTH,
	Kind.WIND,
	Kind.BLOOD,
	Kind.SHADOW,
	Kind.STEEL,
	Kind.SPIRIT,
	Kind.DEATH,
]


## Сердцевина пламени: у чёрного огня она чёрная, светится только кромка.
static func heart(matter: Kind, accent: Color) -> Color:
	return Color(0.02, 0.0, 0.02) if matter == Kind.BLACK_FIRE else accent


static func of(ability: AbilityData) -> Kind:
	return BY_ELEMENT[ability.element] if ability.matter == Kind.AUTO else ability.matter
