extends Node2D
## MAP-02B (docs/27): Las Salinas de Lumbre Rebuilt.
## Geografia diseñada como silueta costera (no rectangulos):
## muelle occidental -> avenida este -> explanada -> precinto del
## santuario, con ensenada inundada al este y orilla de acantilado
## al oeste. Suelo por zonas con material unico dominante (kit
## Small, familia fria de docs/25 §6); sin patrones como pavimento
## generico (solo foco ritual 2x2) y sin mezcla de escalas/estilos.
## Los actores y obstaculos viven en Actors para el y-sort.

const COLS := 26
const ROWS := 17
const GRID_ORIGIN := Vector2(-448.0, -640.0)
const SPAWN_CELL := Vector2i(6, 13)

# Silueta jugable validada por BFS (docs/27 §3):
# '.' vacio/mar, '#' explanada, ':' sendero/avenida, 'S' precinto,
# 'p' muelle, 'w' orilla humeda, '~' inundado somero transitable.
const MAP_ROWS: Array[String] = [
	"...................##.....",
	"..................SSS###..",
	".................SSSSSS....",
	"................SSSSSSS...",
	"..........#####:::SSSS....",
	".wwww....#####:###SSS~~~..",
	".wwww...#####:#####.~~~~~.",
	".wwwwwww####:######~~~~~~~",
	".wwwwwww###:#######~~~~~~~",
	".wwww..###:########~~~~~~~",
	"......ppp:#########.~~~~~.",
	"....pppp:pp#######...~~~..",
	"...pppp:pppp#####.........",
	"...ppp:ppppp..............",
	"...ppppppppp..............",
	"....ppppppp...............",
	"......ppp.................",
]

# Celdas ocupadas por la masa del santuario (suelo dibujado, no
# transitable: su huella es el colisionador del heroe generado).
const HERO_BLOCKED: Array[Vector2i] = [
	Vector2i(19, 0), Vector2i(20, 0),
	Vector2i(18, 1), Vector2i(19, 1), Vector2i(20, 1), Vector2i(21, 1),
	Vector2i(18, 2), Vector2i(19, 2), Vector2i(20, 2), Vector2i(21, 2),
]
# Foco ritual: unico uso de tile de patron (2x2) en toda la zona.
const PATTERN_CELLS := {
	Vector2i(18, 3): 13, Vector2i(19, 3): 13,
	Vector2i(18, 4): 13, Vector2i(19, 4): 13,
}
# Desgaste localizado junto a ruinas/clusters (misma familia fria).
const WEAR_CELLS: Array[Vector2i] = [
	Vector2i(14, 9), Vector2i(15, 8), Vector2i(15, 10),
	Vector2i(11, 7), Vector2i(12, 8), Vector2i(17, 3),
]

const FLOOR_STONE: Texture2D = preload(
	"res://assets/iso/sheets/floor_stone_02.png")
const FLOOR_STONES: Texture2D = preload(
	"res://assets/iso/sheets/floor_stones_01.png")
const FLOOR_PATTERN: Texture2D = preload(
	"res://assets/iso/sheets/floor_pattern_01.png")
const WALL_THICK: Texture2D = preload(
	"res://assets/iso/sheets/wall_thick_stone_se.png")
const WALL_SIDE_NE: Texture2D = preload(
	"res://assets/iso/sheets/wall_thick_side_ne.png")
const WALL_SIDE_NW: Texture2D = preload(
	"res://assets/iso/sheets/wall_thick_side_nw.png")
const PILLARS: Texture2D = preload(
	"res://assets/iso/sheets/corner_stone_se.png")
const RITUAL_CIRCLE: Texture2D = preload(
	"res://assets/art/vfx/ritual_circle.png")
const CRATE_WOOD_A: Texture2D = preload(
	"res://assets/iso/props/crate_wood_a.png")
const CRATE_WOOD_B: Texture2D = preload(
	"res://assets/iso/props/crate_wood_b.png")
const CRATE_METAL_A: Texture2D = preload(
	"res://assets/iso/props/crate_metal_a.png")
const GLOW_TEX: Texture2D = preload(
	"res://assets/art/map02b/glow_warm.png")

const WALL_OFFSET := Vector2(-71.0, -67.0)
const PILLAR_OFFSET := Vector2(-39.0, -83.0)
const SKIRT_DEPTH := 22.0

var _actors: Node2D
var _bounds: MapBoundsCollider
var _cells: Array[Vector2i] = []
var _boundary_edges: Array[PackedVector2Array] = []
var _skirt_edges: Array[PackedVector2Array] = []
var _map_center := Vector2.ZERO
var _time := 0.0
var _redraw_clock := 0.0
var _glows: Array[Sprite2D] = []


