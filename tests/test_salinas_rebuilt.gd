extends Node2D
## Tests MAP-02B: silueta/conectividad, spawns en el eje este,
## heroes generados con huella, perimetro visible y overlay F3.
## MAP-02B es la escena principal del proyecto (docs/27).

const RebuiltScene: PackedScene = preload(
	"res://scenes/zones/salinas_lumbre_rebuilt.tscn")
const Builder = preload("res://scripts/maps/salinas_rebuilt_builder.gd")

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
	## Misma comprobacion geometrica que test_salinas_lumbre (sin
	## consultas al PhysicsDirectSpaceState durante bootstrap).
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
	print("MAP02B_TEST_STAGE=static_layout")
	_expect_true("MAP-02B es la escena principal tras aceptacion",
		str(ProjectSettings.get_setting("application/run/main_scene"))
		== "res://scenes/zones/salinas_lumbre_rebuilt.tscn")
	_expect_true("212 celdas transitables (222 menos masa del heroe)",
		Builder.get_walkable_cell_count() == 212)
	_expect_true("silueta completa conectada desde el muelle",
		Builder.is_layout_connected())
	_expect_true("spawn en el muelle (6,13)",
		Builder.is_walkable_cell(6, 13))
	_expect_true("avenida este transitable (10,9)-(11,8)-(12,7)",
		Builder.is_walkable_cell(10, 9)
		and Builder.is_walkable_cell(11, 8)
		and Builder.is_walkable_cell(12, 7))
	_expect_true("precinto del santuario transitable (19,3)",
		Builder.is_walkable_cell(19, 3))
	_expect_true("la masa del santuario no es transitable (19,2)",
		not Builder.is_walkable_cell(19, 2))
	_expect_true("ensenada inundada transitable (22,8)",
		Builder.is_walkable_cell(22, 8))

	print("MAP02B_TEST_STAGE=instantiate_scene")
	await get_tree().process_frame
	var zone := RebuiltScene.instantiate()
	add_child(zone)
	await get_tree().physics_frame
	await get_tree().physics_frame
	print("MAP02B_TEST_STAGE=scene_ready")

	var player := zone.get_node_or_null("Actors/Player") as Node2D
	_expect_true("existe un jugador", player != null)
	if player != null:
		_expect_true("jugador nace en el muelle (6,13)",
			player.position.distance_to(Builder.cell_center(6, 13)) < 1.0)
		_expect_true("spawn libre de huellas y perimetro",
			not _point_blocked_by_geometry(player.global_position, zone))
	_expect_true("2 Hostigadores y 1 Bruto vivos",
		int(zone.call("alive_enemy_count")) == 3)
	_expect_true("overlay F3 instanciado",
		zone.get_node_or_null("DebugOverlay") != null)
	_expect_true("constructor MAP-02B activo",
		zone.get_node_or_null("MapBuilder") != null)
	for hero_name in ["SanctuaryBell", "ArchGate", "Shipwreck",
			"PierDebris", "SaltCluster_Plaza"]:
		_expect_true("heroe presente: " + hero_name,
			zone.get_node_or_null("Actors/" + hero_name) != null)

	var boundary := zone.get_node_or_null(
		"MapBuilder/CoastBoundary") as MapBoundsCollider
	_expect_true("perimetro con segmentos fisicos y visibles",
		boundary != null and boundary.get_debug_segments().size() >= 12)
	_expect_true("explanada central libre (13,8)",
		not _point_blocked_by_geometry(Builder.cell_center(13, 8), zone))
	_expect_true("avenida libre en el arco (12,7)",
		not _point_blocked_by_geometry(Builder.cell_center(12, 7), zone))
	var front_mid: Vector2 = (
		Builder.cell_north(21, 2) + Vector2(0, 64)
		+ Builder.cell_north(18, 2) + Vector2(0, 64)) * 0.5
	_expect_true("la huella del santuario bloquea en su frente",
		_point_blocked_by_geometry(front_mid, zone))
	_expect_true("hay cuerpos con huella en el grupo obstacles",
		get_tree().get_nodes_in_group("obstacles").size() >= 6)

	print("SALINAS_REBUILT_TESTS passes=%d failures=%d" % [
		_passes, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func _ready() -> void:
	get_tree().create_timer(90.0).timeout.connect(
		func() -> void:
			push_error("MAP02B_TEST_TIMEOUT stage did not finish within 90 seconds.")
			get_tree().quit(1)
	)
	_run()
