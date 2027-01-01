class_name HudOrb
extends Control
## Orbe de recurso del HUD ARPG (docs/23 UI-02/03/04).
##
## El arte generado es SOLO el marco (anillo hueco con transparencia
## real, `frame_texture`); el relleno, el fantasma de cambio reciente
## y el valor numerico son nativos de Godot y se dibujan aqui:
##  - relleno circular con superficie plana segun la fraccion;
##  - fantasma palido que retiene el valor previo 0,55 s tras una
##    bajada (dano) y se drena suavemente;
##  - banda superior mas clara junto a la superficie ("liquido");
##  - pulso sutil a baja fraccion si `pulse_when_low` (vida baja);
##  - Label hijo centrado con el valor "actual/maximo".
## Nunca captura el raton: los clics del jugador atraviesan el HUD.

var frame_texture: Texture2D = null
## Radio interior / radio exterior del hueco del marco (medido en el
## PNG por orbe: vida 0,80, Guardia 0,77).
var inner_ratio: float = 0.79
var base_color := Color(0.05, 0.04, 0.05, 0.92)
var fill_color := Color(0.55, 0.12, 0.13)
var fill_top_color := Color(0.78, 0.3, 0.22, 0.85)
var ghost_color := Color(0.9, 0.55, 0.4, 0.6)
var pulse_when_low: bool = false

var value_label: Label = null

var _frac: float = 1.0
var _ghost: float = 1.0
var _ghost_delay: float = 0.0
var _time: float = 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(104, 104)
	value_label = Label.new()
	value_label.mouse_filter = MOUSE_FILTER_IGNORE
	value_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.add_theme_font_size_override("font_size", 15)
	value_label.add_theme_color_override(
		"font_color", Color(0.95, 0.92, 0.84)
	)
	value_label.add_theme_color_override(
		"font_shadow_color", Color(0, 0, 0, 0.85)
	)
	value_label.add_theme_constant_override("shadow_offset_x", 1)
	value_label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(value_label)


func set_frac(frac: float) -> void:
	var nf := clampf(frac, 0.0, 1.0)
	if nf < _frac - 0.0005:
		_ghost = maxf(_ghost, _frac)
		_ghost_delay = 0.55
	_frac = nf
	if _ghost < _frac:
		_ghost = _frac


func set_value_text(text: String) -> void:
	if value_label != null:
		value_label.text = text


func get_frac() -> float:
	return _frac


func _process(delta: float) -> void:
	_time += delta
	if _ghost_delay > 0.0:
		_ghost_delay = maxf(_ghost_delay - delta, 0.0)
	elif _ghost > _frac:
		_ghost = maxf(_frac, _ghost - delta * 0.3)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var r_out := size.x * 0.5 - 2.0
	var r_in := r_out * inner_ratio
	# Disco base oscuro detras del hueco del marco.
	draw_circle(center, r_in + 1.5, base_color)
	# Fantasma de cambio reciente y relleno actual (superficie plana).
	if _ghost > 0.001:
		var pts := _chord_points(center, r_in, _ghost)
		if pts.size() > 2:
			draw_colored_polygon(pts, ghost_color)
	if _frac > 0.001:
		var pts := _chord_points(center, r_in, _frac)
		if pts.size() > 2:
			draw_colored_polygon(pts, fill_color)
		# Linea de superficie clara (el "liquido" del orbe).
		var dy := r_in * (1.0 - 2.0 * clampf(_frac, 0.0, 1.0))
		var hc := sqrt(maxf(r_in * r_in - dy * dy, 0.0))
		if hc > 1.0:
			draw_line(center + Vector2(-hc, dy), center + Vector2(hc, dy),
				fill_top_color, 2.5)
	# Brillo superior suave dentro del cristal.
	draw_circle(
		center + Vector2(-r_in * 0.34, -r_in * 0.46), r_in * 0.17,
		Color(1.0, 1.0, 1.0, 0.08)
	)
	# Pulso de peligro a baja fraccion (solo vida).
	if pulse_when_low and _frac < 0.25 and _frac > 0.0:
		var pulse := 0.1 + 0.08 * sin(_time * 6.0)
		draw_arc(center, r_in + 2.5, 0.0, TAU, 48,
			Color(0.9, 0.3, 0.22, clampf(pulse, 0.0, 0.2)), 2.0)
	# Marco generado encima (el hueco interno es transparente).
	if frame_texture != null:
		draw_texture_rect(frame_texture, Rect2(Vector2.ZERO, size), false)
	else:
		draw_arc(center, r_out, 0.0, TAU, 64,
			Color(0.55, 0.42, 0.25), 3.0)
		draw_arc(center, r_in, 0.0, TAU, 64,
			Color(0.55, 0.42, 0.25), 2.0)


## Puntos del arco circular por debajo de la superficie plana de la
## fraccion (sin cerrar por la cuerda): para componer bandas.
func _arc_points(c: Vector2, r: float, frac: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var f := clampf(frac, 0.0, 1.0)
	if f <= 0.0:
		return pts
	if f >= 1.0:
		for i in range(33):
			var a := TAU * float(i) / 32.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		return pts
	var dy := r * (1.0 - 2.0 * f)
	var hc := sqrt(maxf(r * r - dy * dy, 0.0))
	var a0 := atan2(dy, -hc)
	var a1 := atan2(dy, hc)
	var end := a1 - TAU if dy < 0.0 else a1
	var steps := 24
	for i in range(steps + 1):
		var a := lerpf(a0, end, float(i) / float(steps))
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


## Poligono del relleno: arco inferior + cuerda de la superficie.
func _chord_points(c: Vector2, r: float, frac: float) -> PackedVector2Array:
	var pts := _arc_points(c, r, frac)
	if pts.size() > 1:
		pts.append(pts[0])
	return pts
