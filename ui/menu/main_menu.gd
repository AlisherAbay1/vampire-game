class_name MainMenu
extends Control
## Главное меню: выбор места, лавка вечных улучшений и настройки.

const TIERS: Dictionary[UpgradeData.Tier, String] = {
	UpgradeData.Tier.YOUNG: "Молодая кровь",
	UpgradeData.Tier.ANCIENT: "Древняя кровь",
}

var _tier := UpgradeData.Tier.YOUNG

@onready var _blood: Label = %Blood
@onready var _places: GridContainer = %Places
@onready var _shop: GridContainer = %Shop
@onready var _tiers: ToggleRow = %Tiers


func _ready() -> void:
	Sound.play_music(&"menu")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for location in LocationData.all():
		var card := LocationCard.create(
			location, Profile.records.get(location.id, 0), Profile.conquests.get(location.id, 0)
		)
		card.pressed.connect(Rehearsal.enter.bind(get_tree(), location))
		_places.add_child(card)
	var surprise := LocationCard.create_random()
	surprise.pressed.connect(_enter_anywhere)
	_places.add_child(surprise)
	for tier: UpgradeData.Tier in TIERS:
		_tiers.add_toggle(TIERS[tier])
	_tiers.toggled.connect(_show_tier)
	%PlacesHint.text = _places_hint()
	_show_tier(_tier)
	%Quit.pressed.connect(get_tree().quit)
	Profile.changed.connect(_refresh)
	_refresh()


func _places_hint() -> String:
	var all := LocationData.all().size()
	if Profile.lands() == 0:
		return "Выбери, где охотиться. Сломай пять печатей, свергни владыку, и земля станет твоей"
	if Profile.lands() == all:
		return "Вся ночь твоя: покорены все места"
	return "Выбери, где охотиться. Покорено мест: %d из %d" % [Profile.lands(), all]


func _enter_anywhere() -> void:
	Rehearsal.enter(get_tree(), LocationData.all().pick_random())


## Лавка показывает одну полку: всё сразу на экран не помещается.
func _show_tier(tier: UpgradeData.Tier) -> void:
	_tier = tier
	_tiers.highlight(tier)
	for card in _shop.get_children():
		_shop.remove_child(card)
		card.queue_free()
	for upgrade in Profile.upgrades():
		if upgrade.tier == tier:
			var card := UpgradeCard.create(upgrade)
			card.pressed.connect(_buy.bind(upgrade))
			_shop.add_child(card)
	_refresh()


func _buy(upgrade: UpgradeData) -> void:
	if Profile.buy(upgrade):
		Sound.play(&"ui_buy")


func _refresh() -> void:
	_blood.text = "Запас крови: %s" % Amount.brief(Profile.blood)
	for card: UpgradeCard in _shop.get_children():
		card.refresh()
