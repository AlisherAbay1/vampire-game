class_name TraitDeck
## Колода повадок, из которой их получает каждый новый босс.

const MOST := 3
const KINDS: Array[GDScript] = [
	preload("res://actors/enemies/boss/traits/quake_trait.gd"),
	preload("res://actors/enemies/boss/traits/trail_trait.gd"),
	preload("res://actors/enemies/boss/traits/mirror_trait.gd"),
	preload("res://actors/enemies/boss/traits/leech_trait.gd"),
	preload("res://actors/enemies/boss/traits/stalker_trait.gd"),
	preload("res://actors/enemies/boss/traits/warden_trait.gd"),
]


## Разные повадки в случайном порядке, не больше MOST.
static func deal(amount: int) -> Array[BossTrait]:
	var kinds := KINDS.duplicate()
	kinds.shuffle()
	var dealt: Array[BossTrait] = []
	for kind: GDScript in kinds.slice(0, mini(amount, MOST)):
		dealt.append(kind.new())
	return dealt
