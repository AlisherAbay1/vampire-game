class_name AbilityFusion
## Слияние двух способностей. Легендарные пары берутся из рецептов, для остальных
## результат собирается сам: действует как обе сразу, но сильнее, шире и чаще.
## Слияния можно сливать дальше, ранг растёт с каждым разом.

const RECIPES_PATH := "res://abilities/recipes/"
const DAMAGE_BONUS := 1.5
const SIZE_BONUS := 1.35
## Второй и следующие ранги растут медленнее, иначе одна способность накроет весь город.
const HIGH_RANK_SIZE_BONUS := 1.12
const COOLDOWN_BONUS := 0.7
const MIN_COOLDOWN := 1.2
## Больше стратегий разом не увидеть и не посчитать, лишние усиливают уже взятые.
const MAX_DELIVERIES := 6
const RANKS: Array[String] = [
	"", "", " II", " III", " IV", " V", " VI", " VII", " VIII", " IX", " X"
]

static var _recipes: Array[FusionRecipe] = []


static func combine(first: AbilityData, second: AbilityData) -> AbilityData:
	var recipe := find_recipe(first.id, second.id)
	return recipe.result if recipe else _blend(first, second)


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


static func _blend(first: AbilityData, second: AbilityData) -> AbilityData:
	var result := AbilityData.new()
	result.rank = maxi(first.rank, second.rank) + 1
	result.parts = first.all_parts()
	result.parts.append_array(second.all_parts())
	result.parts.sort()
	result.id = StringName("+".join(result.parts))
	result.noun = first.noun
	result.essence = second.essence
	result.title = "%s %s%s" % [first.noun, second.essence, RANKS[mini(result.rank, 10)]]
	result.description = "Слияние: «%s» и «%s» вместе." % [first.title, second.title]
	result.school = first.school
	result.gesture = first.gesture
	result.sound = first.sound
	result.color = first.color
	result.accent = second.color
	result.is_fusion = true
	result.damage = maxf(first.damage, second.damage) * DAMAGE_BONUS
	result.cooldown = maxf(maxf(first.cooldown, second.cooldown) * COOLDOWN_BONUS, MIN_COOLDOWN)
	result.life_steal = maxf(first.life_steal, second.life_steal)
	_add_statuses(result, first.statuses)
	_add_statuses(result, second.statuses)
	var size := SIZE_BONUS if result.rank <= 1 else HIGH_RANK_SIZE_BONUS
	for source: AbilityData in [first, second]:
		# Каждая половина бьёт со своей силой, а не с силой более мощной соседки.
		var share := source.damage * DAMAGE_BONUS / result.damage
		for delivery in source.deliveries:
			_add(result, delivery.amplified(size, delivery.power * share))
	return result


static func _add(result: AbilityData, delivery: AbilityDelivery) -> void:
	for existing in result.deliveries:
		if existing.absorb(delivery):
			return
	if result.deliveries.size() < MAX_DELIVERIES:
		result.deliveries.append(delivery)
		return
	for existing in result.deliveries:
		existing.power += delivery.power / MAX_DELIVERIES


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
