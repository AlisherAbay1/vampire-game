class_name District
extends RefCounted
## Район в этом забеге: где его печать, взят ли он и сколько раз вампира отбросили.

var data: DistrictData
var seal: Seal
var is_taken := false
## Сколько испытаний здесь провалено. С каждым разом печать чуть слабее.
var failures := 0
## Печать только что отбилась: пока вампир не отойдёт, она не проснётся.
var is_spent := false


func _init(district: DistrictData, its_seal: Seal) -> void:
	data = district
	seal = its_seal


func place() -> Vector3:
	return seal.global_position
