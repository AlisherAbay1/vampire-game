class_name StatusLabel
extends Label
## Какие беды сейчас на вампире: горит, отравлен, истекает кровью.

var _status: StatusComponent


func bind(status: StatusComponent) -> void:
	_status = status
	status.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var kinds := _status.kinds()
	visible = not kinds.is_empty()
	if not visible:
		return
	var titles := kinds.map(
		func(kind: StatusEffect.Kind) -> String: return StatusEffect.TITLES[kind]
	)
	text = ", ".join(titles)
	modulate = StatusEffect.COLORS[kinds[0]].lightened(0.3)
