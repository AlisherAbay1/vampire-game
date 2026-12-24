class_name FusionRecipe
extends Resource
## Особое сочетание, которое даёт легендарную способность вместо обычного слияния.

@export var first: StringName
@export var second: StringName
@export var result: AbilityData


func fits(a: StringName, b: StringName) -> bool:
	return (a == first and b == second) or (a == second and b == first)
