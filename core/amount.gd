class_name Amount
## Числа для экрана: разряды отделены, а миллионы сокращены, чтобы надпись не росла без конца.

const MILLION := 1_000_000
const BILLION := 1_000_000_000
## Неразрывный пробел: число не порвётся на две строки.
const GAP := "\u00a0"


static func brief(value: int) -> String:
	if value >= BILLION:
		return _shortened(value, BILLION, "млрд")
	if value >= MILLION:
		return _shortened(value, MILLION, "млн")
	var digits := str(value)
	for place in range(digits.length() - 3, 0, -3):
		digits = digits.insert(place, GAP)
	return digits


## Доля отбрасывается, а не округляется: крови на экране не больше, чем есть на самом деле.
static func _shortened(value: int, unit: int, word: String) -> String:
	@warning_ignore("integer_division")
	var tenths := value * 10 / unit
	@warning_ignore("integer_division")
	return "%s,%d%s%s" % [brief(tenths / 10), tenths % 10, GAP, word]
