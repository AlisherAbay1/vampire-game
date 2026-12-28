class_name AbilityFusion
## Слияние двух способностей всегда даёт одну новую силу, а не две старые разом.
## Легендарные пары берутся из рецептов, остальные собирает FusionBond: пара семейств даёт
## механику (FusionManner), а пара стихий то, что каждый удар делает с врагом (ElementTouch).
## Что именно усилится, решает путь слияния (FusionPath).
## Слияния можно сливать дальше, ранг растёт с каждым разом.

const RECIPES_PATH := "res://abilities/fusion/recipes/"
## Второй и следующие ранги растут медленнее, иначе одна способность накроет весь город.
const HIGH_RANK_SIZE_SHARE := 0.35
## Перезарядка ближе к той из частей, которая перезаряжается дольше.
const SLOWER_SHARE := 0.6
const MIN_COOLDOWN := 1.2
## Больше этой доли урона слияние здоровьем не вернёт.
const MAX_LIFE_STEAL := 0.35
## Больше прикосновений за один удар не разглядеть.
const MAX_TOUCHES := 4
const RANKS: Array[String] = [
	"", "", " II", " III", " IV", " V", " VI", " VII", " VIII", " IX", " X"
]

static var _recipes: Array[FusionRecipe] = []


static func combine(first: AbilityData, second: AbilityData, path: FusionPath) -> AbilityData:
	var recipe := find_recipe(first.id, second.id)
	return _tuned(recipe.result, path) if recipe else _blend(first, second, path)


static func find_recipe(first: StringName, second: StringName) -> FusionRecipe:
	for recipe in recipes():
		if recipe.fits(first, second):
			return recipe
	return null


static func recipes() -> Array[FusionRecipe]:
	if _recipes.is_empty():
		for file in ResourceLoader.list_directory(RECIPES_PATH):
			_recipes.append(load(RECIPES_PATH + file))
	return _recipes


## Легенда на выбранном пути. Обычный путь оставляет её такой, как она задумана.
static func _tuned(legend: AbilityData, path: FusionPath) -> AbilityData:
	var base := FusionPath.default()
	if path == base:
		return legend
	var result: AbilityData = legend.duplicate()
	result.title = "%s: %s" % [legend.title, path.title.to_lower()]
	result.damage *= path.damage / base.damage
	result.cooldown *= path.cooldown / base.cooldown
	result.life_steal = minf(result.life_steal + path.life_steal, MAX_LIFE_STEAL)
	result.deliveries = []
	for delivery in legend.deliveries:
		result.deliveries.append(delivery.amplified(path.size / base.size, delivery.power))
	return result


## Существо, оружие и превращение всегда главнее заклинания: «Жаба вечного льда».
## А среди заклинаний главнее то, что отнято у босса: «Гнездо вечного льда».
static func _blend(one: AbilityData, other: AbilityData, path: FusionPath) -> AbilityData:
	var swapped := _seniority(other) > _seniority(one)
	var first := other if swapped else one
	var second := one if swapped else other
	var result := _outline(first, second, path)
	var size := path.size
	if result.rank > 1:
		size = 1.0 + (path.size - 1.0) * HIGH_RANK_SIZE_SHARE
	FusionBond.new(result, first, second, path, size).weld()
	result.title += RANKS[mini(result.rank, RANKS.size() - 1)]
	if path != FusionPath.default():
		result.title += ": %s" % path.title.to_lower()
	return result


static func _seniority(ability: AbilityData) -> int:
	return 2 if FusionBond.has_vessel(ability) else int(ability.is_trophy)


## Имя, цвета, числа и эффекты, пока без стратегий.
static func _outline(first: AbilityData, second: AbilityData, path: FusionPath) -> AbilityData:
	var result := AbilityData.new()
	result.rank = maxi(first.rank, second.rank) + 1
	result.parts = first.all_parts()
	result.parts.append_array(second.all_parts())
	# Порядок частей входит в имя: огонь со льдом и лёд с огнём это разные силы.
	result.id = StringName("%s:%s" % ["+".join(result.parts), path.id])
	result.noun = first.noun
	result.essence = Alloy.essence(first, second)
	result.title = "%s %s" % [first.noun, second.essence]
	result.description = "Слияние: «%s» и «%s»." % [first.title, second.title]
	result.school = first.school
	result.element = first.element
	result.matter = Matter.of(first)
	result.accent_matter = Matter.of(second)
	result.gesture = first.gesture
	result.sound = first.sound
	result.color = first.color
	result.accent = second.color
	result.is_fusion = true
	var longer := maxf(first.cooldown, second.cooldown)
	var shorter := minf(first.cooldown, second.cooldown)
	result.cooldown = maxf(lerpf(shorter, longer, SLOWER_SHARE) * path.cooldown, MIN_COOLDOWN)
	result.life_steal = minf(
		maxf(first.life_steal, second.life_steal) + path.life_steal, MAX_LIFE_STEAL
	)
	_add_statuses(result, first.statuses)
	_add_statuses(result, second.statuses)
	for source: AbilityData in [first, second]:
		for touch in _touches_of(source):
			if touch not in result.touches and result.touches.size() < MAX_TOUCHES:
				result.touches.append(touch)
	return result


static func _touches_of(ability: AbilityData) -> Array[AbilityData.Element]:
	if ability.touches.is_empty():
		return [ability.element]
	return ability.touches


## Одинаковые эффекты не копятся, остаётся более долгий.
static func _add_statuses(result: AbilityData, statuses: Array[StatusEffect]) -> void:
	for status in statuses:
		var twin := result.statuses.find_custom(
			func(known: StatusEffect) -> bool: return known.kind == status.kind
		)
		if twin < 0:
			result.statuses.append(status)
		elif result.statuses[twin].duration < status.duration:
			result.statuses[twin] = status
