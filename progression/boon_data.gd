class_name BoonData
extends Resource
## Дар: прибавка, которую вампир получает за взятый район. Живёт до конца забега.

@export var title := ""
## Что даёт, в нескольких словах: это видно издали, пока игрок решает, куда идти.
@export var summary := ""
@export var effect := UpgradeData.Effect.CLAWS
@export var amount := 0.1
