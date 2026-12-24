class_name ServantGift
extends Resource
## Что существо получает от чужой природы: приём и след на каждом ударе.

const DIRECTORY := "res://actors/enemies/servants/gifts/"

static var _all: Dictionary[Matter.Kind, ServantGift] = {}

@export var matter := Matter.Kind.FIRE
@export var attacks: Array[EnemyAttack] = []
@export var statuses: Array[StatusEffect] = []


static func of(kind: Matter.Kind) -> ServantGift:
	if _all.is_empty():
		for file in ResourceLoader.list_directory(DIRECTORY):
			var gift: ServantGift = load(DIRECTORY + file)
			_all[gift.matter] = gift
	return _all.get(kind)
