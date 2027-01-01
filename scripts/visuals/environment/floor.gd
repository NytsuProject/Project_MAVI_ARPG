class_name ZonaFloor
extends Node2D
## Suelo de la zona de combate (Fase B/C de estabilización, docs/21).
##
## Vive en un nodo Background HERMANO y ANTERIOR al contenedor Actors:
## el suelo se dibuja siempre por detras de los actores (orden de arbol,
## sin y-sort entre ambos). Es la correccion estructural de la
## desaparicion de actores: antes el suelo lo dibujaba la raiz con
## y_sort_enabled y tapaba a todo actor con Y global < 0.
##
## Dibujo estatico y cacheado: los detalles se generan una sola vez en
## _ready con semilla fija (determinista) y _draw solo los pinta.

@export var arena_rect: Rect2 = Rect2(-576, -316, 1152, 632)
@export var spawn_position: Vector2 = Vector2(-350, 0)
@export var seed_value: int = 1234

var _patches: Array = []  # [{pos, radius, color}]
var _crusts: Array = []  # [PackedVector2Array]
var _cracks: Array = []  # [PackedVector2Array]
var _stones: Array = []  # [PackedVector2Array]
var _pools: Array = []  # elipses de salmuera (planas, no colisionables)
var _rings: Array = []  # {center, radius, start, span} motivos de ruina


func _ready() -> void:
	_build_details()
	queue_redraw()


func _build_details() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in range(70):
		_patches.append(
			{
				"pos": Vector2(
					rng.randf_range(arena_rect.position.x + 16.0,
						arena_rect.end.x - 16.0),
					rng.randf_range(arena_rect.position.y + 16.0,
						arena_rect.end.y - 16.0)
				),
				"radius": rng.randf_range(6.0, 26.0),
			}
		)
	for i in range(90):
		_crusts.append(_small_polygon(rng, 5.0))
	for i in range(22):
		_cracks.append(_crack_polyline(rng))
	for i in range(36):
		_stones.append(_small_polygon(rng, 9.0))
	# Charcos de salmuera: tinte plano turquesa oscuro (decoracion
	# no colisionable; se lee como suelo humedo, no como obstaculo).
	for i in range(5):
		_pools.append(_pool_polygon(rng))
	# Anillos de ruina rotos: motivos circulares planos de piedra clara.
	for i in range(3):
		_rings.append({
			"center": _random_in_arena(rng),
			"radius": rng.randf_range(30.0, 52.0),
			"start": rng.randf_range(0.0, TAU),
			"span": rng.randf_range(2.2, 4.4),
		})


func _pool_polygon(rng: RandomNumberGenerator) -> PackedVector2Array:
	var center := _random_in_arena(rng)
	var rx := rng.randf_range(26.0, 54.0)
	var ry := rx * rng.randf_range(0.35, 0.55)
	var points := PackedVector2Array()
	for i in range(14):
		var angle := TAU * float(i) / 14.0
		var wobble := rng.randf_range(0.8, 1.15)
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry) * wobble)
	return points


func _random_in_arena(rng: RandomNumberGenerator) -> Vector2:
	return Vector2(
		rng.randf_range(arena_rect.position.x + 20.0, arena_rect.end.x - 20.0),
		rng.randf_range(arena_rect.position.y + 20.0, arena_rect.end.y - 20.0)
	)


func _small_polygon(rng: RandomNumberGenerator, max_radius: float) -> PackedVector2Array:
	var center := _random_in_arena(rng)
	var points := PackedVector2Array()
	var sides := rng.randi_range(3, 5)
	for i in range(sides):
		var angle := TAU * float(i) / float(sides) + rng.randf_range(-0.3, 0.3)
		var r := rng.randf_range(max_radius * 0.4, max_radius)
		points.append(center + Vector2.from_angle(angle) * r)
	return points


func _crack_polyline(rng: RandomNumberGenerator) -> PackedVector2Array:
	var points := PackedVector2Array()
	var pos := _random_in_arena(rng)
	var dir := Vector2.from_angle(rng.randf_range(0.0, TAU))
	points.append(pos)
	for i in range(rng.randi_range(3, 6)):
		pos += dir.rotated(rng.randf_range(-0.7, 0.7)) * rng.randf_range(8.0, 26.0)
		points.append(pos)
	return points


func _draw() -> void:
	draw_rect(arena_rect, Color(0.16, 0.17, 0.15))
	for entry in _patches:
		var patch: Dictionary = entry
		draw_circle(
			patch["pos"], float(patch["radius"]), Color(0.21, 0.21, 0.18, 0.5)
		)
	for polygon in _crusts:
		draw_colored_polygon(polygon, Color(0.72, 0.71, 0.64, 0.45))
	for polygon in _stones:
		draw_colored_polygon(polygon, Color(0.3, 0.32, 0.33, 0.8))
		var outline := PackedVector2Array(polygon)
		outline.append(polygon[0])
		draw_polyline(outline, Color(0.12, 0.13, 0.14, 0.9), 1.5)
	for line in _cracks:
		draw_polyline(line, Color(0.07, 0.08, 0.08, 0.85), 2.0)
	for pool in _pools:
		draw_colored_polygon(pool, Color(0.16, 0.3, 0.32, 0.45))
	for ring in _rings:
		var entry: Dictionary = ring
		draw_arc(
			entry["center"], float(entry["radius"]), float(entry["start"]),
			float(entry["start"]) + float(entry["span"]), 36,
			Color(0.62, 0.6, 0.53, 0.55), 4.0
		)
	draw_rect(arena_rect, Color(0.45, 0.4, 0.3), false, 10.0)
	# Refugio: anillo del punto de reaparicion (checkpoint provisional).
	draw_arc(spawn_position, 34.0, 0.0, TAU, 40, Color(0.5, 0.8, 0.7, 0.8), 3.0)
	draw_arc(spawn_position, 12.0, 0.0, TAU, 24, Color(0.5, 0.8, 0.7, 0.5), 2.0)
