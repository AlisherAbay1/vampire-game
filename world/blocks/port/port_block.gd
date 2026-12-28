class_name PortBlock
extends CityBlock
## Общее для порта: мокрый бетон, холодные фонари.


func ground(kit: CityKit, center: Vector3) -> void:
	_pave(kit, center, kit.ground("quay", CityKit.Ground.TILES, Color(0.17, 0.2, 0.21)))


func lamp(kit: CityKit, at: Vector3) -> void:
	PortProps.lamp(kit, at)


## Вода с берегами из бетона вместо обычной земли.
func _flood(kit: CityKit, center: Vector3, hole: Vector2) -> void:
	Basin.fill(kit, center, hole, kit.ground("harbor", CityKit.Ground.WATER, PortProps.WATER))
	kit.attach(WaterPool.new().spread(center, hole))
