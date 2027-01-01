extends Node2D
## Dibujo provisional del Custodio (VS-01): poligono orientado +X con el
## destello del sector del ultimo cast. Sin logica de dano ni de reglas:
## solo lee el estado visual que publica PlayerController.
## La rotacion la pone el padre (rotation = angulo de apuntado continuo).

var _player: PlayerController = null


func _ready() -> void:
	_player = get_parent() as PlayerController


func _draw() -> void:
	if _player == null or _player.health == null:
		return
	if not _player.health.is_alive():
		draw_circle(Vector2.ZERO, 13.0, Color(0.32, 0.32, 0.32, 0.7))
		draw_line(Vector2(-9, -9), Vector2(9, 9), Color(0.6, 0.2, 0.15, 0.9), 3.0)
		return
	# Destello del area del ultimo cast (misma geometria que el impacto).
	if _player.attack_flash > 0.0:
		var alpha := clampf(_player.attack_flash / 0.14, 0.0, 1.0) * 0.4
		var points := CombatGeometry.sector_polygon(
			Vector2.ZERO,
			Vector2.RIGHT,
			_player.last_cast_range,
			_player.last_cast_arc,
			14
		)
		draw_colored_polygon(points, Color(1.0, 0.95, 0.8, alpha))
	# Cuerpo: poligono que apunta a +X (la rotacion del nodo lo orienta al
	# cursor sin pasos de 8 direcciones).
	var body_color := Color(0.85, 0.78, 0.52)
	if _player.hurt_flash > 0.0:
		var t := clampf(_player.hurt_flash / 0.18, 0.0, 1.0)
		body_color = body_color.lerp(Color(0.9, 0.3, 0.22), t * 0.8)
	var body := PackedVector2Array(
		[
			Vector2(17, 0),
			Vector2(5, -11),
			Vector2(-12, -8),
			Vector2(-15, 0),
			Vector2(-12, 8),
			Vector2(5, 11),
		]
	)
	draw_colored_polygon(body, body_color)
	# Escudo bronce en el centro-lado de apuntado.
	draw_circle(Vector2(9, 0), 5.0, Color(0.72, 0.55, 0.3))
	draw_circle(Vector2(9, 0), 2.2, Color(0.9, 0.75, 0.45))
