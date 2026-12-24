class_name AbilityFusion
## Слияние двух способностей. Легендарные пары берутся из рецептов, для остальных
## результат собирается сам: действует как обе сразу, но сильнее, шире и чаще.

const RECIPES_PATH := "res://abilities/recipes/"
const DAMAGE_BONUS := 1.5
const SIZE_BONUS := 1.35
const COOLDOWN_BONUS := 0.7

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
	var ids := [String(first.id), String(second.id)]
	ids.sort()
	result.id = StringName("+".join(ids))
	result.title = "%s %s" % [first.noun, second.essence]
	result.description = "Слияние: «%s» и «%s» вместе." % [first.title, second.title]
	result.school = first.school
	result.color = first.color.lerp(second.color, 0.5)
	result.is_fusion = true
	result.damage = maxf(first.damage, second.damage) * DAMAGE_BONUS
	result.cooldown = maxf(first.cooldown, second.cooldown) * COOLDOWN_BONUS
	result.life_steal = maxf(first.life_steal, second.life_steal)
	result.statuses.append_array(first.statuses)
	result.statuses.append_array(second.statuses)
	for source: AbilityData in [first, second]:
		# Каждая половина бьёт со своей силой, а не с силой более мощной соседки.
		var share := source.damage * DAMAGE_BONUS / result.damage
		for delivery in source.deliveries:
			_add(result, delivery.amplified(SIZE_BONUS, delivery.power * share))
	return result


static func _add(result: AbilityData, delivery: AbilityDelivery) -> void:
	for existing in result.deliveries:
		if existing.absorb(delivery):
			return
	result.deliveries.append(delivery)
