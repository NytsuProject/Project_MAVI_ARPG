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

func _point_blocked_by_geometry(at: Vector2, zone: Node) -> bool:
	## Comprueba contra las mismas huellas rectangulares y líneas que
	## construyen las CollisionShape2D. Evita bloquear el test headless
	## por consultas al PhysicsDirectSpaceState durante bootstrap.
	for obstacle in zone.get_tree().get_nodes_in_group("obstacles"):
		if obstacle.has_method("get_debug_segments"):
			var segments: Array = obstacle.call("get_debug_segments")
			for segment in segments:
				var points: PackedVector2Array = segment
				if points.size() < 2:
					continue
				var a: Vector2 = points[0]
				var b: Vector2 = points[1]
				var delta := b - a
				var denom := maxf(delta.length_squared(), 0.001)
				var t := clampf((at - a).dot(delta) / denom, 0.0, 1.0)
				var nearest := a + delta * t
				if at.distance_to(nearest) <= 9.0:
					return true
		elif obstacle.has_method("get_footprint_rect"):
			var footprint: Rect2 = obstacle.call("get_footprint_rect")
			if footprint.has_point(at):
				return true
	return false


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
		_expect_true("spawn libre de huellas y perímetro",
			not _point_blocked_by_geometry(player.global_position, zone))

	_expect_true("VS-01 conserva dos Hostigadores y un Bruto",
		int(zone.call("alive_enemy_count")) == 3)
	_expect_true("overlay F3 está instanciado",
		zone.get_node_or_null("DebugOverlay") != null)
	_expect_true("constructor de mapa está activo",
		zone.get_node_or_null("MapBuilder") != null)

	var boundary := zone.get_node_or_null(
		"MapBuilder/CoastBoundary") as MapBoundsCollider
	_expect_true("el perímetro tiene segmentos físicos y visibles",
		boundary != null and boundary.get_debug_segments().size() >= 12)
	print("MAP02A_TEST_STAGE=patio_collision_query")
	_expect_true("patio de combate no tiene obstáculos centrales",
		not _point_blocked_by_geometry(Builder.cell_center(13, 13), zone))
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
