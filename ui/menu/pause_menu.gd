class_name PauseMenu
extends Control
## Окно паузы, оно же итог забега.

signal resumed
signal restarted
signal left

const DEFEAT := """Побеждено: %s    Поглощено: %s
Добыто крови: %s    Всего в запасе: %s

Кровь тратится в меню на улучшения, они остаются навсегда."""

@onready var _title: Label = %Title
@onready var _summary: Label = %Summary
@onready var _resume: Button = %Resume
@onready var _settings: SettingsPanel = %Settings


func _ready() -> void:
	_resume.pressed.connect(resumed.emit)
	%Restart.pressed.connect(restarted.emit)
	%Leave.pressed.connect(left.emit)


func show_pause() -> void:
	_title.text = "Пауза"
	_summary.hide()
	_resume.show()
	_settings.show()
	show()


func show_defeat(session: GameSession) -> void:
	_title.text = "Вампир повержен"
	_summary.text = (
		DEFEAT
		% [
			Amount.brief(session.kills),
			Amount.brief(session.absorbed),
			Amount.brief(session.blood),
			Amount.brief(Profile.blood),
		]
	)
	_summary.show()
	_resume.hide()
	_settings.hide()
	show()
