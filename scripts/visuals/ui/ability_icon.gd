class_name AbilityIcon
extends RefCounted
## Iconos procedurales vectoriales de habilidades (docs/21 §7.6): se
## dibujan con primitivas sobre cualquier CanvasItem dentro de un
## Rect2. Sin recursos externos. Kinds: basic (espada en diagonal),
## estocada (ancla), dodge (dobles galones). Barrido y Muro Andante se
## anadiran con VS-02 (docs/21 §8): aqui aun no existen como slots.


static func draw_icon(item: CanvasItem, kind: String, rect: Rect2,
		color: Color) -> void:
	match kind:
		"basic":
			_draw_basic(item, rect, color)
		"estocada":
			_draw_estocada(item, rect, color)
		"dodge":
			_draw_dodge(item, rect, color)
		_:
			item.draw_circle(rect.get_center(), rect.size.x * 0.2, color)


static func _draw_basic(item: CanvasItem, rect: Rect2, color: Color) -> void:
	# Espada: hoja diagonal hacia arriba-derecha, guarda y empuñadura.
	var base := rect.get_center() + Vector2(-rect.size.x * 0.28, rect.size.y * 0.3)
	var tip := rect.get_center() + Vector2(rect.size.x * 0.34, -rect.size.y * 0.36)
	var dir := (tip - base).normalized()
	var perp := dir.orthogonal()
	item.draw_line(base, tip, color, 3.0)
	item.draw_line(tip - dir * 6.0 - perp * 3.0, tip, color, 3.0)
	item.draw_line(tip - dir * 6.0 + perp * 3.0, tip, color, 3.0)
	var guard_center := base + dir * 4.0
	item.draw_line(
		guard_center - perp * rect.size.x * 0.16,
		guard_center + perp * rect.size.x * 0.16, color, 3.0
	)
	item.draw_line(base, base - dir * rect.size.x * 0.22, color, 4.0)


static func _draw_estocada(item: CanvasItem, rect: Rect2, color: Color) -> void:
	# Ancla: anilla superior, eje vertical, cruceta y palas curvas.
	var center := rect.get_center()
	var radius := minf(rect.size.x, rect.size.y)
	var top := center + Vector2(0, -radius * 0.38)
	var bottom := center + Vector2(0, radius * 0.3)
	item.draw_arc(top, radius * 0.11, 0.0, TAU, 16, color, 2.5)
	item.draw_line(top + Vector2(0, radius * 0.11), bottom, color, 3.0)
	var cross_y := center.y - radius * 0.08
	item.draw_line(
		Vector2(center.x - radius * 0.24, cross_y),
		Vector2(center.x + radius * 0.24, cross_y), color, 3.0
	)
	var arc_points := PackedVector2Array()
	for i in range(13):
		var t := float(i) / 12.0
		var angle := PI + t * PI
		arc_points.append(
			center + Vector2(cos(angle), sin(angle) * 0.8) * radius * 0.3
			+ Vector2(0, radius * 0.05)
		)
	item.draw_polyline(arc_points, color, 3.0)
	if arc_points.size() >= 2:
		item.draw_line(
			arc_points[0],
			arc_points[0] + Vector2(-radius * 0.1, -radius * 0.14), color, 3.0
		)
		item.draw_line(
			arc_points[arc_points.size() - 1],
			arc_points[arc_points.size() - 1] + Vector2(radius * 0.1, -radius * 0.14),
			color, 3.0
		)


static func _draw_dodge(item: CanvasItem, rect: Rect2, color: Color) -> void:
	# Dobles galones (chevrons) hacia la derecha: desplazamiento rapido.
	var center := rect.get_center()
	var h := rect.size.y * 0.34
	for offset in [-rect.size.x * 0.14, rect.size.x * 0.08]:
		var x := center.x + float(offset)
		var points := PackedVector2Array([
			Vector2(x - rect.size.x * 0.14, center.y - h),
			Vector2(x + rect.size.x * 0.1, center.y),
			Vector2(x - rect.size.x * 0.14, center.y + h),
		])
		item.draw_polyline(points, color, 4.0)
