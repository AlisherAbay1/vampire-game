class_name MonsterMotion
extends RefCounted
## Что сейчас делает тело: по этим числам походка строит позу.

var time := randf() * 10.0
## Фаза шага.
var walk := randf() * TAU
## 0 стоит, 1 бежит.
var move := 0.0
var grounded := true
var climbing := false
