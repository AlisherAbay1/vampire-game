class_name Hud
extends CanvasLayer
## Интерфейс: здоровье, ячейки сил, счёт, подсказки и экран поражения.

const CONTROLS := "WASD: ходьба    Shift: бег    Пробел: прыжок    ЛКМ: когти
E: поглотить ослабленного врага    ПКМ или Q: сила    1, 2, 3: выбор силы    Esc: пауза"

var _health_fill: ColorRect
var _health_text: Label
var _score: Label
var _hint: Label
var _toast: Label
var _controls: Label
var _damage: ColorRect
var _overlay: ColorRect
var _overlay_text: Label
var _slots := {}

@onready var player: Player = $"../Player"
@onready var spawner: Spawner = $"../Spawner"


func _ready() -> void:
	_build()
	player.health_changed.connect(_on_health)
	player.powers_changed.connect(_refresh_slots)
	player.power_gained.connect(_on_power_gained)
	player.damaged.connect(_on_damaged)
	player.died.connect(_on_died)
	spawner.score_changed.connect(_on_score)
	_on_health(player.health, player.max_health)
	_on_score(0, 0)
	_refresh_slots()


func _process(_delta: float) -> void:
	for id in _slots:
		var slot: Dictionary = _slots[id]
		var left: float = player.cooldowns.get(id, 0.0) / Powers.DATA[id].cooldown
		slot.shade.size.y = 64.0 * left
	var can_absorb := not player.is_dead and player.find_absorb_target() != null
	_hint.visible = can_absorb


func show_pause(paused: bool) -> void:
	_overlay.visible = paused
	_overlay_text.text = "Пауза\n\nЩёлкни мышью, чтобы продолжить"


func _build() -> void:
	_damage = _rect(self, Color(0.7, 0.0, 0.02, 0.0))
	_damage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var cross := _rect(self, Color(1, 1, 1, 0.75))
	_place(cross, Control.PRESET_CENTER, Rect2(-2, -2, 4, 4))

	var back := _rect(self, Color(0.05, 0.0, 0.02, 0.75))
	_place(back, Control.PRESET_TOP_LEFT, Rect2(24, 24, 308, 30))
	_health_fill = _rect(back, Color(0.75, 0.03, 0.1))
	_health_fill.position = Vector2(4, 4)
	_health_fill.size = Vector2(300, 22)
	_health_text = _label(back, 15)
	_health_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_score = _label(self, 20)
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_place(_score, Control.PRESET_TOP_RIGHT, Rect2(-424, 24, 400, 30))

	for i in Powers.ORDER.size():
		_build_slot(i)

	_hint = _label(self, 24)
	_hint.text = "E: поглотить"
	_place(_hint, Control.PRESET_CENTER, Rect2(-200, 70, 400, 40))
	_toast = _label(self, 28)
	_toast.modulate.a = 0.0
	_place(_toast, Control.PRESET_CENTER_TOP, Rect2(-400, 110, 800, 44))
	_controls = _label(self, 16)
	_controls.text = CONTROLS
	_place(_controls, Control.PRESET_CENTER_BOTTOM, Rect2(-500, -190, 1000, 56))
	create_tween().tween_property(_controls, "modulate:a", 0.0, 2.0).set_delay(14.0)

	_overlay = _rect(self, Color(0.03, 0.0, 0.02, 0.72))
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_text = _label(_overlay, 34)
	_overlay_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false


func _build_slot(i: int) -> void:
	var id := Powers.ORDER[i]
	var width := 150.0
	var x := (i - Powers.ORDER.size() * 0.5) * (width + 12.0) + 6.0
	var frame := _rect(self, Color.WHITE)
	_place(frame, Control.PRESET_CENTER_BOTTOM, Rect2(x, -100, width, 72))
	var body := _rect(frame, Color(0.06, 0.05, 0.08, 0.95))
	body.position = Vector2(4, 4)
	body.size = Vector2(width - 8, 64)
	var shade := _rect(body, Color(1, 1, 1, 0.18))
	shade.size = Vector2(width - 8, 0)
	var text := _label(body, 15)
	text.size = body.size
	_slots[id] = {"frame": frame, "text": text, "shade": shade, "index": i + 1}


func _refresh_slots() -> void:
	for id in _slots:
		var slot: Dictionary = _slots[id]
		var data: Dictionary = Powers.DATA[id]
		var level: int = player.powers.get(id, 0)
		var color: Color = data.color
		slot.text.text = "%d\nпусто" % slot.index if level == 0 else "%d. %s\nуровень %d" % [slot.index, data.name, level]
		slot.text.modulate = Color(1, 1, 1, 0.4) if level == 0 else Color.WHITE
		if level == 0:
			slot.frame.color = Color(0.3, 0.3, 0.35, 0.5)
		else:
			slot.frame.color = color if id == player.selected else color.darkened(0.65)


func _on_health(value: float, maximum: float) -> void:
	_health_fill.size.x = 300.0 * value / maximum
	_health_text.text = "%d / %d" % [ceili(value), int(maximum)]


func _on_score(kills: int, absorbed: int) -> void:
	_score.text = "Поглощено: %d    Убито: %d" % [absorbed, kills]


func _on_power_gained(id: StringName, level: int) -> void:
	var data: Dictionary = Powers.DATA[id]
	_toast.text = "Новая сила: %s" % data.name if level == 1 else "%s: уровень %d" % [data.name, level]
	_toast.modulate = data.color.lightened(0.3)
	create_tween().tween_property(_toast, "modulate:a", 0.0, 0.8).set_delay(1.8)


func _on_damaged() -> void:
	_damage.color.a = 0.35
	create_tween().tween_property(_damage, "color:a", 0.0, 0.4)


func _on_died() -> void:
	_overlay_text.text = "Вампир повержен\n\nПоглощено: %d    Убито: %d\n\nR: начать заново" % [spawner.absorbed, spawner.kills]
	_overlay.visible = true


func _rect(parent: Node, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect


func _label(parent: Node, size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 5)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _place(control: Control, preset: Control.LayoutPreset, rect: Rect2) -> void:
	control.set_anchors_preset(preset)
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.end.x
	control.offset_bottom = rect.end.y