static func cell_north(c: int, r: int) -> Vector2:
	return GRID_ORIGIN + Vector2(float(c - r) * 64.0, float(c + r) * 32.0)


static func cell_center(c: int, r: int) -> Vector2:
	return cell_north(c, r) + Vector2(0.0, 32.0)


static func cell_west(c: int, r: int) -> Vector2:
	return cell_north(c, r) + Vector2(-64.0, 0.0)


static func cell_char(c: int, r: int) -> String:
	if c < 0 or r < 0 or c >= COLS or r >= ROWS:
		return "."
	return MAP_ROWS[r].substr(c, 1)


static func is_walkable_cell(c: int, r: int) -> bool:
	if cell_char(c, r) == ".":
		return false
	return not HERO_BLOCKED.has(Vector2i(c, r))


static func get_walkable_cell_count() -> int:
	var count := 0
	for r in range(ROWS):
		for c in range(COLS):
			if is_walkable_cell(c, r):
				count += 1
	return count


static func is_layout_connected() -> bool:
	if not is_walkable_cell(SPAWN_CELL.x, SPAWN_CELL.y):
		return false
	var directions: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var visited: Dictionary = {SPAWN_CELL: true}
	var queue: Array[Vector2i] = [SPAWN_CELL]
	var head := 0
	while head < queue.size():
		var current: Vector2i = queue[head]
		head += 1
		for direction in directions:
			var next := current + direction
			if visited.has(next) or not is_walkable_cell(next.x, next.y):
				continue
			visited[next] = true
			queue.append(next)
	return visited.size() == get_walkable_cell_count()


func _ready() -> void:
	add_to_group("map_builders")
	_actors = get_parent().get_node("Actors") as Node2D
	_collect_cells()
	_bounds = MapBoundsCollider.new()
	_bounds.name = "CoastBoundary"
	add_child(_bounds)
	for edge in _boundary_edges:
		_bounds.add_segment(edge[0], edge[1], 18.0)
	_build_architecture()
	_build_landmarks()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_redraw_clock += delta
	for i in range(_glows.size()):
		var glow := _glows[i]
		glow.modulate.a = 0.5 + 0.18 * sin(_time * 1.7 + float(i) * 2.1)
	if _redraw_clock >= 0.12:
		_redraw_clock = 0.0
		queue_redraw()


func _collect_cells() -> void:
	_cells.clear()
	for r in range(ROWS):
		for c in range(COLS):
			if cell_char(c, r) != ".":
				_cells.append(Vector2i(c, r))
	_map_center = Vector2.ZERO
	for cell in _cells:
		_map_center += cell_center(cell.x, cell.y)
	if not _cells.is_empty():
		_map_center /= float(_cells.size())
	_boundary_edges.clear()
	_skirt_edges.clear()
	for cell in _cells:
		var p := cell_north(cell.x, cell.y)
		var edges: Array = []
		if cell_char(cell.x + 1, cell.y) == ".":
			edges.append(PackedVector2Array([p + Vector2(64, 32), p + Vector2(0, 64)]))
		if cell_char(cell.x - 1, cell.y) == ".":
			edges.append(PackedVector2Array([p, p + Vector2(-64, 32)]))
		if cell_char(cell.x, cell.y + 1) == ".":
			edges.append(PackedVector2Array([p + Vector2(-64, 32), p + Vector2(0, 64)]))
		if cell_char(cell.x, cell.y - 1) == ".":
			edges.append(PackedVector2Array([p, p + Vector2(64, 32)]))
		for edge in edges:
			_skirt_edges.append(edge)
			_boundary_edges.append(edge)
	_boundary_edges = _merge_boundary_edges(_boundary_edges)


