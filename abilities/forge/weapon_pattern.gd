class_name WeaponPattern
extends Resource
## Образец перековки: какое одно оружие выходит из двух. Меч и коса дают глефу,
## меч и дубина дают колун. У каждого своя модель, своя серия ударов и свой завершающий приём.
## У выкованного тоже есть вид, поэтому третье оружие перековывает его ещё раз.
## Новое оружие это файл в abilities/forge/patterns и приём в abilities/forge/techniques.

const DIRECTORY := "res://abilities/forge/patterns/"

static var _by_pair: Dictionary[Vector2i, WeaponPattern] = {}
static var _all: Array[WeaponPattern] = []

@export var id: StringName
## Имя оружия, к нему в названии силы добавляется природа обеих половин.
@export var noun := ""
@export var description := ""
## Из каких видов куётся. Первый даёт цвет материалу glow, второй glow_second.
@export var first_kind := WeaponData.Kind.BLADE
@export var second_kind := WeaponData.Kind.BLADE
@export var weapon: WeaponData
@export var technique: WorkDelivery
## Поправка силы. Редкий тяжёлый удар получает от прикосновения стихий больше, чем частый лёгкий,
## поэтому без неё столп бил бы втрое сильнее двулезвия.
@export var might := 1.0


static func all() -> Array[WeaponPattern]:
	if _all.is_empty():
		for file in ResourceLoader.list_directory(DIRECTORY):
			_all.append(load(DIRECTORY + file))
	return _all


## Порядок видов не важен.
static func of(a: WeaponData.Kind, b: WeaponData.Kind) -> WeaponPattern:
	if _by_pair.is_empty():
		for pattern in all():
			_by_pair[_key(pattern.first_kind, pattern.second_kind)] = pattern
	return _by_pair.get(_key(a, b))


static func _key(a: WeaponData.Kind, b: WeaponData.Kind) -> Vector2i:
	return Vector2i(mini(a, b), maxi(a, b))
