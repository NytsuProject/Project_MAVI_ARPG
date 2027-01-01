class_name VisualObstacle
extends StaticBody2D
## Obstaculo visible con FUENTE UNICA de geometria (docs/21 §4.1).
##
## El Rect2 exportado `footprint` (coordenadas locales a este nodo)
## define a la vez la CollisionShape2D (creada en _ready, sin forma en
## la escena) y el dibujo (textura generada de docs/22 si hay
## `visual_texture_path`, o ruina procedural registrada en _draw).
## Visual y colision derivan del mismo rectangulo: es imposible el
## desajuste "se ve de 120 pero colisiona de 160". El arte puede
## sobresalir POR ENCIMA de la huella (altura decorativa), nunca
## extender la zona de bloqueo mas alla de la huella (docs/22 §6).
##
## Dibujo en espacio (u,v): u a lo largo del eje largo de la huella, v
## hacia el espectador. Horizontal (ancho >= alto): x=u, y=v. Vertical:
## x=v, y=-u. La cara superior se dibuja como banda por encima del
## borde lejano (altura `wall_height`, <= 26 px): un actor DETRAS del
## obstaculo queda tapado como ma)ximo esa franja, igual que en un
## ARPG clasico; nunca desaparece entero (docs/21 §5: el suelo ya no
## compite; el tapado parcial tras un muro bajo es comportamiento
## buscado, no el bug de desaparicion).

@export var footprint: Rect2 = Rect2(-65, -32, 130, 64)
@export var seed_value: int = 77
@export var wall_height: float = 22.0
## Arte generado opcional (docs/22): si se indica, sustituye al dibujo
## procedural. `tile_visual` repite la textura a lo largo del muro;
## si no, se dibuja una pieza con su base sobre el borde cercano.
@export var visual_texture_path: String = ""
## Segunda textura para alternar en el tileo (variante A/B: rompe la
## repeticion visible del muro recto, docs/23 ronda 2).
@export var visual_texture_alt_path: String = ""
@export var visual_height: float = 150.0
@export var visual_width: float = 170.0
@export var tile_visual: bool = false
## En muros verticales, rotar +90° en vez de -90° (la cara del arte mira
## hacia el exterior correcto: muro derecho sobresale al este).
@export var flip_visual_rotation: bool = false
## Voltea la textura en horizontal (esquinas/terminales este con la
## misma pieza base, sin archivos espejo: docs/23 ENV-01).
@export var flip_visual_h: bool = false

var _visual_texture: Texture2D = null
var _visual_texture_alt: Texture2D = null

var _salt_top: Array = []  # PackedVector2Array en (u,v), banda superior
var _salt_front: Array = []  # idem, cara frontal
var _cracks: Array = []  # PackedVector2Array en (u,v)
var _joints: Array = []  # float[] posiciones u de las juntas entre bloques
var _glints: Array = []  # destellos nacar en la banda superior


func _ready() -> void:
	add_to_group("obstacles")
	var shape_node := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = footprint.size
	shape_node.shape = rect
	shape_node.position = footprint.get_center()
	add_child(shape_node)
	if visual_texture_path != "" and ResourceLoader.exists(visual_texture_path):
		_visual_texture = load(visual_texture_path) as Texture2D
	if visual_texture_alt_path != "" \
			and ResourceLoader.exists(visual_texture_alt_path):
		_visual_texture_alt = load(visual_texture_alt_path) as Texture2D
	if _visual_texture == null:
		_build_details()
	queue_redraw()


## Huella fisica en coordenadas globales (la usa el overlay F3).
func get_footprint_rect() -> Rect2:
	return Rect2(global_position + footprint.position, footprint.size)


func _is_horizontal() -> bool:
	return footprint.size.x >= footprint.size.y


func _long() -> float:
	return maxf(footprint.size.x, footprint.size.y)


func _short() -> float:
	return minf(footprint.size.x, footprint.size.y)


func _p(uv: Vector2) -> Vector2:
	## (u,v) centrado en la huella -> coordenadas locales del nodo.
	var centered := uv if _is_horizontal() else Vector2(uv.y, -uv.x)
	return centered + footprint.get_center()


