class_name ScrollText
extends ScrollContainer
## Текст любой длины на отведённом месте. Что не вошло, листается колёсиком,
## поэтому длинное описание не выталкивает кнопки за край экрана.

var text := "":
	set(value):
		if value != text:
			text = value
			_label.text = value
			scroll_vertical = 0

@onready var _label: Label = $Text
