extends Node2D
## MAP-01 (docs/24): constructor de la habitacion demo isometrica.
## Coloca suelos, muros, pilares y cajas del kit Small con la
## matematica verificada en el QA de PIL de MAP-01: celda 128x64,
## vertice N de la celda (0,0) en ORIGIN, muros anclados por la
## costura de su esquina concava y profundidad por y-sort dentro
## del nodo Actors (mismo esquema que la arena de docs/23).
## La arena anterior (combat_test.tscn) no se toca: esta sala es
## la alternativa hasta verificarla jugable.

const COLS := 11
const ROWS := 6
const ORIGIN := Vector2(-64.0, -140.0)
const WALL_OFFSET := Vector2(-71.0, -67.0)
const PILLAR_OFFSET := Vector2(-39.0, -83.0)
const CRATE_OFFSET := Vector2(-31.0, -63.0)
# Variantes de suelo de la hoja floor_stone_02: grises serenos
# (0, 1, 6, 13, 14) con un calido tenue (11); la hoja 01 resulto
# demasiado pastel en el QA de composicion y queda fuera de la sala.
const FLOOR_VARIANTS: Array[int] = [0, 1, 13, 6, 11, 14]

const FLOOR_SHEET: Texture2D = preload(
	"res://assets/iso/sheets/floor_stone_02.png")
const WALL_SHEET: Texture2D = preload(
	"res://assets/iso/sheets/wall_thick_stone_se.png")
const SIDE_NE_SHEET: Texture2D = preload(
	"res://assets/iso/sheets/wall_thick_side_ne.png")
const SIDE_NW_SHEET: Texture2D = preload(
	"res://assets/iso/sheets/wall_thick_side_nw.png")
const PILLAR_SHEET: Texture2D = preload(
	"res://assets/iso/sheets/corner_stone_se.png")
const CRATE_WOOD_A: Texture2D = preload(
	"res://assets/iso/props/crate_wood_a.png")
const CRATE_WOOD_B: Texture2D = preload(
	"res://assets/iso/props/crate_wood_b.png")
const CRATE_METAL_A: Texture2D = preload(
	"res://assets/iso/props/crate_metal_a.png")


static func cell_north(c: int, r: int) -> Vector2:
	return ORIGIN + Vector2(float(c - r) * 64.0, float(c + r) * 32.0)


static func cell_center(c: int, r: int) -> Vector2:
	return cell_north(c, r) + Vector2(0.0, 32.0)


static func cell_west(c: int, r: int) -> Vector2:
	return cell_north(c, r) + Vector2(-64.0, 0.0)


static func room_corners() -> Dictionary:
	return {
		"N": cell_north(0, 0),
		"E": cell_north(COLS - 1, 0) + Vector2(64.0, 32.0),
		"S": cell_north(COLS - 1, ROWS - 1) + Vector2(0.0, 64.0),
		"W": cell_north(0, ROWS - 1) + Vector2(-64.0, 32.0),
	}


func _ready() -> void:
	var actors := get_parent().get_node("Actors") as Node2D
	_build_floors(actors)
	_build_walls(actors)
	_build_props(actors)
	_build_colliders(actors)


func _sprite(sheet: Texture2D, region: Rect2, pos: Vector2,
		offset: Vector2, z_index: int = 0) -> Sprite2D:
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = region
	var sp := Sprite2D.new()
	sp.texture = atlas
	sp.position = pos
	sp.offset = offset
	sp.z_index = z_index
	return sp


func _build_floors(actors: Node2D) -> void:
	for r in range(ROWS):
		for c in range(COLS):
			var idx: int = FLOOR_VARIANTS[(c * 5 + r * 11) % FLOOR_VARIANTS.size()]
			var col := idx % 3
			var row := idx / 3
			var region := Rect2(col * 128.0, row * 64.0, 128.0, 64.0)
			var sp := _sprite(FLOOR_SHEET, region, cell_west(c, r),
				Vector2.ZERO, -10)
			sp.name = "Floor_%d_%d" % [c, r]
			actors.add_child(sp)


