class_name InfusedForm
## Существо, пропитанное природой способностей: ледяная жаба, грозовая змея.
## Меняются цвет, удары и то, что они оставляют на врагах.


static func of(form: EnemyData, essences: Array[AbilityData]) -> EnemyData:
	if essences.is_empty():
		return form
	var result: EnemyData = form.duplicate()
	result.essence = essences[0]
	result.accent_essence = essences[-1]
	result.color = essences[0].color
	var statuses: Array[StatusEffect] = []
	var gained: Array[EnemyAttack] = []
	for essence in essences:
		var gift := ServantGift.of(Matter.of(essence))
		_merge(statuses, essence.statuses)
		_merge(statuses, gift.statuses)
		gained.append_array(gift.attacks)
	result.attacks = []
	for attack: EnemyAttack in form.attacks + gained:
		var copy: EnemyAttack = attack.duplicate()
		copy.statuses = attack.statuses.duplicate()
		_merge(copy.statuses, statuses)
		result.attacks.append(copy)
	return result


## Одинаковые эффекты не копятся.
static func _merge(into: Array[StatusEffect], added: Array[StatusEffect]) -> void:
	for status in added:
		if not into.any(func(known: StatusEffect) -> bool: return known.kind == status.kind):
			into.append(status)
