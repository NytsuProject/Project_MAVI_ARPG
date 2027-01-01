class_name CombatGeometry
extends RefCounted
## Geometria PURA de combate (VS-01, docs/19 §10).
##
## Una sola fuente de verdad para telegráficos e impactos: las funciones
## *_contains deciden si un CENTRO esta dentro de la forma; las funciones
## *_touches_circle deciden si el circulo de una hurtbox toca la forma.
## El dibujo del telegráfico (sector_polygon) usa los mismos parametros
## (origen, direccion, alcance, arco), nunca otra formula.
##
## Determinista y sin escena: testeable en tests/test_combat_geometry.gd.
## Soporta sector (melee/cono/linea estrecha), circulo y anillo; las areas
## persistentes de VS-02 consultaran estas mismas funciones por tick.

const EPSILON := 0.001


static func angle_between_deg(a: Vector2, b: Vector2) -> float:
	if a.length() <= 0.0001 or b.length() <= 0.0001:
		return 0.0
	return rad_to_deg(absf(a.angle_to(b)))


static func sector_contains(
	origin: Vector2, direction: Vector2, range_px: float, arc_degrees: float, point: Vector2
) -> bool:
	var to_point := point - origin
	var dist := to_point.length()
	if dist > range_px + EPSILON:
		return false
	if dist <= 0.0001 or direction.length() <= 0.0001:
		return true
	return angle_between_deg(direction, to_point) <= arc_degrees * 0.5 + EPSILON


static func circle_contains(center: Vector2, radius: float, point: Vector2) -> bool:
	return center.distance_to(point) <= radius + EPSILON


static func ring_contains(
	center: Vector2, inner_radius: float, outer_radius: float, point: Vector2
) -> bool:
	var dist := center.distance_to(point)
	return dist >= inner_radius - EPSILON and dist <= outer_radius + EPSILON


static func _distance_to_segment(point: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var length_sq := ab.length_squared()
	if length_sq <= 0.000001:
		return point.distance_to(a)
	var t := clampf((point - a).dot(ab) / length_sq, 0.0, 1.0)
	return point.distance_to(a + ab * t)


static func distance_to_sector(
	origin: Vector2, direction: Vector2, range_px: float, arc_degrees: float, point: Vector2
) -> float:
	if sector_contains(origin, direction, range_px, arc_degrees, point):
		return 0.0
	var dir := direction.normalized() if direction.length() > 0.0001 else Vector2.RIGHT
	var half := deg_to_rad(arc_degrees * 0.5)
	var end_a := origin + dir.rotated(-half) * range_px
	var end_b := origin + dir.rotated(half) * range_px
	var best := minf(
		_distance_to_segment(point, origin, end_a),
		_distance_to_segment(point, origin, end_b)
	)
	# Arco: si el punto esta dentro del angulo, lo mas cerca es la frontera radial.
	var to_point := point - origin
	if to_point.length() > 0.0001 and angle_between_deg(dir, to_point) <= rad_to_deg(half) + EPSILON:
		best = minf(best, absf(to_point.length() - range_px))
	else:
		best = minf(best, minf(point.distance_to(end_a), point.distance_to(end_b)))
	return best


static func sector_touches_circle(
	origin: Vector2,
	direction: Vector2,
	range_px: float,
	arc_degrees: float,
	center: Vector2,
	radius: float
) -> bool:
	return distance_to_sector(origin, direction, range_px, arc_degrees, center) <= radius + EPSILON


static func circle_touches_circle(
	center: Vector2, radius: float, other_center: Vector2, other_radius: float
) -> bool:
	return center.distance_to(other_center) <= radius + other_radius + EPSILON


static func ring_touches_circle(
	center: Vector2,
	inner_radius: float,
	outer_radius: float,
	other_center: Vector2,
	other_radius: float
) -> bool:
	var dist := center.distance_to(other_center)
	var ring_distance := 0.0
	if dist < inner_radius:
		ring_distance = inner_radius - dist
	elif dist > outer_radius:
		ring_distance = dist - outer_radius
	return ring_distance <= other_radius + EPSILON


## Puntos del poligono del sector (para DIBUJAR el telegráfico). Mismos
## parametros que sector_contains: origen, direccion, alcance y arco.
static func sector_polygon(
	origin: Vector2,
	direction: Vector2,
	range_px: float,
	arc_degrees: float,
	segments: int = 16
) -> PackedVector2Array:
	var points := PackedVector2Array()
	points.append(origin)
	var dir := direction.normalized() if direction.length() > 0.0001 else Vector2.RIGHT
	var half := deg_to_rad(arc_degrees * 0.5)
	var steps := maxi(segments, 1)
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var angle := -half + 2.0 * half * t
		points.append(origin + dir.rotated(angle) * range_px)
	return points