func _build_walls(actors: Node2D) -> void:
	# Esquina concava trasera (costura sobre el vertice N de (0,0)).
	var corner := _sprite(WALL_SHEET, Rect2(0, 0, 144, 100),
		cell_north(0, 0), WALL_OFFSET)
	corner.name = "WallCornerBack"
	actors.add_child(corner)
	# Cara NE: tramos rectos sobre la arista NE de cada celda (c, 0).
	for c in range(1, COLS):
		var sp := _sprite(SIDE_NE_SHEET, Rect2(0, 0, 144, 100),
			cell_north(c, 0), WALL_OFFSET)
		sp.name = "WallNE_%d" % c
		actors.add_child(sp)
	# Cara NW: tramos rectos sobre la arista NW de cada celda (0, r).
	for r in range(1, ROWS):
		var sp := _sprite(SIDE_NW_SHEET, Rect2(0, 0, 144, 100),
			cell_north(0, r), WALL_OFFSET)
		sp.name = "WallNW_%d" % r
		actors.add_child(sp)
	# Pilares en los vertices E, S y W de la plataforma.
	var corners := room_corners()
	for key in ["E", "S", "W"]:
		var sp := _sprite(PILLAR_SHEET, Rect2(0, 0, 80, 100),
			corners[key] as Vector2, PILLAR_OFFSET)
		sp.name = "Pillar_" + key
		actors.add_child(sp)


func _crate(actors: Node2D, tex: Texture2D, c: int, r: int,
		node_name: String) -> void:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.position = cell_center(c, r) + Vector2(0.0, 18.0)
	sp.offset = CRATE_OFFSET
	sp.name = node_name
	actors.add_child(sp)


func _build_props(actors: Node2D) -> void:
	_crate(actors, CRATE_WOOD_A, 7, 4, "CrateWoodA")
	_crate(actors, CRATE_WOOD_B, 8, 3, "CrateWoodB")
	_crate(actors, CRATE_METAL_A, 1, 4, "CrateMetalA")


func _edge_body(actors: Node2D, body_name: String, a: Vector2,
		b: Vector2, inward_len: float, outward_len: float,
		room_center: Vector2) -> void:
	var dir := (b - a).normalized()
	var n := Vector2(-dir.y, dir.x)
	var mid := (a + b) * 0.5
	if n.dot(room_center - mid) < 0.0:
		n = -n
	var body := StaticBody2D.new()
	body.name = body_name
	body.add_to_group("obstacles")
	var poly := CollisionPolygon2D.new()
	poly.polygon = PackedVector2Array([
		a - n * outward_len, b - n * outward_len,
		b + n * inward_len, a + n * inward_len])
	body.add_child(poly)
	actors.add_child(body)


func _crate_body(actors: Node2D, c: int, r: int,
		body_name: String) -> void:
	var origin := cell_west(c, r)
	var fp := PackedVector2Array([
		origin + Vector2(0.18 * 128.0, 0.55 * 64.0),
		origin + Vector2(0.82 * 128.0, 0.55 * 64.0),
		origin + Vector2(0.65 * 128.0, 0.85 * 64.0),
		origin + Vector2(0.35 * 128.0, 0.85 * 64.0)])
	var body := StaticBody2D.new()
	body.name = body_name
	body.add_to_group("obstacles")
	var poly := CollisionPolygon2D.new()
	poly.polygon = fp
	body.add_child(poly)
	actors.add_child(body)


func _build_colliders(actors: Node2D) -> void:
	var corners := room_corners()
	var n_pt := corners["N"] as Vector2
	var e_pt := corners["E"] as Vector2
	var s_pt := corners["S"] as Vector2
	var w_pt := corners["W"] as Vector2
	var center := (n_pt + e_pt + s_pt + w_pt) * 0.25
	# Muros traseros: la cara visible pasa por la arista de la celda;
	# la colision abraza la arista (8 fuera, 18 dentro).
	_edge_body(actors, "WallBackNE", n_pt, e_pt, 18.0, 8.0, center)
	_edge_body(actors, "WallBackNW", n_pt, w_pt, 18.0, 8.0, center)
	# Retencion invisible del borde frontal (plataforma abierta a
	# camara): impide salir de la sala sin muro visible al sur.
	_edge_body(actors, "EdgeFrontSE", e_pt, s_pt, 2.0, 26.0, center)
	_edge_body(actors, "EdgeFrontSW", w_pt, s_pt, 2.0, 26.0, center)
	_crate_body(actors, 7, 4, "CrateWoodA_body")
	_crate_body(actors, 8, 3, "CrateWoodB_body")
	_crate_body(actors, 1, 4, "CrateMetalA_body")
	# Huella minima de los pilares de esquina.
	var body := StaticBody2D.new()
	body.name = "Pillars_body"
	body.add_to_group("obstacles")
	for key in ["E", "S", "W"]:
		var v := corners[key] as Vector2
		var poly := CollisionPolygon2D.new()
		poly.polygon = PackedVector2Array([
			v + Vector2(0, -7), v + Vector2(8, 0),
			v + Vector2(0, 8), v + Vector2(-8, 0)])
		body.add_child(poly)
	actors.add_child(body)
