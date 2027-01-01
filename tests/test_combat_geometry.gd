extends SceneTree
## Tests VS-01 de la geometria pura de combate (docs/19 §10).
## Bordes exactos: dentro, fuera, sobre el borde, detras y extremos.
## Ejecutar: godot --headless --path . -s tests/test_combat_geometry.gd

const GeometryScript: GDScript = preload(
	"res://scripts/gameplay/combat/combat_geometry.gd"
)

var _passes := 0
var _failures := 0


func _init() -> void:
	_run()
	print("GEOMETRY_TESTS passes=%d failures=%d" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)


func _expect_true(name: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + name)
	else:
		_failures += 1
		print("FALLO " + name)


func _expect(name: String, actual: float, expected: float,
		eps: float = 0.01) -> void:
	if absf(actual - expected) <= eps:
		_passes += 1
		print("PASO  %s = %s" % [name, str(actual)])
	else:
		_failures += 1
		print("FALLO %s: esperado %s, obtenido %s"
			% [name, str(expected), str(actual)])


func _sector(point: Vector2) -> bool:
	# Sector de la Estocada: origen 0, direccion +X, 92 px, 46 grados.
	return GeometryScript.sector_contains(
		Vector2.ZERO, Vector2.RIGHT, 92.0, 46.0, point
	)


func _run() -> void:
	# Dentro / sobre el borde / fuera por alcance.
	_expect_true("centro del sector dentro", _sector(Vector2(50, 0)))
	_expect_true("justo dentro del alcance", _sector(Vector2(91.9, 0)))
	_expect_true("sobre el borde de alcance", _sector(Vector2(92, 0)))
	_expect_true("justo fuera del alcance", not _sector(Vector2(92.1, 0)))
	_expect_true("en el origen", _sector(Vector2.ZERO))

	# Extremos angulares (+-23 grados): dentro en el borde, fuera pasado.
	var at_edge := Vector2.RIGHT.rotated(deg_to_rad(23.0)) * 60.0
	var past_edge := Vector2.RIGHT.rotated(deg_to_rad(23.5)) * 60.0
	_expect_true("extremo angular sobre el borde", _sector(at_edge))
	_expect_true("fuera del cono por 0,5 grados", not _sector(past_edge))
	var at_edge_neg := Vector2.RIGHT.rotated(deg_to_rad(-23.0)) * 60.0
	_expect_true("extremo angular negativo dentro", _sector(at_edge_neg))

	# Detras del atacante nunca entra, aunque este cerca.
	_expect_true("detras a 30 px fuera", not _sector(Vector2(-30, 0)))
	_expect_true("detras lateral fuera", not _sector(Vector2(-5, 30)))

	# Direccion no normalizada no cambia el resultado.
	_expect_true("direccion x10 igual",
		GeometryScript.sector_contains(
			Vector2.ZERO, Vector2(10, 0), 92.0, 46.0, Vector2(50, 0)
		))

	# Circulo y anillo (contratos para VS-02/VS-04, ya testeados).
	_expect_true("circulo: borde dentro", GeometryScript.circle_contains(
		Vector2.ZERO, 60.0, Vector2(60, 0)))
	_expect_true("circulo: fuera", not GeometryScript.circle_contains(
		Vector2.ZERO, 60.0, Vector2(61, 0)))
	_expect_true("anillo: banda dentro", GeometryScript.ring_contains(
		Vector2.ZERO, 70.0, 190.0, Vector2(120, 0)))
	_expect_true("anillo: agujero central fuera", not GeometryScript.ring_contains(
		Vector2.ZERO, 70.0, 190.0, Vector2(30, 0)))
	_expect_true("anillo: borde exterior dentro", GeometryScript.ring_contains(
		Vector2.ZERO, 70.0, 190.0, Vector2(190, 0)))
	_expect_true("anillo: fuera por poco", not GeometryScript.ring_contains(
		Vector2.ZERO, 70.0, 190.0, Vector2(191, 0)))

	# Contacto con circulo de hurtbox: el radio puentea el hueco y solo el hueco.
	_expect_true("sector: circulo que toca el arco entra",
		GeometryScript.sector_touches_circle(
			Vector2.ZERO, Vector2.RIGHT, 92.0, 46.0, Vector2(105, 0), 14.0))
	_expect_true("sector: circulo a 15 px del arco no entra",
		not GeometryScript.sector_touches_circle(
			Vector2.ZERO, Vector2.RIGHT, 92.0, 46.0, Vector2(108, 0), 14.0))
	_expect("distancia al sector desde dentro es 0",
		GeometryScript.distance_to_sector(
			Vector2.ZERO, Vector2.RIGHT, 92.0, 46.0, Vector2(40, 0)), 0.0)
	_expect("distancia al sector frontal fuera del arco",
		GeometryScript.distance_to_sector(
			Vector2.ZERO, Vector2.RIGHT, 92.0, 46.0, Vector2(120, 0)), 28.0)

	# El poligono del telegráfico usa los mismos parametros: su arco llega
	# exactamente al alcance y sus extremos estan a +-23 grados.
	var polygon := GeometryScript.sector_polygon(
		Vector2.ZERO, Vector2.RIGHT, 92.0, 46.0, 16
	)
	_expect_true("poligono con origen + 17 puntos de arco", polygon.size() == 18)
	_expect("punto de arco a alcance pleno", polygon[polygon.size() - 1].length(),
		92.0)
	_expect_true("extremo del poligono a 23 grados",
		absf(GeometryScript.angle_between_deg(
			polygon[polygon.size() - 1], Vector2.RIGHT) - 23.0) <= 0.01)