func _poly(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for uv in points:
		out.append(_p(uv))
	return out


func _build_details() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 1000003 + int(_long()) * 131 + int(_short())
	var length := _long()
	var width := _short()
	# Juntas entre sillares a lo largo del eje largo.
	var u := -length * 0.5 + rng.randf_range(12.0, 24.0)
	while u < length * 0.5 - 8.0:
		_joints.append(u)
		u += rng.randf_range(22.0, 34.0)
	# Costras de sal en la banda superior.
	var n_top := clampi(int(length / 18.0), 3, 48)
	for i in range(n_top):
		_salt_top.append(_small_shape(rng, length, -width * 0.5 - wall_height, -width * 0.5 + 3.0))
	# Costras en la cara frontal.
	var n_front := clampi(int(length / 30.0), 2, 24)
	for i in range(n_front):
		_salt_front.append(_small_shape(rng, length, -width * 0.5 + 4.0, width * 0.5 - 4.0))
	# Grietas en la cara frontal.
	for i in range(rng.randi_range(1, 3)):
		var line := PackedVector2Array()
		var pos := Vector2(
			rng.randf_range(-length * 0.42, length * 0.42),
			rng.randf_range(-width * 0.3, width * 0.1)
		)
		line.append(pos)
		for j in range(rng.randi_range(2, 4)):
			pos += Vector2(rng.randf_range(-9.0, 9.0), rng.randf_range(5.0, 13.0))
			line.append(pos)
		_cracks.append(line)
	# Destellos de nacar ocasionales en la parte superior.
	for i in range(rng.randi_range(0, 2)):
		_glints.append(_small_shape(rng, length, -width * 0.5 - wall_height + 2.0, -width * 0.5 - 3.0))


func _small_shape(rng: RandomNumberGenerator, length: float, v_min: float,
		v_max: float) -> PackedVector2Array:
	var center := Vector2(
		rng.randf_range(-length * 0.48, length * 0.48),
		rng.randf_range(v_min, v_max)
	)
	var points := PackedVector2Array()
	var sides := rng.randi_range(3, 5)
	for i in range(sides):
		var angle := TAU * float(i) / float(sides) + rng.randf_range(-0.35, 0.35)
		var r := rng.randf_range(2.5, 6.5)
		points.append(center + Vector2.from_angle(angle) * r)
	return points


func _draw() -> void:
	if _visual_texture != null:
		_draw_texture_visual()
		return
	var length := _long()
	var width := _short()
	var hl := length * 0.5
	var hw := width * 0.5
	var top_v := -hw - wall_height
	# Sombra proyectada en el suelo (hacia +u/+v: abajo-derecha).
	draw_colored_polygon(
		_poly([
			Vector2(-hl + 4.0, -hw + 3.0), Vector2(hl + 4.0, -hw + 3.0),
			Vector2(hl + 11.0, hw + 9.0), Vector2(-hl + 11.0, hw + 9.0),
		]),
		Color(0.05, 0.05, 0.05, 0.32)
	)
	# Cara frontal (la huella misma) y su franja inferior mas oscura.
	draw_colored_polygon(
		_poly([Vector2(-hl, -hw), Vector2(hl, -hw), Vector2(hl, hw), Vector2(-hl, hw)]),
		Color(0.36, 0.37, 0.36)
	)
	draw_colored_polygon(
		_poly([
			Vector2(-hl, hw * 0.3), Vector2(hl, hw * 0.3),
			Vector2(hl, hw), Vector2(-hl, hw),
		]),
		Color(0.28, 0.29, 0.28)
	)
	# Cara superior: banda sobre el borde lejano, desplazada atras (-u).
	draw_colored_polygon(
		_poly([
			Vector2(-hl - 3.0, top_v), Vector2(hl - 3.0, top_v),
			Vector2(hl, -hw), Vector2(-hl, -hw),
		]),
		Color(0.52, 0.52, 0.48)
	)
	# Testero derecho (volumen en el extremo +u).
	draw_colored_polygon(
		_poly([
			Vector2(hl - 3.0, top_v), Vector2(hl + 5.0, top_v + wall_height * 0.3),
			Vector2(hl + 5.0, hw), Vector2(hl, hw),
		]),
		Color(0.3, 0.31, 0.3)
	)
	# Juntas entre sillares.
	for ju in _joints:
		var joint_u := float(ju)
		draw_line(_p(Vector2(joint_u, -hw)), _p(Vector2(joint_u, hw)),
			Color(0.16, 0.17, 0.16, 0.65), 2.0)
		draw_line(
			_p(Vector2(joint_u - 3.0, top_v)), _p(Vector2(joint_u, -hw)),
			Color(0.22, 0.23, 0.22, 0.7), 2.0
		)
	# Costras de sal y grietas.
	for polygon in _salt_top:
		var pts := PackedVector2Array()
		for pt in polygon:
			pts.append(_p(pt))
		draw_colored_polygon(pts, Color(0.78, 0.77, 0.7, 0.85))
	for polygon in _salt_front:
		var pts2 := PackedVector2Array()
		for pt in polygon:
			pts2.append(_p(pt))
		draw_colored_polygon(pts2, Color(0.68, 0.67, 0.6, 0.5))
	for line in _cracks:
		var pts3 := PackedVector2Array()
		for pt in line:
			pts3.append(_p(pt))
		draw_polyline(pts3, Color(0.12, 0.12, 0.12, 0.8), 1.5)
	# Destellos de nacar.
	for polygon in _glints:
		var pts4 := PackedVector2Array()
		for pt in polygon:
			pts4.append(_p(pt))
		draw_colored_polygon(pts4, Color(0.5, 0.88, 0.82, 0.9))
	# Arista superior iluminada y junta frontal superior.
	draw_polyline(
		_poly([Vector2(-hl - 3.0, top_v), Vector2(hl - 3.0, top_v)]),
		Color(0.85, 0.83, 0.74, 0.75), 2.0
	)
	draw_polyline(
		_poly([Vector2(-hl, -hw), Vector2(hl, -hw)]),
		Color(0.14, 0.15, 0.14, 0.8), 2.0
	)


func _draw_texture_visual() -> void:
	## Pinta la pieza generada con la base sobre el borde cercano de la
	## huella y el resto como altura decorativa (docs/22 §6). En espacio
	## (u,v) vía draw_set_transform: rot -90° para muros verticales.
	var length := _long()
	var width := _short()
	var hl := length * 0.5
	var hw := width * 0.5
	# Sombra proyectada suave (como en la version procedural).
	draw_colored_polygon(
		_poly([
			Vector2(-hl + 4.0, -hw + 3.0), Vector2(hl + 4.0, -hw + 3.0),
			Vector2(hl + 11.0, hw + 9.0), Vector2(-hl + 11.0, hw + 9.0),
		]),
		Color(0.05, 0.05, 0.05, 0.3)
	)
	# Zocalo de apoyo (docs/23 ENV-01): banda OSCURA pegada a la base
	# de la huella para que el muro se asiente sobre el suelo y no
	# parezca pegado/fotografiado. Solo dibujo; la huella no cambia.
	draw_colored_polygon(
		_poly([
			Vector2(-hl - 2.0, hw - 4.0), Vector2(hl + 2.0, hw - 4.0),
			Vector2(hl + 6.0, hw + 9.0), Vector2(-hl - 6.0, hw + 9.0),
		]),
		Color(0.03, 0.05, 0.05, 0.32)
	)
	var rot := 0.0
	if not _is_horizontal():
		rot = PI * 0.5 if flip_visual_rotation else -PI * 0.5
	var draw_scale := Vector2(-1, 1) if flip_visual_h else Vector2.ONE
	draw_set_transform(footprint.get_center(), rot, draw_scale)
	if tile_visual:
		# Modulos al aspecto NATURAL de la textura (ancho = altura x
		# aspecto): nunca se deforma la pieza; el ultimo modulo se
		# recorta por region si no cabe entero (docs/23 ENV-01). Si hay
		# textura alterna, A/B se suceden para romper la repeticion.
		var u := -hl
		var tile_index := 0
		while u < hl - 0.5:
			var tex := _visual_texture
			if tile_index % 2 == 1 and _visual_texture_alt != null:
				tex = _visual_texture_alt
			var tex_size := tex.get_size()
			var aspect := tex_size.x / maxf(tex_size.y, 1.0)
			var tile_w := visual_height * aspect
			if tile_w < 4.0:
				tile_w = maxf(visual_height, 4.0)
			var remain := hl - u
			var dest_w := minf(tile_w, remain)
			var src_w := tex_size.x * clampf(dest_w / tile_w, 0.0, 1.0)
			draw_texture_rect_region(
				tex,
				Rect2(u, hw - visual_height, dest_w + 1.5, visual_height),
				Rect2(0, 0, src_w, tex_size.y),
				Color.WHITE
			)
			u += tile_w
			tile_index += 1
	else:
		draw_texture_rect(
			_visual_texture,
			Rect2(-visual_width * 0.5, hw - visual_height,
				visual_width, visual_height),
			false
		)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
