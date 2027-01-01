extends CanvasLayer
## HUD minimo de la zona VS-01: vida, Guardia, cooldowns visibles y
## objetivo. Sin logica de juego: lee el estado del jugador cada frame
## de fisica y pinta. (La sonda PRE-02 vive en ProbeLayer, aparte.)

const VIEWPORT_W := 1152.0
const VIEWPORT_H := 648.0

var _player: PlayerController = null
var _hp_fill: ColorRect = null
var _hp_label: Label = null
var _guard_fill: ColorRect = null
var _guard_label: Label = null
var _cooldown_label: Label = null
var _enemies_label: Label = null
var _death_label: Label = null


func _ready() -> void:
	_build()


func bind(player: PlayerController) -> void:
	_player = player


func set_enemies_alive(count: int) -> void:
	if _enemies_label != null:
		_enemies_label.text = "Enemigos restantes: %d" % count


func show_death() -> void:
	if _death_label != null:
		_death_label.visible = true


func hide_death() -> void:
	if _death_label != null:
		_death_label.visible = false


func _physics_process(_delta: float) -> void:
	_refresh()


func _build() -> void:
	var objective := _make_label(
		"Objetivo: despeja la zona de combate (raton para apuntar)",
		Vector2(12, 66), 16
	)
	add_child(objective)
	_enemies_label = _make_label("Enemigos restantes: ?", Vector2(12, 90), 16)
	add_child(_enemies_label)

	# Vida (abajo a la izquierda).
	var hp_label_title := _make_label("VIDA", Vector2(12, VIEWPORT_H - 118), 13)
	add_child(hp_label_title)
	_make_bar_bg(Vector2(12, VIEWPORT_H - 98), Vector2(270, 18))
	_hp_fill = _make_bar_fill(Vector2(12, VIEWPORT_H - 98), Color(0.35, 0.8, 0.4))
	_hp_label = _make_label("130/130", Vector2(292, VIEWPORT_H - 100), 16)
	add_child(_hp_label)

	# Guardia.
	var guard_title := _make_label("GUARDIA", Vector2(12, VIEWPORT_H - 72), 13)
	add_child(guard_title)
	_make_bar_bg(Vector2(12, VIEWPORT_H - 52), Vector2(270, 14))
	_guard_fill = _make_bar_fill(
		Vector2(12, VIEWPORT_H - 52), Color(0.85, 0.65, 0.3)
	)
	_guard_label = _make_label("0/100", Vector2(292, VIEWPORT_H - 54), 16)
	add_child(_guard_label)

	_cooldown_label = _make_label("", Vector2(12, VIEWPORT_H - 30), 15)
	add_child(_cooldown_label)

	var controls := _make_label(
		"WASD mover · LMB basico · Q Estocada · Shift esquiva",
		Vector2(720, VIEWPORT_H - 28), 14
	)
	add_child(controls)

	_death_label = _make_label(
		"HAS CAIDO\nReapareciendo en el refugio...",
		Vector2(VIEWPORT_W * 0.5 - 220, VIEWPORT_H * 0.42), 30
	)
	_death_label.visible = false
	add_child(_death_label)


func _make_label(text: String, pos: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.85))
	label.add_theme_color_override(
		"font_shadow_color", Color(0, 0, 0, 0.85)
	)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label


func _make_bar_bg(pos: Vector2, size: Vector2) -> void:
	var bg := ColorRect.new()
	bg.position = pos
	bg.size = size
	bg.color = Color(0.08, 0.08, 0.08, 0.8)
	add_child(bg)


func _make_bar_fill(pos: Vector2, color: Color) -> ColorRect:
	var fill := ColorRect.new()
	fill.position = pos
	fill.size = Vector2(270, 18)
	fill.color = color
	add_child(fill)
	return fill


func _refresh() -> void:
	if _player == null or _player.health == null:
		return
	var health := _player.health
	var hp_frac := clampf(health.current_hp / maxf(health.max_hp, 1.0), 0.0, 1.0)
	_hp_fill.size = Vector2(270.0 * hp_frac, 18)
	_hp_fill.color = Color(0.85, 0.3, 0.25).lerp(Color(0.35, 0.8, 0.4), hp_frac)
	_hp_label.text = "%d/%d" % [int(round(health.current_hp)), int(health.max_hp)]
	var guard_value := _player.get_guard_value()
	var guard_max := 100.0
	if _player.guard != null:
		guard_max = _player.guard.max_value
	_guard_fill.size = Vector2(270.0 * clampf(guard_value / maxf(guard_max, 1.0), 0.0, 1.0), 14)
	_guard_label.text = "%d/%d" % [int(round(guard_value)), int(guard_max)]
	_cooldown_label.text = "LMB: %s   Q Estocada: %s   Shift esquiva: %s" % [
		_ready_text(_player.get_cooldown_remaining("ataque_basico")),
		_ready_text(_player.get_cooldown_remaining("estocada_de_ancla")),
		_ready_text(_player.get_cooldown_remaining("dodge")),
	]


func _ready_text(remaining: float) -> String:
	if remaining <= 0.0:
		return "LISTO"
	return "%.1fs" % remaining
