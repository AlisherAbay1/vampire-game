class_name FusionAltar
extends VBoxContainer
## Алтарь слияния: какие две силы на нём лежат, по какому пути их слить и что выйдет.

signal fused(result: AbilityInstance)

const HINT := """Положи две способности, доросшие до предела: у обычных это %d уровень.
Они растут, когда ты ими бьёшь, поглощаешь врагов и находишь их снова."""
const LEGEND_HINT := """Звёздочкой отмечены те, с которыми выйдет легендарная сила.
Первая на алтаре главная, вторая входит в неё. Призыв, оружие и облик главные всегда."""

## Что лежит на алтаре, не больше двух.
var offered: Array[StringName] = []

var _inventory: AbilityInventory
var _path := FusionPath.default()

@onready var _formula: Label = %Formula
@onready var _paths: ToggleRow = %Paths
@onready var _outcome: ScrollText = %Outcome
@onready var _fuse: Button = %Fuse


func bind(inventory: AbilityInventory) -> void:
	_inventory = inventory
	for path in FusionPath.all():
		_paths.add_toggle(path.title, path.description)
	_paths.toggled.connect(
		func(index: int) -> void:
			_path = FusionPath.all()[index]
			refresh()
	)
	_fuse.pressed.connect(_fuse_offered)


func clear() -> void:
	offered.clear()


## Кладёт способность на алтарь или убирает с него.
func toggle(id: StringName) -> void:
	if id in offered:
		offered.erase(id)
	elif _inventory.knows(id):
		if offered.size() == 2:
			offered.pop_back()
		offered.append(id)


func refresh() -> void:
	var names: Array[String] = ["…", "…"]
	for i in offered.size():
		names[i] = _inventory.owned[offered[i]].data.title
	_formula.text = "Алтарь: %s  +  %s" % names
	_paths.highlight(FusionPath.all().find(_path))
	_fuse.disabled = true
	_fuse.text = "Слить"
	_outcome.modulate = Color.WHITE
	if offered.size() < 2:
		_outcome.text = (HINT % AbilityData.LEVELS_PER_RANK if offered.is_empty() else LEGEND_HINT)
		return
	var result := _inventory.preview_fusion(offered[0], offered[1], _path)
	_fuse.disabled = not _inventory.can_fuse(offered[0], offered[1])
	if _fuse.disabled:
		_fuse.text = _refusal()
	elif _inventory.feeds(offered[0], offered[1]):
		_fuse.text = "Скормить: уровни сложатся"
	_outcome.modulate = result.data.color.lightened(0.4)
	_outcome.text = "%s\n%s\n%s" % [result.data.title, result.summary(), result.data.description]


## Почему сливать рано.
func _refusal() -> String:
	if _inventory.feeds(offered[0], offered[1]):
		return "Слияние уже на пределе"
	for id in offered:
		var ability := _inventory.owned[id]
		if not ability.is_mature():
			return (
				"Рано, уровень %d из %d: %s"
				% [ability.level, ability.data.level_cap(), ability.data.title]
			)
	return ""


func _fuse_offered() -> void:
	var result := _inventory.fuse(offered[0], offered[1], _path)
	if result:
		offered.clear()
		fused.emit(result)
