class_name BossData
extends Resource
## Босс: несколько стадий, у каждой свой облик, здоровье и атаки.

@export var id: StringName
@export var stages: Array[EnemyData] = []
## Коронный приём каждой стадии.
@export var signatures: Array[EnemyAttack] = []
