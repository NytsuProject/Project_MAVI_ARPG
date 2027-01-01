class_name StatBar
extends Control
## Barra de recurso del HUD (vida / Guardia): fondo grafito con borde
## bronce y relleno inset con esquinas redondeadas (StyleBoxFlat).
## Unidades de layout: el tamano lo manda el contenedor (ancho 260 en
## el panel del personaje); esta clase solo pinta su rect global.

var fill_color: Color = Color(0.62, 0.25, 0.2):
	set(value):
		fill_color = value
		_fill_style.bg_color = value
		queue_redraw()

var value_frac: float = 1.0:
	set(value):
		value_frac = clampf(value, 0.0, 1.0)
		queue_redraw()

var _bg_style: StyleBoxFlat = null
var _fill_style: StyleBoxFlat = null


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_bg_style = StyleBoxFlat.new()
	_bg_style.bg_color = Color(0.07, 0.08, 0.09, 0.95)
	_bg_style.border_color = Color(0.55, 0.42, 0.25)
	_bg_style.set_border_width_all(1)
	_bg_style.set_corner_radius_all(4)
	_fill_style = StyleBoxFlat.new()
	_fill_style.bg_color = fill_color
	_fill_style.set_corner_radius_all(3)


func set_fill_color(value: Color) -> void:
	fill_color = value


func set_value_frac(value: float) -> void:
	value_frac = value


func _draw() -> void:
	draw_style_box(_bg_style, Rect2(Vector2.ZERO, size))
	if value_frac <= 0.0:
		return
	var inset := 2.0
	var inner_width := maxf(size.x - inset * 2.0, 0.0)
	var fill_rect := Rect2(
		Vector2(inset, inset),
		Vector2(inner_width * value_frac, size.y - inset * 2.0)
	)
	draw_style_box(_fill_style, fill_rect)
	# Brillo superior sutil (salitre) sobre el relleno.
	if fill_rect.size.x > 4.0:
		draw_rect(
			Rect2(fill_rect.position, Vector2(fill_rect.size.x, 2.0)),
			Color(1, 1, 1, 0.14)
		)
