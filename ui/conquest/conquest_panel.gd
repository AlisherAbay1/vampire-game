class_name ConquestPanel
extends VBoxContainer
## Ход захвата: сколько печатей сломано, что делать сейчас и сколько осталось.

const WIDTH := 300.0
const PIPS_HEIGHT := 26.0
const PHASES: Dictionary[Conquest.Phase, String] = {
	Conquest.Phase.THRONE: "Печати сломаны",
	Conquest.Phase.FINALE: "Свергни владыку",
	Conquest.Phase.WON: "Земля твоя",
}
const PHASE_HINTS: Dictionary[Conquest.Phase, String] = {
	Conquest.Phase.THRONE:
	"Владыка ждёт у престола, в середине. Он спустится, как только ты встанешь в круг",
	Conquest.Phase.FINALE: "Когда всходит солнце, прячься в тень",
	Conquest.Phase.WON: "Можно охотиться дальше или уйти в меню",
}

var _conquest: Conquest
var _session: GameSession
var _pips := SealPips.new()
var _goal := _label(18)
var _state := _label(15)
var _bar := ProgressBar.new()


func bind(conquest: Conquest, session: GameSession) -> void:
	_conquest = conquest
	_session = session
	conquest.changed.connect(_refresh)
	_refresh()


func _ready() -> void:
	_pips.custom_minimum_size = Vector2(WIDTH, PIPS_HEIGHT)
	_pips.mouse_filter = MOUSE_FILTER_IGNORE
	_bar.custom_minimum_size = Vector2(WIDTH, 14)
	_bar.show_percentage = false
	_bar.max_value = 1.0
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	var fill: StyleBoxFlat = get_theme_stylebox(&"fill", &"ProgressBar").duplicate()
	fill.bg_color = Seal.GOLD.darkened(0.15)
	_bar.add_theme_stylebox_override(&"fill", fill)
	for part: Control in [_pips, _goal, _bar, _state]:
		add_child(part)


func _process(_delta: float) -> void:
	var trial := _conquest.trial
	_bar.visible = trial != null
	if trial:
		_bar.value = trial.progress()
		_state.text = trial.state()


func _refresh() -> void:
	_pips.display(
		_conquest.districts.size(),
		_conquest.taken(),
		_conquest.phase != Conquest.Phase.SEALS,
		_conquest.phase == Conquest.Phase.WON
	)
	if _conquest.trial:
		_goal.text = _conquest.trial.goal()
		_goal.modulate = Seal.GOLD.lightened(0.3)
		return
	_goal.modulate = Color.WHITE
	if _conquest.phase == Conquest.Phase.SEALS:
		_goal.text = "Сломай печати владыки"
		_state.text = _seals_hint()
	else:
		_goal.text = PHASES[_conquest.phase]
		_state.text = PHASE_HINTS[_conquest.phase]


func _seals_hint() -> String:
	if _session.is_boss_fight():
		return "Пока жив босс, печати спят"
	if _conquest.taken() == 0:
		return "Они под столбами света. Выбери любую и встань в круг"
	return "За каждую дают дар. Следующая будет труднее"


static func _label(font_size: int) -> Label:
	var label := Label.new()
	label.custom_minimum_size.x = WIDTH
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override(&"font_size", font_size)
	return label
