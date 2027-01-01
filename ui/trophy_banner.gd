class_name TrophyBanner
extends VBoxContainer
## Торжество победы: крупно называет силу, отнятую у босса, или дар взятого района
## и рассказывает, что это даёт.

const STAY := 5.5

var _tween: Tween

@onready var _heading: Label = $Heading
@onready var _title: Label = $Title
@onready var _story: Label = $Story


func _ready() -> void:
	modulate.a = 0.0


func display(ability: AbilityInstance) -> void:
	var data := ability.data
	announce(
		"Сила босса твоя" if ability.level <= Boss.TROPHY_LEVELS else "Сила босса крепнет",
		"%s, уровень %d" % [data.title, ability.level],
		data.description,
		data.color
	)


func announce(heading: String, title: String, story: String, color: Color) -> void:
	_heading.text = heading
	_title.text = title
	_title.modulate = color.lightened(0.25)
	_story.text = story
	if _tween:
		_tween.kill()
	pivot_offset = size * 0.5
	scale = Vector2.ONE * 1.35
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.25)
	(
		_tween
		. parallel()
		. tween_property(self, "scale", Vector2.ONE, 0.5)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	_tween.tween_property(self, "modulate:a", 0.0, 0.9).set_delay(STAY)