func _merge_boundary_edges(
		edges: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	## Agrupa segmentos colineales y contiguos (misma silueta fisica
	## con menos CollisionShape2D); tecnica heredada de MAP-02A.
	var groups: Dictionary = {}
	for edge in edges:
		if edge.size() < 2:
			continue
		var a: Vector2 = edge[0]
		var b: Vector2 = edge[1]
		var direction := (b - a).normalized()
		if direction.x < -0.001 or (
				absf(direction.x) <= 0.001 and direction.y < 0.0):
			var swap := a
			a = b
			b = swap
			direction = -direction
		var normal := Vector2(-direction.y, direction.x)
		var offset := normal.dot(a)
		var key := "%d|%d|%d" % [
			roundi(direction.x * 1000.0),
			roundi(direction.y * 1000.0),
			roundi(offset * 1000.0)]
		var bucket: Dictionary = groups.get(key, {
			"direction": direction, "normal": normal,
			"offset": offset, "intervals": []})
		var intervals: Array = bucket["intervals"]
		var t_a := direction.dot(a)
		var t_b := direction.dot(b)
		intervals.append(Vector2(minf(t_a, t_b), maxf(t_a, t_b)))
		bucket["intervals"] = intervals
		groups[key] = bucket
	var merged: Array[PackedVector2Array] = []
	for key in groups:
		var bucket: Dictionary = groups[key]
		var direction: Vector2 = bucket["direction"]
		var normal: Vector2 = bucket["normal"]
		var offset: float = bucket["offset"]
		var intervals: Array = bucket["intervals"]
		intervals.sort_custom(func(left: Vector2, right: Vector2) -> bool:
			return left.x < right.x)
		var run_start := 0.0
		var run_end := 0.0
		var has_run := false
		for interval in intervals:
			var current: Vector2 = interval
			if not has_run:
				run_start = current.x
				run_end = current.y
				has_run = true
			elif current.x <= run_end + 1.0:
				run_end = maxf(run_end, current.y)
			else:
				merged.append(PackedVector2Array([
					direction * run_start + normal * offset,
					direction * run_end + normal * offset]))
				run_start = current.x
				run_end = current.y
		if has_run:
			merged.append(PackedVector2Array([
				direction * run_start + normal * offset,
				direction * run_end + normal * offset]))
	return merged


func _floor_pick(cell: Vector2i) -> Array:
	## [hoja, indice] por zona; variaciones por clusters/reglas de
	## vecindad, nunca damero ni azar por celda.
	var ch := cell_char(cell.x, cell.y)
	if PATTERN_CELLS.has(cell):
		return [FLOOR_PATTERN, int(PATTERN_CELLS[cell])]
	if WEAR_CELLS.has(cell):
		return [FLOOR_STONE, 13]
	match ch:
		"p":
			return [FLOOR_STONES, 10]
		":":
			return [FLOOR_STONE, 1]
		"w":
			# Orilla: verdin (4) solo en la linea de agua (vecino vacio).
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if cell_char(cell.x + d.x, cell.y + d.y) == ".":
					return [FLOOR_STONE, 4]
			return [FLOOR_STONE, 3]
		"~":
			# Inundado: oscuro (5) fuera; (3) al tocar la explanada.
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nch := cell_char(cell.x + d.x, cell.y + d.y)
				if nch == "#" or nch == ":":
					return [FLOOR_STONE, 3]
			return [FLOOR_STONE, 5]
		_:
			return [FLOOR_STONE, 0]


func _outward_normal(a: Vector2, b: Vector2) -> Vector2:
	var dir := (b - a).normalized()
	var n := Vector2(-dir.y, dir.x)
	if n.dot(_map_center - (a + b) * 0.5) > 0.0:
		n = -n
	return n


func _draw() -> void:
	for cell in _cells:
		var pick := _floor_pick(cell)
		var sheet: Texture2D = pick[0]
		var index: int = int(pick[1])
		var column := index % 3
		var row := int(floor(float(index) / 3.0))
		var region := Rect2(float(column * 128), float(row * 64), 128.0, 64.0)
		var tile_center := cell_center(cell.x, cell.y)
		draw_texture_rect_region(sheet,
			Rect2(tile_center - Vector2(64, 32), Vector2(128, 64)), region)
	# Anillo ritual tenue sobre el foco de patron del precinto.
	var ring_center := cell_center(18, 3) + Vector2(64.0, 44.0)
	draw_texture_rect(RITUAL_CIRCLE,
		Rect2(ring_center - Vector2(110.0, 63.0), Vector2(220.0, 126.0)),
		false, Color(0.55, 0.88, 0.84, 0.34))
	# Falda visible del borde: misma arista que la colision del
	# perimetro; dos facetas + linea de cresta clara.
	for edge in _skirt_edges:
		var a: Vector2 = edge[0]
		var b: Vector2 = edge[1]
		var n := _outward_normal(a, b)
		var off := n * SKIRT_DEPTH
		draw_colored_polygon(PackedVector2Array([a, b, b + off, a + off]),
			Color(0.055, 0.10, 0.13, 0.98))
		draw_line(a + off * 0.45, b + off * 0.45,
			Color(0.10, 0.17, 0.20, 0.9), 2.0, true)
		draw_line(a, b, Color(0.32, 0.46, 0.50, 0.9), 3.0, true)
	# Espuma animada en la base de los bordes frontales (mar).
	for ei in range(_skirt_edges.size()):
		var edge: PackedVector2Array = _skirt_edges[ei]
		var a: Vector2 = edge[0]
		var b: Vector2 = edge[1]
		var n := _outward_normal(a, b)
		if n.y < 0.25:
			continue
		var base := n * (SKIRT_DEPTH + 4.0)
		var length := a.distance_to(b)
		var steps := int(length / 24.0)
		for s in range(steps + 1):
			var t := float(s) / maxf(float(steps), 1.0)
			var p := a.lerp(b, t) + base
			var wob := sin(_time * 0.7 + float(ei) * 1.31 + t * 9.0) * 2.5
			p += n * wob
			var rad := 7.0 + 4.0 * (0.5 + 0.5 * sin(float(ei * 7 + s * 13) * 2.39))
			var alpha := 0.16 + 0.10 * (0.5 + 0.5 * sin(_time * 0.9 + float(ei) + t * 7.0))
			var pts := PackedVector2Array()
			for k in range(10):
				var ang := TAU * float(k) / 10.0
				pts.append(p + Vector2(cos(ang) * rad, sin(ang) * rad * 0.38))
			draw_colored_polygon(pts, Color(0.85, 0.94, 0.96, alpha))


func _atlas_sprite(sheet: Texture2D, tile_index: int, columns: int,
		region_size: Vector2i, node_name: String, position: Vector2,
		sprite_offset: Vector2 = Vector2.ZERO) -> Sprite2D:
	var column := tile_index % columns
	var row := int(floor(float(tile_index) / float(columns)))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(float(column * region_size.x),
		float(row * region_size.y),
		float(region_size.x), float(region_size.y))
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = atlas
	sprite.position = position
	sprite.offset = sprite_offset
	_actors.add_child(sprite)
	return sprite


func _add_wall_ne(c: int, r: int) -> void:
	_atlas_sprite(WALL_SIDE_NE, 0, 3, Vector2i(144, 100),
		"Wall_NE_%d_%d" % [c, r], cell_north(c, r), WALL_OFFSET)
	_bounds.add_segment(cell_north(c, r), cell_north(c + 1, r), 16.0)


func _add_wall_nw(c: int, r: int) -> void:
	_atlas_sprite(WALL_SIDE_NW, 0, 3, Vector2i(144, 100),
		"Wall_NW_%d_%d" % [c, r], cell_north(c, r), WALL_OFFSET)
	_bounds.add_segment(cell_north(c, r), cell_north(c, r + 1), 16.0)


func _add_pillar(c: int, r: int, suffix: String) -> void:
	_atlas_sprite(PILLARS, 0, 6, Vector2i(80, 100),
		"Pillar_" + suffix, cell_north(c, r), PILLAR_OFFSET)


func _build_architecture() -> void:
	# Santuario: esquina concava + retornos que abrazan al heroe
	# sin competir con su silueta (mismo material, indice 0).
	_atlas_sprite(WALL_THICK, 0, 3, Vector2i(144, 100),
		"Sanctum_Back_Corner", cell_north(17, 2), WALL_OFFSET)
	for c in range(18, 22):
		_add_wall_ne(c, 2)
	for r in range(3, 5):
		_add_wall_nw(17, r)
	# Ruina norte de la explanada: tramo corto con pilares terminales.
	for c in range(11, 13):
		_add_wall_ne(c, 4)
	_add_pillar(10, 4, "Plaza_West")
	_add_pillar(13, 4, "Plaza_East")
	# Braseros rituales: pilar corto + destello calido animado.
	for cell in [Vector2i(18, 4), Vector2i(21, 4)]:
		_add_pillar(cell.x, cell.y, "Brazier_%d" % cell.x)
		var glow := Sprite2D.new()
		glow.name = "BrazierGlow_%d" % cell.x
		glow.texture = GLOW_TEX
		glow.scale = Vector2(0.62, 0.62)
		glow.position = cell_north(cell.x, cell.y) + Vector2(0.0, -92.0)
		glow.modulate = Color(1.0, 1.0, 1.0, 0.55)
		_actors.add_child(glow)
		_glows.append(glow)


func _footprint_body(body_name: String, points: Array[Vector2]) -> void:
	## Huella como lazo de segmentos MapBoundsCollider: colision y
	## dibujo de depuracion (F3) salen de la misma geometria.
	var body := MapBoundsCollider.new()
	body.name = body_name
	for i in range(points.size()):
		body.add_segment(points[i], points[(i + 1) % points.size()], 14.0)
	_actors.add_child(body)


func _diamond_points(center: Vector2, half_w: float, half_h: float) -> Array[Vector2]:
	return [
		center + Vector2(0, -half_h), center + Vector2(half_w, 0),
		center + Vector2(0, half_h * 1.15), center + Vector2(-half_w, 0)]


func _add_hero(node_name: String, texture_path: String,
		anchor_world: Vector2, display_height: float,
		anchor_px: Vector2, flip: bool = false) -> void:
	## PropSprite con compensacion de ancla: el punto de apoyo
	## medido (catalogo MAP-02B) cae exactamente en anchor_world.
	var prop := PropSprite.new()
	prop.name = node_name
	prop.texture_path = texture_path
	prop.display_height = display_height
	prop.flip = flip
	var tex := load(texture_path) as Texture2D
	if tex != null:
		var size := tex.get_size()
		var s := display_height / maxf(size.y, 1.0)
		var local_anchor := anchor_px - Vector2(size.x * 0.5, size.y)
		prop.position = anchor_world - local_anchor * s
	else:
		prop.position = anchor_world
	_actors.add_child(prop)


func _crate(tex: Texture2D, c: int, r: int, node_name: String) -> void:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.position = cell_center(c, r) + Vector2(0.0, 18.0)
	sp.offset = Vector2(-31.0, -63.0)
	sp.name = node_name
	_actors.add_child(sp)
	var origin := cell_west(c, r)
	var pts: Array[Vector2] = [
		origin + Vector2(0.18 * 128.0, 0.55 * 64.0),
		origin + Vector2(0.82 * 128.0, 0.55 * 64.0),
		origin + Vector2(0.65 * 128.0, 0.85 * 64.0),
		origin + Vector2(0.35 * 128.0, 0.85 * 64.0)]
	_footprint_body(node_name + "_body", pts)


func _build_landmarks() -> void:
	# Santuario de la campana: heroe monumental al este, mirando al
	# oeste (hacia el jugador). Huella pentagonal en su base.
	_add_hero("SanctuaryBell", "res://assets/art/map02b/sanctuary_bell.png",
		cell_center(19, 2) + Vector2(0.0, 12.0), 560.0, Vector2(412, 1084))
	_footprint_body("Sanctuary_Footprint", [
		cell_north(18, 1),
		cell_north(21, 1) + Vector2(64, 32),
		cell_north(21, 2) + Vector2(0, 64),
		cell_north(18, 2) + Vector2(0, 64),
		cell_west(18, 2)])
	# Arco derruido sobre la avenida (decorativo transitable: el
	# paso central queda visualmente abierto).
	_add_hero("ArchGate", "res://assets/art/map02b/arch_gate.png",
		cell_center(12, 7), 300.0, Vector2(360, 579))
	# Pecio tras la orilla oeste (fondo local, sin huella: queda
	# fuera del area transitable, sobre el mar).
	_add_hero("Shipwreck", "res://assets/art/map02b/shipwreck.png",
		cell_north(2, 12) + Vector2(0.0, 40.0), 400.0, Vector2(131, 609))
	# Escombros del muelle con huella.
	_add_hero("PierDebris", "res://assets/art/map02b/pier_debris.png",
		cell_center(4, 12), 210.0, Vector2(322, 441))
	_footprint_body("PierDebris_body",
		_diamond_points(cell_center(4, 12) + Vector2(0, 8), 34.0, 17.0))
	# Clusters de sal: focales de borde, nunca en medio del combate.
	_add_hero("SaltCluster_Plaza", "res://assets/art/map02b/salt_cluster.png",
		cell_center(15, 9), 170.0, Vector2(201, 390))
	_footprint_body("SaltCluster_Plaza_body",
		_diamond_points(cell_center(15, 9) + Vector2(0, 6), 30.0, 15.0))
	_add_hero("SaltCluster_Shore", "res://assets/art/map02b/salt_cluster.png",
		cell_center(3, 7), 150.0, Vector2(201, 390), true)
	_footprint_body("SaltCluster_Shore_body",
		_diamond_points(cell_center(3, 7) + Vector2(0, 6), 26.0, 13.0))
	_add_hero("SaltCluster_Inlet", "res://assets/art/map02b/salt_cluster.png",
		cell_center(20, 7), 160.0, Vector2(201, 390))
	_footprint_body("SaltCluster_Inlet_body",
		_diamond_points(cell_center(20, 7) + Vector2(0, 6), 28.0, 14.0))
	# Cajas del kit en el muelle (mismo lenguaje que MAP-01).
	_crate(CRATE_WOOD_A, 4, 13, "CrateWoodA")
	_crate(CRATE_WOOD_B, 5, 12, "CrateWoodB")
	_crate(CRATE_METAL_A, 3, 12, "CrateMetalA")
