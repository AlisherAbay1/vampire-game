extends TestSuite
## Интерфейс помещается на экран: длинные названия, большие числа и разные размеры окна.
## Экраны набиваются самым длинным, что может дать игра, и каждый виджет ищется за краем.

## Окна разной формы. Самое тесное первое: в нём ни одна сторона не шире исходной.
const WINDOWS: Array[Vector2i] = [
	Vector2i(1280, 720), Vector2i(1024, 768), Vector2i(1920, 1009), Vector2i(2560, 1080)
]
const HUGE := 9999999

var _window := Vector2i.ZERO


func run() -> void:
	var usual := tree.root.size
	make_player_immortal()
	_numbers()
	_learn_everything()
	_descriptions()
	for window in WINDOWS:
		_window = window
		tree.root.size = window
		await _battle()
		await _conquest()
		await _grimoire()
		await _pause()
		await _first_menu()
		await _main_menu()
	tree.root.size = usual
	runner.forget_profile()


func _numbers() -> void:
	var gap := Amount.GAP
	check("малые числа как есть", Amount.brief(0) == "0" and Amount.brief(999) == "999")
	check("разряды отделены", Amount.brief(123456) == "123%s456" % gap)
	check("миллионы сокращены", Amount.brief(12999999) == "12,9%sмлн" % gap)
	check("миллиарды сокращены", Amount.brief(4200000000) == "4,2%sмлрд" % gap)


## Сколько сил ни сливай, описание называет каждый сосуд один раз и не разрастается.
func _descriptions() -> void:
	var longest := ""
	for ability: AbilityInstance in player.abilities.owned.values():
		var text := ability.data.description
		if ability.data.is_fusion and text.length() > longest.length():
			longest = text
	check("описание слияния слияний короткое (%d)" % longest.length(), longest.length() < 380)
	check("сосуды не повторяются", longest.count("принима") <= 2)


## Все способности игры и слияния слияний с самыми длинными именами и описаниями.
func _learn_everything() -> void:
	var all: Array[AbilityData] = []
	for file in ResourceLoader.list_directory("res://abilities/data/"):
		all.append(load("res://abilities/data/" + file))
	for data in all:
		player.abilities.learn(data)
	var paths := FusionPath.all()
	for rank in 5:
		var fused: Array[AbilityData] = []
		for i in all.size():
			var path := paths[(i + rank) % paths.size()]
			fused.append(AbilityFusion.combine(all[i], all[(i * 7 + 3) % all.size()], path))
		fused.sort_custom(
			func(a: AbilityData, b: AbilityData) -> bool:
				return (
					a.title.length() + a.description.length()
					> (b.title.length() + b.description.length())
				)
		)
		all = fused.slice(0, 24)
	for slot in AbilityInventory.SLOTS:
		var ability := player.abilities.learn(all[slot])
		ability.level = ability.data.level_cap()
		player.abilities.assign(all[slot].id, slot)


func _battle() -> void:
	session.blood = HUGE
	session.kills = HUGE
	session.absorbed = HUGE
	session.score_changed.emit()
	player.second_life.left = 3
	for kind: StatusEffect.Kind in StatusEffect.Kind.values():
		var effect := StatusEffect.new()
		effect.kind = kind
		effect.duration = 60.0
		player.status.apply(effect, 0.0)
	# У поздних боссов больше всего повадок, и все они подписаны.
	spawner._bosses_spawned = TraitDeck.MOST
	var boss := spawner.spawn_boss(_longest_boss(), front(9.0))
	EventBus.boss_appeared.emit(boss)
	EventBus.notice.emit("%s: готова к слиянию (Tab)" % _longest_title(), Color.WHITE)
	var trophy: TrophyBanner = tree.current_scene.get_node("Hud/Trophy")
	trophy.display(AbilityInstance.new(_longest_trophy()))
	await wait(0.8)
	_check_screen("бой", tree.current_scene.get_node("Hud"))
	await shot("9_layout_battle_%d" % _window.x)
	boss.queue_free()
	tree.current_scene.get_node("Hud/Boss").hide()
	player.status.clear()


## Каждое испытание, и то, что пишет печать до него и после.
func _conquest() -> void:
	var hud: Node = tree.current_scene.get_node("Hud")
	var conquest_now := conquest
	conquest_now.changed.emit()
	await wait(0.05)
	_check_screen("печати", hud)
	var district := conquest_now.districts[0]
	var usual := district.data
	for kind: DistrictData.Kind in DistrictData.TRIALS:
		district.data = usual.duplicate()
		district.data.trial = kind
		conquest_now.challenge(district)
		await wait(0.1)
		_check_screen(DistrictData.TRIALS[kind], hud)
		if kind == DistrictData.Kind.RESCUE:
			await shot("9_layout_trial_%d" % _window.x)
		conquest_now._end_trial()
	district.data = usual
	for phase: Conquest.Phase in Conquest.Phase.values():
		conquest_now.phase = phase
		conquest_now.changed.emit()
		await wait(0.05)
		_check_screen("захват, глава %d" % phase, hud)
	conquest_now.phase = Conquest.Phase.SEALS
	conquest_now._end_trial()
	clear_enemies()


func _longest_trophy() -> AbilityData:
	var longest: AbilityData = null
	for location in LocationData.all():
		for data in location.bosses:
			var story := data.trophy.description
			if longest == null or story.length() > longest.description.length():
				longest = data.trophy
	return longest


func _longest_title() -> String:
	var longest := ""
	for id in player.abilities.loadout:
		var title := player.abilities.owned[id].data.title
		longest = title if title.length() > longest.length() else longest
	return longest


