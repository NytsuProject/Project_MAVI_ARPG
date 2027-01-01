extends Node2D
## MAP-02A: zona manual de referencia Las Salinas de Lumbre.
## La retícula controla el suelo y la conectividad. Los actores y
## obstáculos viven en Actors para conservar el y-sort del proyecto.

const COLS := 27
const ROWS := 20
const GRID_ORIGIN := Vector2(-192.0, -640.0)
const WALKABLE_REGIONS: Array[Rect2i] = [
	Rect2i(2, 11, 8, 7),   # muelle occidental
	Rect2i(3, 14, 8, 6),   # acceso costero
	Rect2i(7, 8, 13, 10),  # patio principal
	Rect2i(10, 2, 11, 8),  # santuario
	Rect2i(18, 9, 8, 7),   # terraza oriental
]

const FLOOR_STONE: Texture2D = preload("res://assets/iso/sheets/floor_stone_02.png")
const FLOOR_STONES: Texture2D = preload("res://assets/iso/sheets/floor_stones_01.png")
const FLOOR_PATTERN: Texture2D = preload("res://assets/iso/sheets/floor_pattern_01.png")
const WALL_THICK: Texture2D = preload("res://assets/iso/sheets/wall_thick_stone_se.png")
const WALL_SIDE_NE: Texture2D = preload("res://assets/iso/sheets/wall_thick_side_ne.png")
const WALL_SIDE_NW: Texture2D = preload("res://assets/iso/sheets/wall_thick_side_nw.png")
const WALL_WINDOW: Texture2D = preload("res://assets/iso/sheets/wall_thick_winb_se.png")
const PILLARS: Texture2D = preload("res://assets/iso/sheets/corner_stone_se.png")
const STAIRS: Texture2D = preload("res://assets/iso/sheets/stairs_stone_a.png")
const COPINGS: Texture2D = preload("res://assets/iso/sheets/copings_stone_1.png")
const RITUAL_CIRCLE: Texture2D = preload("res://assets/art/vfx/ritual_circle.png")

const WALL_OFFSET := Vector2(-71.0, -67.0)
const PILLAR_OFFSET := Vector2(-39.0, -83.0)

var _actors: Node2D
var _bounds: MapBoundsCollider
var _cells: Array[Vector2i] = []
var _boundary_edges: Array[PackedVector2Array] = []

static func cell_north(c: int, r: int) -> Vector2:
	return GRID_ORIGIN + Vector2(float(c - r) * 64.0, float(c + r) * 32.0)

static func cell_center(c: int, r: int) -> Vector2:
	return cell_north(c, r) + Vector2(0.0, 32.0)

static func cell_west(c: int, r: int) -> Vector2:
	return cell_north(c, r) + Vector2(-64.0, 0.0)

static func is_walkable_cell(c: int, r: int) -> bool:
	var cell := Vector2i(c, r)
	for region in WALKABLE_REGIONS:
		if region.has_point(cell):
			return true
	return false

static func get_walkable_cell_count() -> int:
	var count := 0
	for r in range(ROWS):
		for c in range(COLS):
			if is_walkable_cell(c, r):
				count += 1
	return count

static func is_layout_connected() -> bool:
	var start := Vector2i(5, 16)
	if not is_walkable_cell(start.x, start.y):
		return false
	var directions: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0),
		Vector2i(0, 1), Vector2i(0, -1)
	]
	var visited: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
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
	_build_outer_boundary()
	_build_architecture()
	_build_landmarks()
	queue_redraw()

