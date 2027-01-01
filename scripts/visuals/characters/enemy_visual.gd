class_name EnemyVisual
extends Node2D
## Visual de enemigos (base comun). El controlador NO dibuja: solo lleva
## la logica (FSM, movimiento, dano). Este nodo dibuja, en orden:
## telegráfico (misma geometria que el impacto), cuerpo (delegado a
## _draw_body segun rol en subclases), barra de vida y de stagger.
##
## Se reparte en _process con queue_redraw: hay muy pocos actores y el
## cuerpo necesita animacion de locomocion; el coste es despreciable
## frente al resto del frame (documentado en docs/21).

var _enemy: EnemyController = null
var _flash: float = 0.0
var _walk_phase: float = 0.0
var _elapsed: float = 0.0
var _font: Font = null


func _ready() -> void:
	_font = ThemeDB.fallback_font
	_enemy = get_parent() as EnemyController
	if _enemy != null and _enemy.health != null:
		_enemy.health.health_changed.connect(_on_health_changed)


func _on_health_changed(_current: float, _maximum: float) -> void:
	_flash = 0.12
	queue_redraw()


func _process(delta: float) -> void:
	if _enemy == null:
		return
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
	_elapsed += delta
	_walk_phase += _enemy.velocity.length() * delta * 0.06
	queue_redraw()


## Color corporal por rol (las subclases lo especializan en _draw_body).
func body_color() -> Color:
	var color := Color(0.85, 0.45, 0.35)
	match str(_enemy.def.get("role", "")):
		"brute":
			color = Color(0.75, 0.45, 0.25)
		"boss":
			color = Color(0.55, 0.3, 0.55)
	if _flash > 0.0:
		color = color.lerp(
			Color(1, 1, 1), clampf(_flash / 0.12, 0.0, 1.0) * 0.7
		)
	if _enemy.state == EnemyController.State.STAGGER:
		color = color.lerp(Color(1.0, 0.9, 0.4), 0.45)
	return color


func _draw() -> void:
	if _enemy == null or _enemy.stats == null or _enemy.health == null:
		return
	_draw_telegraph()
	_draw_body()
	_draw_bars()


func _draw_telegraph() -> void:
	if _enemy.state != EnemyController.State.TELEGRAPH:
		return
	var attack := _enemy.get_current_attack()
	if attack.is_empty():
		return
	var points := CombatGeometry.sector_polygon(
		Vector2.ZERO,
		_enemy.facing_dir,
		float(attack.get("range", 48.0)),
		float(attack.get("arc_degrees", 90.0)),
		20
	)
	# Pulso suave con el progreso del telegráfico (misma area geometrica).
	var progress := clampf(
		_enemy.state_time / maxf(float(attack.get("telegraph_sec", 0.45)), 0.001),
		0.0, 1.0
	)
	var alpha := 0.22 + 0.2 * progress
	draw_colored_polygon(points, Color(0.9, 0.25, 0.2, alpha))
	var outline := PackedVector2Array(points)
	outline.append(points[0])
	draw_polyline(outline, Color(0.98, 0.5, 0.38, 0.95), 2.0)


## Cuerpo segun rol: Hostigador estrecho (HarasserDrawing) vs Bruto
## pesado (BruteDrawing); el jefe aun no existe en la zona.
func _draw_body() -> void:
	match str(_enemy.def.get("role", "")):
		"brute":
			BruteDrawing.draw_body(self)
		"boss":
			_draw_body_circle()
		_:
			HarasserDrawing.draw_body(self)


func _draw_body_circle() -> void:
	var radius := float(_enemy.def.get("radius", 14.0))
	draw_circle(Vector2.ZERO, radius, body_color())
	var tip := _enemy.facing_dir * radius * 1.5
	var side := _enemy.facing_dir.rotated(0.55) * radius * 0.75
	var side2 := _enemy.facing_dir.rotated(-0.55) * radius * 0.75
	draw_colored_polygon(
		PackedVector2Array([tip, side, side2]), Color(0.15, 0.12, 0.1, 0.85)
	)


func _draw_bars() -> void:
	var health := _enemy.health
	var radius := float(_enemy.def.get("radius", 14.0))
	# Barras diferenciadas por rol (docs/21 §6.5): Bruto/jefe con
	# marco de bronce, barra mas ancha y nombre; Hostigador minima.
	var role := str(_enemy.def.get("role", ""))
	var tier := 1.0
	var frame := false
	if role == "brute":
		tier = 1.3
		frame = true
	elif role == "boss":
		tier = 1.7
		frame = true
	var bar_w := radius * 2.0 * tier
	if _enemy.state != EnemyController.State.DEAD \
			and health.current_hp < health.max_hp:
		var bar_pos := Vector2(-bar_w * 0.5, -radius - 13.0)
		if frame:
			draw_rect(Rect2(bar_pos - Vector2(2, 2), Vector2(bar_w + 4.0, 9.0)),
				Color(0.72, 0.55, 0.3, 0.9), false, 1.5)
			if _font != null:
				var label_text := str(_enemy.def.get("name", role.to_upper()))
				if label_text != "":
					draw_string(_font, bar_pos + Vector2(0, -5), label_text,
						HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.9, 0.8, 0.6))
		_draw_bar(
			bar_pos, bar_w, 5.0,
			health.current_hp / maxf(health.max_hp, 1.0), Color(0.35, 0.8, 0.4)
		)
	var threshold := float(_enemy.def.get("stagger_threshold", 0.0))
	if threshold > 0.0 \
			and (_enemy.stagger_meter > 0.0
				or _enemy.state == EnemyController.State.STAGGER):
		var frac := 1.0 if _enemy.state == EnemyController.State.STAGGER \
			else _enemy.stagger_meter / threshold
		_draw_bar(
			Vector2(-radius, -radius - 6.0), radius * 2.0, 4.0, frac,
			Color(0.95, 0.8, 0.3)
		)


func _draw_bar(pos: Vector2, width: float, height: float, frac: float,
		color: Color) -> void:
	draw_rect(Rect2(pos, Vector2(width, height)), Color(0.08, 0.08, 0.08, 0.8))
	draw_rect(
		Rect2(pos, Vector2(width * clampf(frac, 0.0, 1.0), height)), color
	)
