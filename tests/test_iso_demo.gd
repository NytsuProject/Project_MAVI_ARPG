extends Node2D
## Test MAP-01 (docs/24): habitacion demo isometrica.
## Verifica la matematica de reticula del constructor, que la
## sala construye suelos/muros/props/colisiones, que jugador y
## enemigos aparecen donde deben, y que muros traseros, cajas y
## retencion frontal bloquean donde se ve (grupo "obstacles").
## Ejecutar: godot --headless --path . res://tests/test_iso_demo.tscn
## Sale con codigo 1 si algo falla.

const DemoScene: PackedScene = preload(
	"res://scenes/zones/iso_demo_room.tscn")
const Builder := preload("res://scripts/maps/iso_room_builder.gd")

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
	# Matematica de reticula (estatica, sin escena).
	_expect_true("cell_center(0,0) = ORIGIN + (0,32)",
		Builder.cell_center(0, 0) == Vector2(-64, -108))
	_expect_true("avanzar en c baja a la derecha (+64,+32)",
		Builder.cell_north(1, 0) - Builder.cell_north(0, 0)
		== Vector2(64, 32))
	_expect_true("avanzar en r baja a la izquierda (-64,+32)",
		Builder.cell_north(0, 1) - Builder.cell_north(0, 0)
		== Vector2(-64, 32))
	var corners: Dictionary = Builder.room_corners()
	_expect_true("la sala es mas ancha que alta y queda acotada",
		(corners["E"] as Vector2).x <= 720.0
		and (corners["W"] as Vector2).x >= -560.0
		and (corners["S"] as Vector2).y <= 460.0
		and (corners["N"] as Vector2).y >= -200.0)

	await get_tree().process_frame
	var zone: Node2D = DemoScene.instantiate()
	add_child(zone)
	await get_tree().physics_frame
	await get_tree().physics_frame

	# Construccion: suelos COLS x ROWS, esquina + tramos, 3 pilares, 3 cajas.
	var floors := 0
	var walls := 0
	var pillars := 0
	var crates := 0
	for child in zone.get_node("Actors").get_children():
		if not (child is Sprite2D):
			continue
		if child.name.begins_with("Floor_"):
			floors += 1
		elif child.name.begins_with("Wall"):
			walls += 1
		elif child.name.begins_with("Pillar_"):
			pillars += 1
		elif child.name.begins_with("Crate"):
			crates += 1
	_expect_true("suelos de celda construidos (COLS x ROWS)",
		floors == Builder.COLS * Builder.ROWS)
	_expect_true("esquina trasera + tramos NE/NW de muro",
		walls == 1 + (Builder.COLS - 1) + (Builder.ROWS - 1))
	_expect_true("3 pilares de esquina", pillars == 3)
	_expect_true("3 cajas prop", crates == 3)

	# Actores: jugador en su celda; Hostigador y Bruto vivos.
	_expect_true("hay exactamente un jugador en grupo",
		get_tree().get_nodes_in_group("player").size() == 1)
	var player := zone.get_node("Actors/Player") as Node2D
	_expect_true("el jugador nace en la celda (1,3)",
		player != null
		and player.position.distance_to(Builder.cell_center(1, 3)) < 1.0)
	_expect_true("2 Hostigadores y 1 Bruto vivos al inicio",
		int(zone.call("alive_enemy_count")) == 3)

	# Colisiones donde se ve.
	var center: Vector2 = Builder.cell_center(3, 2)
	_expect_true("el centro de la sala esta libre",
		_point_obstacles(center).is_empty())
	var n_pt: Vector2 = corners["N"]
	var e_pt: Vector2 = corners["E"]
	var s_pt: Vector2 = corners["S"]
	var ne_mid_inside := (n_pt + e_pt) * 0.5 + Vector2(-3.2, 6.4)
	_expect_true("la cara del muro NE bloquea",
		not _point_obstacles(ne_mid_inside).is_empty())
	var se_mid_outside := (e_pt + s_pt) * 0.5 + Vector2(6.4, -3.2)
	_expect_true("la retencion frontal SE impide salir de la sala",
		not _point_obstacles(se_mid_outside).is_empty())
	_expect_true("la caja de madera (7,4) bloquea en su huella",
		not _point_obstacles(
			Builder.cell_center(7, 4) + Vector2(0, 20)).is_empty())
	_expect_true("fuera de la sala (al sur) no hay obstaculo flotante",
		_point_obstacles(Vector2(0, 620)).is_empty())

	print("ISO_DEMO_TESTS passes=%d failures=%d" % [_passes, _failures])
	get_tree().quit(1 if _failures > 0 else 0)