func _collect_cells() -> void:
	_cells.clear()
	for r in range(ROWS):
		for c in range(COLS):
			if is_walkable_cell(c, r):
				_cells.append(Vector2i(c, r))
	_boundary_edges.clear()
	for cell in _cells:
		var p := cell_north(cell.x, cell.y)
		if not is_walkable_cell(cell.x + 1, cell.y):
			_add_boundary_edge(p + Vector2(64, 32), p + Vector2(0, 64))
		if not is_walkable_cell(cell.x - 1, cell.y):
			_add_boundary_edge(p, p + Vector2(-64, 32))
		if not is_walkable_cell(cell.x, cell.y + 1):
			_add_boundary_edge(p + Vector2(-64, 32), p + Vector2(0, 64))
		if not is_walkable_cell(cell.x, cell.y - 1):
			_add_boundary_edge(p, p + Vector2(64, 32))
	_boundary_edges = _merge_boundary_edges(_boundary_edges)

func _add_boundary_edge(a: Vector2, b: Vector2) -> void:
	_boundary_edges.append(PackedVector2Array([a, b]))


func _merge_boundary_edges(
		edges: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	## Agrupa segmentos colineales y contiguos: conserva exactamente la
	## silueta física/visual con muchas menos CollisionShape2D.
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
			roundi(offset * 1000.0)
		]
		var bucket: Dictionary = groups.get(key, {
			"direction": direction,
			"normal": normal,
			"offset": offset,
			"intervals": []
		})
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
		intervals.sort_custom(
			func(left: Vector2, right: Vector2) -> bool:
				return left.x < right.x
		)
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
					direction * run_end + normal * offset
				]))
				run_start = current.x
				run_end = current.y
		if has_run:
			merged.append(PackedVector2Array([
				direction * run_start + normal * offset,
				direction * run_end + normal * offset
			]))
	return merged

func _build_outer_boundary() -> void:
	for edge in _boundary_edges:
		_bounds.add_segment(edge[0], edge[1], 18.0)

func _floor_selection(cell: Vector2i) -> Dictionary:
	var c := cell.x
	var r := cell.y
	# Motivos rituales: pequeños grupos focales, no pavimento aleatorio.
	if cell == Vector2i(15, 4):
		return {"sheet": FLOOR_PATTERN, "index": 15}
	if cell == Vector2i(15, 5):
		return {"sheet": FLOOR_PATTERN, "index": 6}
	if cell == Vector2i(16, 4):
		return {"sheet": FLOOR_PATTERN, "index": 3}
	if cell == Vector2i(16, 5):
		return {"sheet": FLOOR_PATTERN, "index": 0}
	# Camino exterior de adoquín, limitado al acceso.
	if c <= 5 and r >= 14:
		return {"sheet": FLOOR_STONES, "index": 2}
	if c <= 4 and r >= 11 and r <= 13:
		return {"sheet": FLOOR_STONES, "index": 5}
	# Zonas de humedad y desgaste agrupadas alrededor de ruinas.
	if c >= 17 and c <= 19 and r >= 12 and r <= 14:
		return {"sheet": FLOOR_STONE, "index": 4}
	if c >= 11 and c <= 13 and r >= 3 and r <= 6:
		return {"sheet": FLOOR_STONE, "index": 2}
	# Sendero de losas que conduce hacia el patio y el santuario.
	if c >= 8 and c <= 16 and r >= 11 and r <= 13:
		return {"sheet": FLOOR_STONE, "index": 3}
	return {"sheet": FLOOR_STONE, "index": 0}

