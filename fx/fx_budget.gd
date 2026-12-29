class_name FxBudget
## Общий запас эффектов. Пока их немного, каждый показан целиком. В гуще боя новые скромнее:
## сотню искр среди тысячи глаз не различит, а видеокарта посчитает каждую. Вдали частиц тоже
## меньше, а за спиной у вампира вспышки не начинаются вовсе. На удары и урон это не влияет.

## Частиц в воздухе: до первого числа эффекты целы, ко второму от них остаётся LEAN.
const CALM := 600
const PACKED := 1700
const LEAN := 0.25
## Большое облако у самых глаз дороже сотни далёких искр: видеокарта красит каждую его точку
## столько раз, сколько клубов в неё попало. Мера этому слои, один слой это весь экран.
const CALM_LAYERS := 4.0
const PACKED_LAYERS := 12.0
## Гуще этого облако уже непрозрачно, лишние клубы в нём никто не увидит.
const THICK := 3.0
## Клубы круглые, растут и тают, поэтому занимают около трети своего квадрата.
const FILLED := 0.35
const SCREEN_SHAPE := 16.0 / 9.0
## До NEAR метров частиц столько, сколько задумано, а с FAR метров хватает FAR_SHARE.
const NEAR := 14.0
const FAR := 45.0
const FAR_SHARE := 0.4
## Ближе этого за спиной эффект ещё может задеть взгляд краем.
const BEHIND := 3.0
## Беднее этого облако уже не похоже на себя.
const FEWEST := 3
## При такой доле пропадает второстепенное: дым, пыль, искры, ленты.
const MODEST := 0.5

## Сколько тянет компьютер, от 0 до 1. Задаёт Steadiness.
static var capacity := 1.0

static var _motes := 0
static var _layers := 0.0


## Какой доли замысла достоин новый эффект в этом месте, от 0 до 1.
static func share(parent: Node, pos: Vector3) -> float:
	var crowding := inverse_lerp(CALM, PACKED, _motes)
	crowding = maxf(crowding, inverse_lerp(CALM_LAYERS, PACKED_LAYERS, _layers))
	var worth := capacity * lerpf(1.0, LEAN, clampf(crowding, 0.0, 1.0))
	var camera := parent.get_viewport().get_camera_3d()
	if camera == null:
		return worth
	var to := pos - camera.global_position
	if to.dot(camera.global_basis.z) > BEHIND:
		return 0.0
	var distance := clampf(inverse_lerp(NEAR, FAR, to.length()), 0.0, 1.0)
	return worth * lerpf(1.0, FAR_SHARE, distance)


## Хватает ли запаса на украшения, без которых эффект всё равно понятен.
static func is_generous(parent: Node, pos: Vector3) -> bool:
	return share(parent, pos) >= MODEST


## Сколько предметов из задуманных показать. Хоть один будет всегда, если его видно.
static func some(parent: Node, pos: Vector3, amount: int) -> int:
	return ceili(amount * share(parent, pos))


## Запускает разовое облако частиц. Второстепенное в гуще боя не начинается.
static func launch(p: CPUParticles3D, parent: Node, pos: Vector3, is_minor := false) -> void:
	var worth := share(parent, pos)
	if worth <= 0.0 or (is_minor and worth < MODEST):
		p.free()
		return
	p.one_shot = true
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = maxi(int(p.amount * worth), mini(FEWEST, p.amount))
	var layers := layers_of(p, parent, pos)
	if layers > THICK:
		var before := p.amount
		p.amount = maxi(int(before * THICK / layers), mini(FEWEST, before))
		layers *= float(p.amount) / before
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	count(p, layers)
	p.emitting = true


## Надевает на летящий предмет шлейф, урезанный под общий запас.
static func adorn(bearer: Node3D, trail: CPUParticles3D) -> void:
	var worth := maxf(share(bearer, bearer.global_position), LEAN)
	trail.amount = maxi(int(trail.amount * worth), mini(FEWEST, trail.amount))
	bearer.add_child(trail)
	count(trail)


## Частицы занимают общий запас, пока не исчезнут.
static func count(p: CPUParticles3D, layers := 0.0) -> void:
	_motes += p.amount
	_layers += layers
	p.tree_exited.connect(_forget.bind(p.amount, layers), CONNECT_ONE_SHOT)


## Сколько раз облако в этом месте закрасит весь экран.
static func layers_of(p: CPUParticles3D, parent: Node, pos: Vector3) -> float:
	var camera := parent.get_viewport().get_camera_3d()
	if camera == null:
		return 0.0
	var distance := maxf(camera.global_position.distance_to(pos), 1.0)
	var tall := 2.0 * distance * tan(deg_to_rad(camera.fov) * 0.5)
	var face := p.mesh.get_aabb().size * (p.scale_amount_min + p.scale_amount_max) * 0.5
	return p.amount * minf(face.x * face.y * FILLED / (tall * tall * SCREEN_SHAPE), 1.0)


static func _forget(amount: int, layers: float) -> void:
	_motes -= amount
	_layers -= layers
