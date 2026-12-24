class_name AbsorbedState
extends EnemyState
## Из врага вытягивают силу. Конец наступает по команде поглотителя.


func enter(_params: Dictionary) -> void:
	enemy.model.kneeling = true