func _draw() -> void:
	for cell in _cells:
		var selection := _floor_selection(cell)
		var sheet: Texture2D = selection["sheet"]
		var index: int = selection["index"]
		var column := index % 3
		var row := int(floor(float(index) / 3.0))
		var region := Rect2(float(column * 128), float(row * 64), 128.0, 64.0)
		var tile_center := cell_center(cell.x, cell.y)
		var destination := Rect2(tile_center - Vector2(64, 32), Vector2(128, 64))
		draw_texture_rect_region(sheet, destination, region)
	# Anillo ritual pintado sobre el suelo, detrás del altar.
	var ring_center := cell_center(15, 4) + Vector2(0.0, 28.0)
	draw_texture_rect(RITUAL_CIRCLE,
		Rect2(ring_center - Vector2(94.0, 54.0), Vector2(188.0, 108.0)),
		false, Color(0.55, 0.9, 0.86, 0.48))
	# Cara lateral del acantilado costero: profundidad visible sobre la
	# misma arista cuyos segmentos alimentan la colisión.
	var map_center := Vector2.ZERO
	for cell in _cells:
		map_center += cell_center(cell.x, cell.y)
	if not _cells.is_empty():
		map_center /= float(_cells.size())
	for edge in _boundary_edges:
		var a: Vector2 = edge[0]
		var b: Vector2 = edge[1]
		var direction := (b - a).normalized()
		var normal := Vector2(-direction.y, direction.x)
		if normal.dot(map_center - (a + b) * 0.5) > 0.0:
			normal = -normal
		var side_offset := normal * 26.0
		draw_colored_polygon(PackedVector2Array([
			a, b, b + side_offset, a + side_offset
		]), Color(0.025, 0.075, 0.085, 0.98))
		draw_line(a, b, Color(0.08, 0.22, 0.22, 0.98), 4.0, true)
		draw_line(a + side_offset, b + side_offset,
			Color(0.5, 0.74, 0.7, 0.62), 2.0, true)

func _atlas_sprite(sheet: Texture2D, tile_index: int, columns: int,
		region_size: Vector2i, node_name: String, position: Vector2,
		sprite_offset: Vector2 = Vector2.ZERO,
		centered: bool = true) -> Sprite2D:
	var column := tile_index % columns
	var row := int(floor(float(tile_index) / float(columns)))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(float(column * region_size.x), float(row * region_size.y),
		float(region_size.x), float(region_size.y))
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = atlas
	sprite.centered = centered
	sprite.position = position
	sprite.offset = sprite_offset
	_actors.add_child(sprite)
	return sprite

func _add_wall_ne(c: int, r: int, sheet: Texture2D) -> void:
	_atlas_sprite(sheet, 0, 3, Vector2i(144, 100),
		"Wall_NE_%d_%d" % [c, r], cell_north(c, r), WALL_OFFSET)
	_bounds.add_segment(cell_north(c, r), cell_north(c + 1, r), 16.0)

func _add_wall_nw(c: int, r: int) -> void:
	_atlas_sprite(WALL_SIDE_NW, 0, 3, Vector2i(144, 100),
		"Wall_NW_%d_%d" % [c, r], cell_north(c, r), WALL_OFFSET)
	_bounds.add_segment(cell_north(c, r), cell_north(c, r + 1), 16.0)

func _add_pillar(c: int, r: int, suffix: String) -> void:
	_atlas_sprite(PILLARS, 0, 6, Vector2i(80, 100),
		"Pillar_" + suffix, cell_north(c, r), PILLAR_OFFSET)

func _add_stairs(c: int, r: int) -> void:
	# Transición visual y recorrible: el movimiento actual sigue siendo planar.
	_atlas_sprite(STAIRS, 0, 6, Vector2i(128, 128),
		"Stair_Stone_A", cell_center(c, r), Vector2(-64, -118), false)

func _add_coping(c: int, r: int) -> void:
	_atlas_sprite(COPINGS, 0, 6, Vector2i(128, 128),
		"Coping_Sanctum", cell_center(c, r), Vector2(-64, -116), false)

func _build_architecture() -> void:
	# Santuario: muro posterior y retornos que enmarcan sin cerrar el acceso.
	_atlas_sprite(WALL_THICK, 0, 3, Vector2i(144, 100),
		"Sanctum_Back_Corner", cell_north(10, 3), WALL_OFFSET)
	for c in range(11, 20):
		if c == 15:
			_add_wall_ne(c, 3, WALL_WINDOW)
		else:
			_add_wall_ne(c, 3, WALL_SIDE_NE)
	for r in range(4, 9):
		_add_wall_nw(10, r)
	# Patio principal: dos alas separadas por un paso amplio central.
	for c in range(8, 12):
		_add_wall_ne(c, 9, WALL_SIDE_NE)
	for c in range(17, 20):
		_add_wall_ne(c, 9, WALL_SIDE_NE)
	for r in range(10, 14):
		_add_wall_nw(7, r)
	_add_pillar(20, 3, "Sanctum_East")
	_add_pillar(10, 9, "Sanctum_West")
	_add_pillar(19, 9, "Patio_East")
	_add_coping(10, 3)
	_add_stairs(18, 12)

