class_name TraitDeck
## Колода повадок, из которой их получает каждый новый босс.

const MOST := 4
## Мешают дышать, но драться можно по-прежнему.
const PLAIN: Array[GDScript] = [
	preload("res://actors/enemies/boss/traits/quake_trait.gd"),
	preload("res://actors/enemies/boss/traits/trail_trait.gd"),
	preload("res://actors/enemies/boss/traits/leech_trait.gd"),
	preload("res://actors/enemies/boss/traits/stalker_trait.gd"),
	preload("res://actors/enemies/boss/traits/thief_trait.gd"),
	preload("res://actors/enemies/boss/traits/skyfall_trait.gd"),
]
## Заставляют бросить всё и ответить на вызов.
const GRAND: Array[GDScript] = [
	preload("res://actors/enemies/boss/traits/mirror_trait.gd"),
	preload("res://actors/enemies/boss/traits/warden_trait.gd"),
	preload("res://actors/enemies/boss/traits/ritual_trait.gd"),
	preload("res://actors/enemies/boss/traits/pyre_trait.gd"),
	preload("res://actors/enemies/boss/traits/brand_trait.gd"),
	preload("res://actors/enemies/boss/traits/shadow_trait.gd"),
	preload("res://actors/enemies/boss/traits/vortex_trait.gd"),
	preload("res://actors/enemies/boss/traits/bulwark_trait.gd"),
]


## Разные повадки в случайном порядке, не больше MOST: через одну из каждой половины колоды.
static func deal(amount: int) -> Array[BossTrait]:
	var plain := PLAIN.duplicate()
	var grand := GRAND.duplicate()
	plain.shuffle()
	grand.shuffle()
	var dealt: Array[BossTrait] = []
	for i in mini(amount, MOST):
		var kind: GDScript = grand.pop_back() if i % 2 == 0 else plain.pop_back()
		dealt.append(kind.new())
	return dealt
