class_name Hud
extends CanvasLayer
## Интерфейс: здоровье, ячейки сил, счёт, подсказки и экран поражения.

const CONTROLS := "WASD: ходьба    Shift: бег    Пробел: прыжок    ЛКМ: когти или меч
E: поглотить ослабленного врага    ПКМ или Q: сила    1-7 или колесо: выбор силы    Esc: пауза"
const SLOT_WIDTH := 132.0
const BOSS_WIDTH := 620.0


## Дуга вокруг прицела: показывает, откуда ударили.
class HitArc extends Control:
	var hits: Array[Vector2] = []  # угол и оставшееся время

	func _process(delta: float) -> void:
		for i in range(hits.size() - 1, -1, -1):
			hits[i].y -= delta
			if hits[i].y <= 0.0:
				hits.remove_at(i)
		queue_redraw()

	func _draw() -> void:
		for hit in hits:
			var middle := hit.x - PI * 0.5
			draw_arc(size * 0.5, 130.0, middle - 0.35, middle + 0.35, 16, Color(1, 0.1, 0.1, hit.y), 9.0, true)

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
var _arc: HitArc
var _toast_tween: Tween
var _boss_panel: Control
var _boss_fill: ColorRect
var _boss_text: Label

@onready var player: Player = $"../Player"
@onready var spawner: Spawner = $"../Spawner"


func _ready() -> void:
	_build()
	player.health_changed.connect(_on_health)
	player.powers_changed.connect(_refresh_slots)
	player.power_gained.connect(_on_power_gained)
	player.damaged.connect(_on_damaged)
	player.died.connect(_on_died)
	player.max_health_gained.connect(func(amount: float) -> void: _show_toast("Кровь зверя: +%d к запасу здоровья" % int(amount), Color(1.0, 0.4, 0.3)))
	spawner.boss_appeared.connect(_on_boss)
	spawner.boss_defeated.connect(func() -> void: _show_toast("Босс повержен", Color(1.0, 0.8, 0.3)))
	spawner.score_changed.connect(_on_score)
	_on_health(player.health, player.max_health)
	_on_score()
	_refresh_slots()


func _process(_delta: float) -> void:
	for id in _slots:
		var slot: Dictionary = _slots[id]
		var left: float = player.cooldowns.get(id, 0.0) / Powers.DATA[id].cooldown
		slot.shade.size.y = 60.0 * left
		if id == Powers.SWORD and player.powers.has(id):
			var burning := player.sword_time > 0.0
			slot.text.text = "%d. Меч горит\n%.1f с" % [slot.index, player.sword_time] if burning else _slot_title(id)
	var target: Enemy = null if player.is_dead else player.find_absorb_target()
	_hint.visible = target != null
	if target != null:
		_hint.text = "E: поглотить босса" if target is Boss else "E: поглотить"
	_boss_panel.visible = spawner.boss != null
	if spawner.boss != null:
		var boss := spawner.boss
		_boss_fill.size.x = BOSS_WIDTH * clampf(boss.health / boss.max_health, 0.0, 1.0)
		_boss_text.text = "%s    стадия %d из %d" % [boss.title(), boss.stage + 1, Boss.STAGES.size()]


func show_pause(paused: bool) -> void:
	_overlay.visible = paused
	_overlay_text.text = "Пауза\n\nЩёлкни мышью, чтобы продолжить"


