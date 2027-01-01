class_name ZonaFloor
extends Node2D
## Suelo y fondo lejano de la zona de combate (docs/22, ART-02).
##
## Vive en un nodo Background HERMANO y ANTERIOR al contenedor Actors:
## el suelo se dibuja siempre por detras de los actores (orden de arbol,
## sin y-sort entre ambos). Es la correccion estructural de la
## desaparicion de actores (docs/21 §1).
##
## Arte: texturas GENERADAS (assets/art/environment/), nunca un fondo
## unico que tape a los personajes: (1) fondo lejano de la ciudad
## hundida ocupando el exterior de la arena, (2) suelo jugable con la
## textura humeda repetida en mosaico con volteos alternos (las juntas
## coinciden porque cada baldosa volteada comparte el borde con su
## vecina), (3) capa translucida de sal sobre toda la arena (su borde
## coincide con el perimetro jugable, sin costuras interiores) y
## (4) anillo funcional del punto de reaparicion (marcador, no arte).

const TEX_FAR: Texture2D = preload(
	"res://assets/art/environment/background/bg_far_ruins.png"
)
const TEX_WET: Texture2D = preload(
	"res://assets/art/environment/floors/floor_wet.png"
)
const TEX_SALT: Texture2D = preload(
	"res://assets/art/environment/floors/floor_salt.png"
)
const TEX_RITUAL: Texture2D = preload(
	"res://assets/art/vfx/ritual_circle.png"
)

@export var arena_rect: Rect2 = Rect2(-576, -316, 1152, 632)
@export var spawn_position: Vector2 = Vector2(-350, 0)
@export var seed_value: int = 1234  # compatibilidad; el arte ya es textura


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	# (1) Fondo lejano: ciudad hundida mas alla del perimetro jugable.
	draw_texture_rect(
		TEX_FAR, Rect2(-1500, -950, 3000, 1273), false,
		Color(0.82, 0.88, 0.92, 0.95)
	)
	# (2) Suelo jugable en mosaico 3x2 con volteos alternos.
	draw_rect(arena_rect, Color(0.05, 0.09, 0.1))
	var cols := 3
	var rows := 2
	var tile_w := arena_rect.size.x / float(cols)
	var tile_h := arena_rect.size.y / float(rows)
	for iy in range(rows):
		for ix in range(cols):
			var center := arena_rect.position + Vector2(
				(float(ix) + 0.5) * tile_w, (float(iy) + 0.5) * tile_h
			)
			var sx := -1.0 if ix % 2 == 1 else 1.0
			var sy := -1.0 if iy % 2 == 1 else 1.0
			draw_set_transform(center, 0.0, Vector2(sx, sy))
			draw_texture_rect(
				TEX_WET, Rect2(-tile_w * 0.5, -tile_h * 0.5, tile_w, tile_h),
				false
			)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# (3) Velo de sal sobre la arena completa (borde = perimetro).
	draw_texture_rect(TEX_SALT, arena_rect, false, Color(1, 1, 1, 0.25))
	# (4) Circulo ritual generado en el refugio (elipse de suelo).
	draw_texture_rect(
		TEX_RITUAL,
		Rect2(spawn_position - Vector2(60, 36), Vector2(120, 72)),
		false, Color(1, 1, 1, 0.9)
	)
