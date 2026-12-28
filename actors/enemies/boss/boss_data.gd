class_name BossData
extends Resource
## Босс: несколько стадий, у каждой свой облик, здоровье и атаки.

@export var id: StringName
@export var stages: Array[EnemyData] = []
## Коронный приём каждой стадии.
@export var signatures: Array[EnemyAttack] = []
## Приёмы мастерства. Первый босс забега их не знает, каждый следующий приходит ещё с одним.
@export var masteries: Array[EnemyAttack] = []
## Сила, которую отдаёт только этот босс.
@export var trophy: AbilityData
