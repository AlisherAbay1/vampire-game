class_name BodyForm
extends Resource
## Во что превращается тело вампира. Числа обычного тела равны единице.

@export var id: StringName
@export_group("Тело")
## Во сколько раз выше обычного роста вампир смотрит на мир.
@export var height := 1.0
@export var speed := 1.0
@export var jump := 1.0
## Какая доля урона проходит сквозь кожу.
@export var hurt := 1.0
## Вероятность, что удар пройдёт мимо.
@export var dodge := 0.0
## Крылья: пробел в воздухе поднимает выше, а падение плавное.
@export var wings := false

@export_group("Удары")
## Прибавка ко всему урону: и когтей, и способностей.
@export var damage := 1.0
@export var reach := 1.0
## Во сколько раз чаще удары.
@export var haste := 1.0
## Чем бьёт вместо обычных когтей.
@export var claws: WeaponData
## Лишние руки: каждая пара повторяет удар.
@export var extra_pairs := 0
## Шаги сотрясают землю: на каком расстоянии ранят и какой долей урона.
@export var stomp_radius := 0.0
@export var stomp_share := 0.3

@export_group("Вид")
## Модели кистей, пусто для обычных.
@export var left_hand: PackedScene
@export var right_hand: PackedScene
## Насколько дальше руки вытягиваются в ударе, в метрах.
@export var stretch := 0.0
## Кожа покрыта этой природой. AUTO оставляет её своей.
@export var coat := Matter.Kind.AUTO
@export var coat_color := Color.WHITE
@export var coat_accent := Color.WHITE