func _build() -> void:
	_damage = _rect(self, Color(0.7, 0.0, 0.02, 0.0))
	_damage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_arc = HitArc.new()
	_arc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_arc)
	_arc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
	_place(_score, Control.PRESET_TOP_RIGHT, Rect2(-624, 24, 600, 30))

	for i in Powers.ORDER.size():
		_build_slot(i)

	_boss_panel = _rect(self, Color(0.05, 0.0, 0.02, 0.8))
	_place(_boss_panel, Control.PRESET_CENTER_TOP, Rect2(-BOSS_WIDTH * 0.5 - 4, 62, BOSS_WIDTH + 8, 30))
	_boss_fill = _rect(_boss_panel, Color(0.85, 0.05, 0.2))
	_boss_fill.position = Vector2(4, 4)
	_boss_fill.size = Vector2(BOSS_WIDTH, 22)
	_boss_text = _label(_boss_panel, 17)
	_boss_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_panel.visible = false

	_hint = _label(self, 24)
	_hint.text = "E: поглотить"
	_place(_hint, Control.PRESET_CENTER, Rect2(-200, 70, 400, 40))
	_toast = _label(self, 28)
	_toast.modulate.a = 0.0
	_place(_toast, Control.PRESET_CENTER_TOP, Rect2(-500, 118, 1000, 44))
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
	var width := SLOT_WIDTH
	var x := (i - Powers.ORDER.size() * 0.5) * (width + 8.0) + 4.0
	var frame := _rect(self, Color.WHITE)
	_place(frame, Control.PRESET_CENTER_BOTTOM, Rect2(x, -88, width, 68))
	var body := _rect(frame, Color(0.06, 0.05, 0.08, 0.95))
	body.position = Vector2(4, 4)
	body.size = Vector2(width - 8, 60)
	var shade := _rect(body, Color(1, 1, 1, 0.18))
	shade.size = Vector2(width - 8, 0)
	var text := _label(body, 14)
	text.size = body.size
	_slots[id] = {"frame": frame, "text": text, "shade": shade, "index": i + 1}


func _refresh_slots() -> void:
	for id in _slots:
		var slot: Dictionary = _slots[id]
		var data: Dictionary = Powers.DATA[id]
		var level: int = player.powers.get(id, 0)
		var color: Color = data.color
		slot.text.text = _slot_title(id)
		slot.text.modulate = Color(1, 1, 1, 0.4) if level == 0 else Color.WHITE
		if level == 0:
			slot.frame.color = Color(0.3, 0.3, 0.35, 0.5)
		else:
			slot.frame.color = color if id == player.selected else color.darkened(0.65)


func _slot_title(id: StringName) -> String:
	var level: int = player.powers.get(id, 0)
	var index: int = _slots[id].index
	if level == 0:
		return "%d\nпусто" % index
	return "%d. %s\nуровень %d" % [index, Powers.DATA[id].name, level]


func _on_health(value: float, maximum: float) -> void:
	_health_fill.size.x = 300.0 * value / maximum
	_health_text.text = "%d / %d" % [ceili(value), int(maximum)]


func _on_score() -> void:
	_score.text = "Побеждено: %d    Поглощено: %d    До босса: %d" % [spawner.kills, spawner.absorbed, spawner.kills_to_boss()]


func _on_power_gained(id: StringName, level: int) -> void:
	var data: Dictionary = Powers.DATA[id]
	_show_toast("Новая сила: %s" % data.name if level == 1 else "%s: уровень %d" % [data.name, level], data.color)


func _on_boss(boss: Boss) -> void:
	_show_toast("%s вышел на охоту" % boss.title(), Color(1.0, 0.15, 0.2))
	boss.stage_changed.connect(func(_stage: int) -> void: _show_toast("%s!" % boss.title(), Color(1.0, 0.15, 0.2)))


func _show_toast(text: String, color: Color) -> void:
	if _toast_tween:
		_toast_tween.kill()
	_toast.text = text
	_toast.modulate = color.lightened(0.3)
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.8).set_delay(2.2)


func _on_damaged(angle: float) -> void:
	_arc.hits.append(Vector2(angle, 0.9))
	_damage.color.a = 0.25
	create_tween().tween_property(_damage, "color:a", 0.0, 0.4)


func _on_died() -> void:
	_overlay_text.text = "Вампир повержен\n\nПобеждено: %d    Поглощено: %d\n\nR: начать заново" % [spawner.kills, spawner.absorbed]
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
