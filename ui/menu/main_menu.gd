class_name MainMenu
extends Control
## Главное меню: выбор места, лавка вечных улучшений и настройки.

@onready var _blood: Label = %Blood
@onready var _places: HBoxContainer = %Places
@onready var _shop: GridContainer = %Shop


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for location in LocationData.all():
		var card := LocationCard.create(location, Profile.records.get(location.id, 0))
		card.pressed.connect(Router.start_run.bind(location))
		_places.add_child(card)
	for upgrade in Profile.upgrades():
		var card := UpgradeCard.create(upgrade)
		card.pressed.connect(Profile.buy.bind(upgrade))
		_shop.add_child(card)
	%Quit.pressed.connect(get_tree().quit)
	Profile.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_blood.text = "Запас крови: %d" % Profile.blood
	for card: UpgradeCard in _shop.get_children():
		card.refresh()