func _add_prop(node_name: String, texture_path: String, cell: Vector2i,
		display_height: float, flip: bool = false) -> void:
	var prop := PropSprite.new()
	prop.name = node_name
	prop.texture_path = texture_path
	prop.display_height = display_height
	prop.flip = flip
	prop.position = cell_center(cell.x, cell.y)
	_actors.add_child(prop)

func _add_visual_obstacle(node_name: String, texture_path: String,
		cell: Vector2i, footprint_size: Vector2, visual_size: Vector2) -> void:
	var obstacle := VisualObstacle.new()
	obstacle.name = node_name
	obstacle.position = cell_center(cell.x, cell.y)
	obstacle.footprint = Rect2(-footprint_size * 0.5, footprint_size)
	obstacle.seed_value = abs(cell.x * 701 + cell.y * 1193)
	obstacle.visual_texture_path = texture_path
	obstacle.visual_width = visual_size.x
	obstacle.visual_height = visual_size.y
	obstacle.wall_height = 22.0
	_actors.add_child(obstacle)

func _build_landmarks() -> void:
	_add_visual_obstacle("Sanctum_Altar",
		"res://assets/art/environment/architecture/altar.png",
		Vector2i(15, 4), Vector2(88, 72), Vector2(224, 224))
	_add_visual_obstacle("Collapsed_Column",
		"res://assets/art/environment/architecture/column_broken.png",
		Vector2i(7, 11), Vector2(58, 46), Vector2(154, 154))
	_add_visual_obstacle("Memory_Monolith",
		"res://assets/art/environment/architecture/monolith.png",
		Vector2i(22, 12), Vector2(62, 54), Vector2(176, 210))
	_add_prop("Broken_Arch_Gate",
		"res://assets/art/environment/architecture/arch_ruin.png",
		Vector2i(14, 8), 248.0)
	_add_prop("Tall_Column_North",
		"res://assets/art/environment/architecture/column_tall.png",
		Vector2i(11, 6), 190.0)
	_add_prop("Ritual_Lamp",
		"res://assets/art/environment/props/ritual_lamp.png",
		Vector2i(16, 6), 106.0)
	_add_prop("Salt_Crystals_Entry",
		"res://assets/art/environment/props/salt_crystals.png",
		Vector2i(4, 18), 88.0)
	_add_prop("Salt_Crystals_East",
		"res://assets/art/environment/props/salt_crystals.png",
		Vector2i(24, 14), 82.0, true)
	_add_prop("Coral_West",
		"res://assets/art/environment/props/coral_cluster.png",
		Vector2i(2, 12), 108.0)
	_add_prop("Coral_East",
		"res://assets/art/environment/props/coral_cluster.png",
		Vector2i(24, 10), 96.0, true)
	_add_prop("Rusted_Anchor",
		"res://assets/art/environment/props/rusted_anchor.png",
		Vector2i(3, 15), 100.0)
	_add_prop("Statue_Fragment",
		"res://assets/art/environment/props/statue_fragment.png",
		Vector2i(20, 15), 126.0)
	_add_prop("Wood_Crate_Dock", "res://assets/iso/props/crate_wood_a.png",
		Vector2i(4, 13), 72.0)
	_add_prop("Metal_Crate_Dock", "res://assets/iso/props/crate_metal_a.png",
		Vector2i(5, 13), 72.0, true)
