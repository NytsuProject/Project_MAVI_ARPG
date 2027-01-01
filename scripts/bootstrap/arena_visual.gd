extends Node2D
## Dibujo gris de la arena PRE-03 (sin arte final): suelo, rejilla,
## obstaculo central y limites. No calcula gameplay.

const ARENA_HALF := Vector2(560.0, 300.0)
const OBSTACLE_RECT := Rect2(120.0, 20.0, 120.0, 80.0)


func _draw() -> void:
	var rect := Rect2(-ARENA_HALF, ARENA_HALF * 2.0)
	draw_rect(rect, Color(0.07, 0.16, 0.18))
	for x in range(-560, 561, 80):
		draw_line(Vector2(x, -300), Vector2(x, 300), Color(0.12, 0.24, 0.26), 1.0)
	for y in range(-300, 301, 80):
		draw_line(Vector2(-560, y), Vector2(560, y), Color(0.12, 0.24, 0.26), 1.0)
	draw_rect(OBSTACLE_RECT, Color(0.35, 0.32, 0.24))
	draw_rect(OBSTACLE_RECT, Color(0.75, 0.68, 0.42), false, 3.0)
	draw_rect(rect, Color(0.85, 0.75, 0.45), false, 4.0)
