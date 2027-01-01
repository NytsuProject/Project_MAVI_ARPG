extends Node2D
## Test de estabilizacion (docs/21 §4): correspondencia visual/fisica de
## los obstaculos jugables. Verifica que todo obstaculo de la zona es un
## VisualObstacle (visual procedural de la misma huella), que su forma
## de colision coincide con la huella exportada, que los raycasts y
## consultas por punto atraviesan/bloquean donde deben, que el
## corredor central queda libre de obstaculos y que el overlay F3
## existe pero arranca oculto.
## Ejecutar: godot --headless --path . res://tests/test_visual_obstacles.tscn
## Sale con codigo 1 si algo falla.

const ZoneScene: PackedScene = preload(
	"res://scenes/zones/combat_test.tscn"
)

var _passes := 0
var _failures := 0


func _ready() -> void:
	_run()


func _expect_true(name: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + name)
	else:
		_failures += 1
		print("FALLO " + name)


func _ray(from: Vector2, to: Vector2) -> Dictionary:
	var params := PhysicsRayQueryParameters2D.create(from, to)
	params.collide_with_bodies = true
	params.collide_with_areas = false
	return get_world_2d().direct_space_state.intersect_ray(params)


func _point_obstacles(at: Vector2) -> Array:
	var params := PhysicsPointQueryParameters2D.new()
	params.position = at
	params.collide_with_bodies = true
	params.collide_with_areas = false
	var hits: Array = []
	for hit in get_world_2d().direct_space_state.intersect_point(params):
		var collider: Object = hit.get("collider")
		if collider != null and (collider as Node).is_in_group("obstacles"):
			hits.append(collider)
	return hits


func _run() -> void:
	var zone: Node2D = ZoneScene.instantiate()
	add_child(zone)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var obstacles: Array = get_tree().get_nodes_in_group("obstacles")
	# docs/23: 2 bloques + 4 muros + 4 esquinas + 3 ruinas exteriores.
	_expect_true("hay 13 obstaculos visibles (bloques, muros, esquinas, ruinas)",
		obstacles.size() == 13)

	var all_visual := obstacles.size() > 0
	var all_match := true
	for obstacle in obstacles:
		var body := obstacle as VisualObstacle
		if body == null:
			all_visual = false
			continue
		var shape_node: CollisionShape2D = null
		for child in body.get_children():
			if child is CollisionShape2D:
				shape_node = child
		if shape_node == null or not (shape_node.shape is RectangleShape2D):
			all_match = false
			continue
		var rect := shape_node.shape as RectangleShape2D
		if not rect.size.is_equal_approx(body.footprint.size):
			all_match = false
	_expect_true("todo obstaculo es VisualObstacle con textura", all_visual)
	_expect_true("la colision coincide con la huella (fuente unica)", all_match)

	# Bloqueo donde se ve: rayo horizontal contra el bloque norte.
	var hit_north := _ray(Vector2(-220, -150), Vector2(280, -150))
	var collider_north: Object = hit_north.get("collider")
	_expect_true("el rayo choca con BlockNorth donde se ve",
		collider_north != null and (collider_north as Node).name == "BlockNorth")
	# Rayo vertical contra el bloque sur.
	var hit_south := _ray(Vector2(-30, 40), Vector2(-30, 320))
	var collider_south: Object = hit_south.get("collider")
	_expect_true("el rayo choca con BlockSouth donde se ve",
		collider_south != null and (collider_south as Node).name == "BlockSouth")
	# Corredor central (y=0) sin obstaculos: solo puede haber actores.
	var hit_mid := _ray(Vector2(-560, 0), Vector2(560, 0))
	var collider_mid: Object = hit_mid.get("collider")
	_expect_true("el corredor central no tiene obstaculos invisibles",
		collider_mid == null or not (collider_mid as Node).is_in_group("obstacles"))

	# Consultas por punto dentro/fuera de las huellas.
	_expect_true("punto en el centro de BlockNorth es obstaculo",
		_point_obstacles(Vector2(30, -150)).size() == 1)
	_expect_true("punto 40 px al norte de BlockNorth NO es obstaculo",
		_point_obstacles(Vector2(30, -192)).is_empty())
	_expect_true("punto en el muro superior es obstaculo",
		_point_obstacles(Vector2(0, -328)).size() == 1)
	_expect_true("punto en el muro derecho es obstaculo",
		_point_obstacles(Vector2(588, 0)).size() == 1)
	_expect_true("el punto de reaparicion no esta dentro de obstaculo alguno",
		_point_obstacles(Vector2(-350, 0)).is_empty())

	# Overlay de diagnostico: existe y arranca oculto (no ensucia el juego).
	var overlay := zone.get_node_or_null("DebugOverlay") as Node2D
	_expect_true("DebugOverlay existe y arranca oculto",
		overlay != null and not overlay.visible)
	# La instrumentacion PRE-02 queda fuera del HUD visible.
	var probe_label := zone.get_node_or_null("ProbeLayer/ProbeLabel") as CanvasItem
	_expect_true("ProbeLabel oculto (instrumentacion fuera del HUD)",
		probe_label != null and not probe_label.visible)

	print("VISUAL_OBSTACLES_TESTS passes=%d failures=%d" % [_passes, _failures])
	get_tree().quit(1 if _failures > 0 else 0)
