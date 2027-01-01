extends Node2D
## Tests MAP-02A: conectividad, retícula, spawns, borde visible,
## colisiones de obstáculos, landmarks y overlay F3.

const SalinasScene: PackedScene = preload(
	"res://scenes/zones/salinas_lumbre_playtest.tscn")
const Builder = preload("res://scripts/maps/salinas_lumbre_builder.gd")

var _passes := 0
var _failures := 0

func _expect_true(label_text: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + label_text)
	else:
		_failures += 1
		print("FALLO " + label_text)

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
	print("MAP02A_TEST_STAGE=static_layout")
	_expect_true("escena principal configurada para MAP-02A",
		str(ProjectSettings.get_setting("application/run/main_scene"))
		== "res://scenes/zones/salinas_lumbre_playtest.tscn")
	_expect_true("el mapa contiene más de 220 celdas transitables",
		Builder.get_walkable_cell_count() >= 220)
	_expect_true("todas las regiones están conectadas desde el acceso",
		Builder.is_layout_connected())
	_expect_true("el spawn está dentro del acceso",
		Builder.is_walkable_cell(5, 16))
	_expect_true("el patio principal es transitable",
		Builder.is_walkable_cell(13, 13))
	_expect_true("el santuario está conectado",
		Builder.is_walkable_cell(15, 5))
	_expect_true("la terraza oriental está conectada",
		Builder.is_walkable_cell(22, 12))

	print("MAP02A_TEST_STAGE=instantiate_scene")
	await get_tree().process_frame
	var zone := SalinasScene.instantiate()
	add_child(zone)
	print("MAP02A_TEST_STAGE=await_physics")
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("MAP02A_TEST_STAGE=scene_ready")

	var player := zone.get_node_or_null("Actors/Player") as Node2D
	_expect_true("existe un jugador", player != null)
	if player != null:
		_expect_true("jugador nace en el acceso costero",
			player.position.distance_to(Builder.cell_center(5, 16)) < 1.0)
		print("MAP02A_TEST_STAGE=player_collision_query")
		_expect_true("spawn libre de colisión",
			_point_obstacles(player.global_position).is_empty())

	_expect_true("VS-01 conserva dos Hostigadores y un Bruto",
		int(zone.call("alive_enemy_count")) == 3)
	_expect_true("overlay F3 está instanciado",
		zone.get_node_or_null("DebugOverlay") != null)
	_expect_true("constructor de mapa está activo",
		zone.get_node_or_null("MapBuilder") != null)

	var boundary := zone.get_node_or_null(
		"MapBuilder/CoastBoundary") as MapBoundsCollider
	_expect_true("el perímetro tiene segmentos físicos y visibles",
		boundary != null and boundary.get_debug_segments().size() >= 60)
	print("MAP02A_TEST_STAGE=patio_collision_query")
	_expect_true("patio de combate no tiene obstáculos centrales",
		_point_obstacles(Builder.cell_center(13, 13)).is_empty())
	_expect_true("hay obstáculos con huella física",
		get_tree().get_nodes_in_group("obstacles").size() >= 4)

	print("SALINAS_LUMBRE_TESTS passes=%d failures=%d" % [
		_passes, _failures
	])
	get_tree().quit(1 if _failures > 0 else 0)

func _ready() -> void:
	get_tree().create_timer(90.0).timeout.connect(
		func() -> void:
			push_error("MAP02A_TEST_TIMEOUT stage did not finish within 90 seconds.")
			get_tree().quit(1)
	)
	_run()
