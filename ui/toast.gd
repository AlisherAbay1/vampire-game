class_name Toast
extends Label
## Короткие сообщения из EventBus.notice.

var _tween: Tween


func _ready() -> void:
	modulate.a = 0.0
	EventBus.notice.connect(display)


func display(message: String, color: Color) -> void:
	if _tween:
		_tween.kill()
	text = message
	modulate = color.lightened(0.3)
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, 0.8).set_delay(2.2)
