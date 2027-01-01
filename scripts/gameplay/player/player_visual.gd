extends Node2D
## Visual procedural del Custodio (docs/21 §7.3): silueta con capa,
## armadura de placas, yelmo con cresta de sal, escudo bronce con boss
## de nacar y lanza-ancla. La rotacion la pone el padre (apuntado
## continuo al cursor); aqui se dibuja mirando a +X. Animaciones
## simples por fase: respiracion, marcha, balanceo de capa, barrido
## del arma al atacar y estela al esquivar. Sin logica de juego: solo
## lee el estado visual que publica PlayerController.

const COL_CAPE := Color(0.16, 0.3, 0.32)
const COL_ARMOR := Color(0.45, 0.44, 0.4)
const COL_ARMOR_DARK := Color(0.3, 0.3, 0.28)
const COL_BRONZE := Color(0.72, 0.55, 0.3)
const COL_BRONZE_LIGHT := Color(0.9, 0.75, 0.45)
const COL_NACAR := Color(0.55, 0.9, 0.84)
const COL_SALT := Color(0.85, 0.84, 0.78)
const COL_SKIN := Color(0.78, 0.6, 0.47)

var _player: PlayerController = null
var _walk_phase: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	_player = get_parent() as PlayerController


func _process(delta: float) -> void:
	if _player == null:
		return
	_time += delta
	_walk_phase += _player.velocity.length() * delta * 0.045
	queue_redraw()


func _draw() -> void:
	if _player == null or _player.health == null:
		return
	if not _player.health.is_alive():
		draw_circle(Vector2.ZERO, 13.0, Color(0.32, 0.32, 0.32, 0.7))
		draw_line(Vector2(-9, -9), Vector2(9, 9), Color(0.6, 0.2, 0.15, 0.9), 3.0)
		return

	var speed := _player.velocity.length()
	var moving := speed > 12.0
	var bob := sin(_walk_phase * 2.0) * 1.6 if moving else sin(_time * 2.2) * 0.7
	var hurt_t := 0.0
	if _player.hurt_flash > 0.0:
		hurt_t = clampf(_player.hurt_flash / 0.18, 0.0, 1.0)

	# Sombra (circular: el nodo rota con el apuntado y una elipse giraria).
	draw_circle(Vector2(1, 5), 13.0, Color(0.04, 0.04, 0.04, 0.3))

	# Estela de la esquiva cuando la velocidad es de dash.
	if speed > 420.0:
		var ghost := PackedVector2Array([
			Vector2(-26, -9), Vector2(2, -12), Vector2(4, 10), Vector2(-26, 8),
		])
		draw_colored_polygon(ghost, Color(0.55, 0.9, 0.84, 0.22))

	# Destello del sector al atacar (misma geometria que el impacto).
	if _player.attack_flash > 0.0:
		var alpha := clampf(_player.attack_flash / 0.14, 0.0, 1.0) * 0.35
		var points := CombatGeometry.sector_polygon(
			Vector2.ZERO, Vector2.RIGHT,
			_player.last_cast_range, _player.last_cast_arc, 14
		)
		draw_colored_polygon(points, Color(0.75, 0.95, 0.9, alpha))

	# Capa trasera (lado -X) con balanceo por marcha/respiracion.
	var sway := sin(_walk_phase) * (3.0 if moving else 1.0)
	var cape := PackedVector2Array([
		Vector2(-4, -9 + bob * 0.3), Vector2(-20, -6 + sway),
		Vector2(-23, 7 + sway * 1.4), Vector2(-6, 9),
	])
	draw_colored_polygon(cape, COL_CAPE)

	# Piernas (paso alterno cuando se mueve).
	var step := sin(_walk_phase * 2.0) * 5.0 if moving else 0.0
	_draw_leg(Vector2(-2 - step, 7), COL_ARMOR_DARK)
	_draw_leg(Vector2(-2 + step, 7), COL_ARMOR_DARK)

	# Torso: placas con respiracion (escala vertical suave).
	var breath := 1.0 + sin(_time * 2.2) * 0.04
	var torso := PackedVector2Array([
		Vector2(-11, -8), Vector2(8, -9 * breath),
		Vector2(12, 0), Vector2(7, 9), Vector2(-10, 8),
	])
	var armor := COL_ARMOR.lerp(Color(0.9, 0.3, 0.22), hurt_t * 0.75)
	draw_colored_polygon(torso, armor)
	# Peto mas claro y ribete de bronce.
	draw_colored_polygon(
		PackedVector2Array([Vector2(1, -8), Vector2(9, -8), Vector2(11, 0), Vector2(2, 1)]),
		COL_ARMOR_DARK.lightened(0.25) if hurt_t <= 0.0 else armor.lightened(0.2)
	)
	draw_line(Vector2(-11, -8), Vector2(8, -9 * breath), COL_BRONZE, 2.0)

	# Cabeza con yelmo y cresta de sal.
	var head := Vector2(7, -11 + bob * 0.4)
	draw_circle(head, 5.2, COL_SKIN)
	draw_arc(head, 5.4, PI * 0.95, PI * 2.05, 12, COL_BRONZE, 3.2)
	draw_line(head + Vector2(-3, -5), head + Vector2(4, -6), COL_SALT, 2.4)
	# Visera.
	draw_line(head + Vector2(3, -1), head + Vector2(5.4, 0.5), COL_ARMOR_DARK, 1.8)

	# Escudo (lado +Y, hacia el frente): cometa de bronce con boss nacar.
	var shield := PackedVector2Array([
		Vector2(13, -3), Vector2(19, 0), Vector2(15, 7),
		Vector2(9, 8), Vector2(8, 1),
	])
	draw_colored_polygon(shield, COL_BRONZE.lerp(armor, hurt_t * 0.4))
	draw_circle(Vector2(13, 3), 3.0, COL_NACAR)
	draw_circle(Vector2(13, 3), 1.4, COL_BRONZE_LIGHT)

	# Lanza-ancla (lado -Y): barrido con el flash de ataque.
	var swing := 0.0
	if _player.attack_flash > 0.0:
		var t := 1.0 - clampf(_player.attack_flash / 0.14, 0.0, 1.0)
		swing = lerpf(-1.0, 1.0, t)
	var shoulder := Vector2(8, -6 + bob * 0.3)
	var aim := Vector2.RIGHT.rotated(swing * 0.85 - 0.25)
	var hand := shoulder + aim * 10.0
	var shaft_tip := shoulder + aim * 27.0
	draw_line(shoulder, hand, armor, 4.0)
	draw_line(hand, shaft_tip, Color(0.4, 0.32, 0.22), 2.6)
	# Punta de ancla: hoja de nacar con gancho.
	var tip_dir := aim
	var tip_perp := aim.orthogonal()
	var tip_base := shaft_tip - tip_dir * 5.0
	draw_colored_polygon(
		PackedVector2Array([
			tip_base + tip_perp * 2.6, shaft_tip + tip_dir * 5.0,
			tip_base - tip_perp * 2.6,
		]),
		COL_NACAR
	)
	draw_line(
		tip_base - tip_perp * 2.6,
		tip_base - tip_perp * 5.0 + tip_dir * 2.0, COL_BRONZE, 2.0
	)


func _draw_leg(hip: Vector2, color: Color) -> void:
	var foot := hip + Vector2(-2, 7)
	draw_line(hip, foot, color, 4.5)
	draw_line(foot, foot + Vector2(4, 1), COL_ARMOR_DARK.lightened(0.2), 3.0)
