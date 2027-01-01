class_name PropSprite
extends Sprite2D
## Prop decorativo con arte generado (docs/22 §4-§6): carga una textura
## aislada, la escala a `display_height` y deja el ORIGEN del nodo en la
## base del objeto, para que el y-sort de `Actors` lo ordene por su
## punto de apoyo. No colisiona: es decoracion (topes exteriores o
## piezas menores junto a los muros; ver ASSET_MANIFEST).

@export var texture_path: String = ""
@export var display_height: float = 200.0
@export var flip: bool = false


func _ready() -> void:
	if texture_path == "" or not ResourceLoader.exists(texture_path):
		return
	var tex := load(texture_path) as Texture2D
	if tex == null:
		return
	texture = tex
	centered = false
	var scale_factor := display_height / maxf(float(tex.get_height()), 1.0)
	scale = Vector2(scale_factor, scale_factor)
	offset = Vector2(-float(tex.get_width()) * 0.5, -float(tex.get_height()))
	flip_h = flip
