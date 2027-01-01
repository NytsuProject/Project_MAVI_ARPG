extends Node2D
## Overlay de depuracion (F3, solo desarrollo): contornos de colision de
## obstaculos, hurtboxes, posiciones/estados de actores, centro de
## camara y cursor. Invisible en la version normal del juego; no forma
## parte del HUD del jugador (docs/21 §4.4).

var _font: Font = null


func _ready() -> void:
	visible = false
	_font = ThemeDB.fallback_font


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_F3:
			visible = not visible
			queue_redraw()
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	if _font == null:
		return
	# Obstaculos: huella fisica exacta (misma fuente que la colision).
	for node in get_tree().get_nodes_in_group("obstacles"):
		if node.has_method("get_debug_segments"):
			var segments: Array = node.call("get_debug_segments")
			for segment in segments:
				var points: PackedVector2Array = segment
				if points.size() >= 2:
					draw_line(points[0], points[1],
						Color(0.2, 0.9, 1.0, 0.9), 3.0, true)
		elif node.has_method("get_footprint_rect"):
			var rect: Rect2 = node.call("get_footprint_rect")
			draw_rect(rect, Color(0.2, 0.9, 1.0, 0.9), false, 2.0)
			draw_string(_font, rect.position + Vector2(2, -4), node.name,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.2, 0.9, 1.0))
	# Hurtboxes: circulo de cuerpo del objetivo.
	for node in get_tree().get_nodes_in_group("hurtboxes"):
		var hurtbox := node as Hurtbox
		if hurtbox != null:
			draw_arc(hurtbox.global_position, hurtbox.radius, 0.0, TAU, 24,
				Color(1.0, 0.3, 0.8, 0.9), 1.5)
	# Actores: jugador y enemigos con estado.
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null:
		_draw_actor_marker(player, "PLAYER", Color(0.5, 1.0, 0.7))
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as EnemyController
		if enemy != null:
			_draw_actor_marker(
				enemy, "%s [%s]" % [enemy.name, enemy.current_state_name()],
				Color(1.0, 0.6, 0.3)
			)
	# Camara y cursor.
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		var center: Vector2 = camera.global_position + camera.offset
		draw_line(center + Vector2(-26, 0), center + Vector2(26, 0),
			Color(1.0, 1.0, 0.4), 2.0)
		draw_line(center + Vector2(0, -26), center + Vector2(0, 26),
			Color(1.0, 1.0, 0.4), 2.0)
		draw_string(_font, center + Vector2(30, -8),
			"cam_off=%s" % str(camera.offset),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 1.0, 0.4))
	var cursor := get_global_mouse_position()
	draw_arc(cursor, 10.0, 0.0, TAU, 16, Color(1, 1, 1, 0.9), 1.5)


func _draw_actor_marker(actor: Node2D, label_text: String, color: Color) -> void:
	var pos := actor.global_position
	draw_line(pos + Vector2(-10, 0), pos + Vector2(10, 0), color, 1.5)
	draw_line(pos + Vector2(0, -10), pos + Vector2(0, 10), color, 1.5)
	draw_string(_font, pos + Vector2(12, -12), label_text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)
