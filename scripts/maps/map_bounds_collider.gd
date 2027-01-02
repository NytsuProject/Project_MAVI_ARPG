class_name MapBoundsCollider
extends StaticBody2D
## Segmentos físicos del perímetro de una zona. La misma geometría
## alimenta el dibujo de depuración para que ninguna colisión sea invisible.

var _debug_segments: Array[PackedVector2Array] = []

func _ready() -> void:
	add_to_group("obstacles")

func add_segment(a: Vector2, b: Vector2, thickness: float = 16.0) -> void:
	var delta := b - a
	var length := delta.length()
	if length < 1.0:
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(length + 2.0, thickness)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = (a + b) * 0.5
	collision.rotation = delta.angle()
	add_child(collision)
	_debug_segments.append(PackedVector2Array([a, b]))

func get_debug_segments() -> Array[PackedVector2Array]:
	return _debug_segments

func get_footprint_rect() -> Rect2:
	if _debug_segments.is_empty():
		return Rect2()
	var first: Vector2 = _debug_segments[0][0]
	var bounds := Rect2(first, Vector2.ZERO)
	for segment in _debug_segments:
		bounds = bounds.expand(segment[0])
		bounds = bounds.expand(segment[1])
	return bounds
