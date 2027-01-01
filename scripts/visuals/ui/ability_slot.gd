class_name AbilitySlot
extends Control
## Slot de la barra de habilidades (docs/21 §6.4): panel grafito con
## borde que cambia de estado (bronce = en espera de uso? no: turquesa
## nacar = listo, bronce apagado = cooldown, rojo apagado =
## deshabilitado), icono procedural, tecla, nombre, coste/efecto y
## barrido de cooldown con segundos restantes. Nunca captura el raton
## (MOUSE_FILTER_IGNORE): los clics del jugador atraviesan el HUD.

var icon_kind: String = "basic"
var key_text: String = ""
var display_name: String = ""
var cost_text: String = ""
## Habilidad futura sin implementar (VS-02): slot atenuado con
## candado; jamas se presenta como usable (docs/23 UI-05).
var locked_state: bool = false

var _remaining: float = 0.0
var _total: float = 0.0
var _enabled_state: bool = true
var _bg_style: StyleBoxFlat = null
var _font: Font = null


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(76, 76)
	_bg_style = StyleBoxFlat.new()
	_bg_style.bg_color = Color(0.12, 0.15, 0.18, 0.94)
	_bg_style.border_color = Color(0.55, 0.42, 0.25)
	_bg_style.set_border_width_all(1)
	_bg_style.set_corner_radius_all(6)
	_font = ThemeDB.fallback_font


func set_slot(p_icon_kind: String, p_key_text: String, p_name: String,
		p_cost_text: String) -> void:
	icon_kind = p_icon_kind
	key_text = p_key_text
	display_name = p_name
	cost_text = p_cost_text
	queue_redraw()


func set_state(remaining: float, total: float, enabled: bool) -> void:
	_remaining = remaining
	_total = total
	_enabled_state = enabled
	queue_redraw()


func set_locked(locked: bool) -> void:
	locked_state = locked
	queue_redraw()


func is_locked() -> bool:
	return locked_state


func _ready_state() -> bool:
	return _enabled_state and not locked_state and _remaining <= 0.0


func _draw() -> void:
	if _font == null:
		return
	# Fondo y borde por estado.
	_bg_style.border_color = _border_color()
	draw_style_box(_bg_style, Rect2(Vector2.ZERO, size))
	var dim := 1.0 if (_enabled_state and not locked_state) else 0.45
	var icon_color := Color(0.85, 0.82, 0.72, dim)
	if _ready_state():
		icon_color = Color(0.6, 0.95, 0.88)
	var icon_rect := Rect2(Vector2(10, 4), Vector2(size.x - 20, 38))
	AbilityIcon.draw_icon(self, icon_kind, icon_rect, icon_color)
	# Barrido de cooldown desde abajo + segundos sobre el icono.
	if _remaining > 0.0 and _total > 0.0:
		var frac := clampf(_remaining / _total, 0.0, 1.0)
		var sweep_h := icon_rect.size.y * frac
		draw_rect(
			Rect2(icon_rect.position + Vector2(0, icon_rect.size.y - sweep_h),
				Vector2(icon_rect.size.x, sweep_h)),
			Color(0.03, 0.04, 0.05, 0.72)
		)
		var cd_text := "%.1f" % _remaining
		draw_string(_font, icon_rect.get_center() + Vector2(-14, 6), cd_text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.95, 0.93, 0.85))
	# Candado procedural sobre el icono si esta bloqueado (VS-02).
	if locked_state:
		_draw_lock(icon_rect.get_center())
	# Nombre centrado bajo el icono.
	draw_string(_font, Vector2(4, 56), display_name,
		HORIZONTAL_ALIGNMENT_CENTER, size.x - 8, 12, Color(0.88, 0.85, 0.76, dim))
	# Tecla abajo-izquierda y coste/efecto abajo-derecha.
	draw_string(_font, Vector2(6, size.y - 5), key_text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.98, 0.9, 0.62, dim))
	if cost_text != "":
		var cost_width := _font.get_string_size(cost_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(_font, Vector2(size.x - 6.0 - cost_width, size.y - 5), cost_text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.6, 0.9, 0.85, dim))


## Candado simple (cuerpo + grillete + ojo) en bronce apagado.
func _draw_lock(c: Vector2) -> void:
	var body := Rect2(c + Vector2(-11, -1), Vector2(22, 17))
	draw_arc(c + Vector2(0, -1), 8.0, PI, TAU, 20,
		Color(0.85, 0.72, 0.45, 0.95), 3.0)
	draw_rect(body, Color(0.45, 0.36, 0.22, 0.95))
	draw_rect(body, Color(0.85, 0.72, 0.45, 0.95), false, 1.5)
	draw_circle(c + Vector2(0, 6), 3.0, Color(0.1, 0.09, 0.07, 0.95))


func _border_color() -> Color:
	if locked_state:
		return Color(0.42, 0.34, 0.24)
	if not _enabled_state:
		return Color(0.5, 0.3, 0.28)
	if _ready_state():
		return Color(0.45, 0.9, 0.82)
	return Color(0.55, 0.42, 0.25)
