class_name AbilityFusion
## Слияние двух способностей. Легендарные пары берутся из рецептов, для остальных
## результат собирается сам: действует как обе сразу, а их стихии вступают в реакцию.
## Что именно усилится, решает путь слияния (FusionPath).
## Слияния можно сливать дальше, ранг растёт с каждым разом.

const RECIPES_PATH := "res://abilities/fusion/recipes/"
## Второй и следующие ранги растут медленнее, иначе одна способность накроет весь город.
const HIGH_RANK_SIZE_SHARE := 0.35
## Две силы одной стихии не дают реакции, зато бьют сильнее.
const RESONANCE := 1.3
const MIN_COOLDOWN := 1.2
## Больше этой доли урона слияние здоровьем не вернёт.
const MAX_LIFE_STEAL := 0.35
## Больше стратегий разом не увидеть и не посчитать, лишние усиливают уже взятые.
const MAX_DELIVERIES := 6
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


static func _blend(first: AbilityData, second: AbilityData, path: FusionPath) -> AbilityData:
	var result := AbilityData.new()
	result.rank = maxi(first.rank, second.rank) + 1
	result.parts = first.all_parts()
	result.parts.append_array(second.all_parts())
	result.parts.sort()
	result.id = StringName("%s:%s" % ["+".join(result.parts), path.id])
	result.noun = first.noun
	result.essence = second.essence
	result.title = "%s %s%s" % [first.noun, second.essence, RANKS[mini(result.rank, 10)]]
	if path != FusionPath.default():
		result.title += ": %s" % path.title.to_lower()
	result.description = "Слияние: «%s» и «%s»." % [first.title, second.title]
	result.school = first.school
	result.element = first.element
	result.matter = first.matter
	result.gesture = first.gesture
	result.sound = first.sound
	result.color = first.color
	result.accent = second.color
	result.is_fusion = true
	result.damage = maxf(first.damage, second.damage) * path.damage
	result.cooldown = maxf(maxf(first.cooldown, second.cooldown) * path.cooldown, MIN_COOLDOWN)
	result.life_steal = minf(
		maxf(first.life_steal, second.life_steal) + path.life_steal, MAX_LIFE_STEAL
	)
	_add_statuses(result, first.statuses)
	_add_statuses(result, second.statuses)
	var size := path.size
	if result.rank > 1:
		size = 1.0 + (path.size - 1.0) * HIGH_RANK_SIZE_SHARE
	for source: AbilityData in [first, second]:
		# Каждая половина бьёт со своей силой, а не с силой более мощной соседки.
		var share := source.damage * path.damage / result.damage
		for delivery in source.deliveries:
			var part := delivery.amplified(size, delivery.power * share)
			part.origin = delivery.origin if delivery.origin else source
			_add(result, part)
	_react(result, FusionReaction.between(first.element, second.element), size)
	return result


static func _react(result: AbilityData, reaction: FusionReaction, size: float) -> void:
	if reaction == null:
		result.damage *= RESONANCE
		result.description += " Резонанс стихии: урон выше."
		return
	result.description += " Реакция «%s»: %s" % [reaction.title, reaction.description]
	_add(result, reaction.delivery.amplified(size, reaction.delivery.power))
	_add_statuses(result, reaction.statuses)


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