func _longest_boss() -> BossData:
	var bosses: Array[BossData] = []
	for location in LocationData.all():
		bosses.append_array(location.bosses)
	bosses.sort_custom(
		func(a: BossData, b: BossData) -> bool:
			return a.stages[0].title.length() > b.stages[0].title.length()
	)
	return bosses[0]


func _grimoire() -> void:
	await press(KEY_TAB)
	var book: Grimoire = tree.current_scene.get_node("Menu/Grimoire")
	await wait(0.1)
	_check_screen("гримуар", book)
	for slot in 2:
		book.choose(player.abilities.loadout[slot])
		(book.get_node("%Offer") as Button).pressed.emit()
	for path in book.get_node("%Paths").get_children():
		(path as Button).pressed.emit()
		await wait(0.05)
		_check_screen("слияние слияний, %s" % (path as Button).text, book)
	await shot("9_layout_fusion_%d" % _window.x)
	var second := player.abilities.owned[player.abilities.loadout[1]]
	var grown := second.level
	second.level = grown - 1
	book.choose(second.data.id)
	await wait(0.05)
	_check_screen("рано сливать", book)
	second.level = grown
	await press(KEY_TAB)


func _pause() -> void:
	var menu: PauseMenu = tree.current_scene.get_node("Menu/PauseMenu")
	menu.show_pause()
	await wait(0.05)
	_check_screen("пауза", menu)
	Profile.blood = HUGE
	menu.show_defeat(session)
	await wait(0.05)
	_check_screen("итог забега", menu)
	await shot("9_layout_defeat_%d" % _window.x)
	menu.show_victory(session)
	await wait(0.05)
	_check_screen("итог победы", menu)
	await shot("9_layout_victory_%d" % _window.x)
	menu.hide()


## Меню того, кто ещё ничего не покорил: здесь самая длинная подсказка.
func _first_menu() -> void:
	Profile.conquests.clear()
	var layer := _open_menu()
	await wait(0.1)
	_check_screen("первое меню", layer)
	await shot("9_layout_first_menu_%d" % _window.x)
	layer.queue_free()


func _open_menu() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 90
	layer.add_child(load("res://ui/menu/main_menu.tscn").instantiate())
	tree.root.add_child(layer)
	return layer


func _main_menu() -> void:
	Profile.blood = HUGE
	for location in LocationData.all():
		Profile.records[location.id] = HUGE
		Profile.conquests[location.id] = HUGE
	var layer := _open_menu()
	var menu: Control = layer.get_child(0)
	await wait(0.1)
	_check_screen("главное меню", menu)
	await shot("9_layout_menu_%d" % _window.x)
	for card: LocationCard in menu._places.get_children():
		card.mouse_entered.emit()
	await wait(0.05)
	_check_screen("описания мест", menu)
	await shot("9_layout_places_%d" % _window.x)
	menu._show_tier(UpgradeData.Tier.ANCIENT)
	await wait(0.1)
	_check_screen("полка древней крови", menu)
	await shot("9_layout_ancient_%d" % _window.x)
	layer.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _check_screen(title: String, root: Node) -> void:
	var lost: Array[String] = []
	var seen: Array[Control] = []
	for node in root.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree() or control is Container:
			continue
		if not _room_for(control).grow(1.0).encloses(control.get_global_rect()):
			lost.append("%s %s за краем" % [control.name, control.get_global_rect()])
		if control is Label or control is ProgressBar:
			for other in seen:
				if _collide(control, other):
					lost.append("%s поверх %s" % [control.get_path(), other.name])
			seen.append(control)
	var few := lost.slice(0, 4)
	check("%s %dx%d: всё на экране %s" % [title, _window.x, _window.y, few], lost.is_empty())


## Где виджету можно быть: на экране и внутри всех рамок, которые обрезают содержимое.
## Прокрутка показывает его по частям, поэтому в ней важна только ширина.
func _room_for(control: Control) -> Rect2:
	var room := control.get_viewport_rect()
	var parent := control.get_parent()
	while parent:
		if parent is ScrollContainer:
			var scroll: Rect2 = parent.get_global_rect()
			return Rect2(scroll.position.x, -1e6, scroll.size.x, 2e6)
		if parent is Control and parent.clip_contents:
			room = room.intersection(parent.get_global_rect())
		parent = parent.get_parent()
	return room


func _collide(one: Control, other: Control) -> bool:
	if other.is_ancestor_of(one) or _room_for(one) != _room_for(other):
		return false
	return _ink(one).grow(-2.0).intersects(_ink(other))


## Место, занятое самими буквами: рамка надписи часто шире. У полосы это вся полоса.
func _ink(control: Control) -> Rect2:
	var frame := control.get_global_rect()
	var label := control as Label
	if label == null:
		return frame
	if label.text.strip_edges() == "" or label.modulate.a < 0.05:
		return Rect2(frame.position, Vector2.ZERO)
	var wrap := label.autowrap_mode != TextServer.AUTOWRAP_OFF
	var ink := label.get_theme_font(&"font").get_multiline_string_size(
		label.text,
		HORIZONTAL_ALIGNMENT_LEFT,
		frame.size.x if wrap else -1.0,
		label.get_theme_font_size(&"font_size")
	)
	ink = ink.min(frame.size)
	var free := frame.size - ink
	var across := [0.0, 0.5, 1.0, 0.0][label.horizontal_alignment] as float
	var down := [0.0, 0.5, 1.0, 0.0][label.vertical_alignment] as float
	return Rect2(frame.position + free * Vector2(across, down), ink)
