class_name MainMenu
extends Control
## Главное меню: выбор места, лавка вечных улучшений и настройки.

@onready var _blood: Label = %Blood
@onready var _places: HBoxContainer = %Places
@onready var _shop: GridContainer = %Shop


func _ready() -> void:
	Sound.play_music(&"menu")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for location in LocationData.all():
		var card := LocationCard.create(location, Profile.records.get(location.id, 0))
		card.pressed.connect(Rehearsal.enter.bind(get_tree(), location))
		_places.add_child(card)
	for upgrade in Profile.upgrades():
		var card := UpgradeCard.create(upgrade)
		card.pressed.connect(_buy.bind(upgrade))
		_shop.add_child(card)
	%Quit.pressed.connect(get_tree().quit)
	Profile.changed.connect(_refresh)
	_refresh()


func _buy(upgrade: UpgradeData) -> void:
	if Profile.buy(upgrade):
		Sound.play(&"ui_buy")


func _refresh() -> void:
	_blood.text = "Запас крови: %s" % Amount.brief(Profile.blood)
	for card: UpgradeCard in _shop.get_children():
		card.refresh()
