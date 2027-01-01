class_name CombatHUD
extends CanvasLayer
## HUD de la zona de combate (docs/23 UI-01/02): composicion ARPG
## inferior centrada en UN unico contenedor, imposible de solapar:
##
##   [ ORBE VIDA ] [ Basico | Estocada | Barrido🔒 | Muro🔒 | Esquiva ]
##   [ ORBE GUARDIA ]
##
## Arriba-izquierda: objetivo (con wrap), enemigos restantes y ayuda
## corta. Arriba-centro: mensaje temporal (y>=190, bajo la franja
## superior) y barra de jefe RESERVADA (show_boss; aun no hay jefe).
## TODO con MarginContainer/PanelContainer/HBox/VBox/CenterContainer,
## anchors y size flags: ninguna posicion absoluta por etiqueta, asi
## que no hay solapes a 1152x648, 1280x720, 1366x768, 1920x1080 ni
## ultrawide (validado por tests/test_hud_layout.gd).
##
## Los orbes usan marcos generados huecos (docs/23 1/10) con relleno
## y cifras NATIVAS (`HudOrb`); los slots Barrido/Muro Andante salen
## bloqueados (VS-02 no implementado). Sin logica de juego: lee
## estado cada frame de fisica y pinta. La instrumentacion PRE-02
## vive fuera (oculta).

const COLOR_IVORY := Color(0.92, 0.89, 0.8)
const COLOR_DIM := Color(0.72, 0.7, 0.64)
const COLOR_BRONZE := Color(0.72, 0.56, 0.32)
const PANEL_TEX: Texture2D = preload(
	"res://assets/art/ui/panel_frame.png"
)
const TEX_ORB_LIFE: Texture2D = preload(
	"res://assets/art/ui/orb_life_frame.png"
)
const TEX_PORTRAIT: Texture2D = preload(
	"res://assets/art/ui/custodian_portrait.png"
)
const TEX_ORB_GUARD: Texture2D = preload(
	"res://assets/art/ui/orb_guard_frame.png"
)

var _player: PlayerController = null
var _enemies_label: Label = null
var _life_orb: HudOrb = null
var _guard_orb: HudOrb = null
var _slot_basic: AbilitySlot = null
var _slot_estocada: AbilitySlot = null
var _slot_sweep: AbilitySlot = null
var _slot_wall: AbilitySlot = null
var _slot_dodge: AbilitySlot = null
var _message_label: Label = null
var _message_timer: float = 0.0
var _death_overlay: CenterContainer = null
var _boss_panel: PanelContainer = null
var _boss_name_label: Label = null
var _boss_bar: ProgressBar = null
var _last_enemies_alive: int = -1
var _slot_texts_ready: bool = false


func _ready() -> void:
	_build()


func bind(player: PlayerController) -> void:
	_player = player


func set_enemies_alive(count: int) -> void:
	if _enemies_label != null:
		_enemies_label.text = "Enemigos restantes: %d" % count
	if _last_enemies_alive > 0 and count == 0:
		show_message("Zona despejada")
	_last_enemies_alive = count


func show_message(text: String) -> void:
	if _message_label == null:
		return
	_message_label.text = text
	_message_label.modulate.a = 1.0
	_message_timer = 2.6


func show_death() -> void:
	if _death_overlay != null:
		_death_overlay.visible = true


func hide_death() -> void:
	if _death_overlay != null:
		_death_overlay.visible = false


## Barra de jefe reservada (docs/23 UI-07): ningun jefe existe aun;
## la zona la activara cuando VS-03 lo introduzca. Oculta por defecto.
func show_boss(boss_name: String) -> void:
	if _boss_panel == null:
		return
	_boss_name_label.text = boss_name
	_boss_bar.value = _boss_bar.max_value
	_boss_panel.visible = true


func set_boss_frac(frac: float) -> void:
	if _boss_bar != null:
		_boss_bar.value = clampf(frac, 0.0, 1.0) * _boss_bar.max_value


func hide_boss() -> void:
	if _boss_panel != null:
		_boss_panel.visible = false


func _physics_process(_delta: float) -> void:
	_refresh()


func _process(delta: float) -> void:
	if _message_label == null or _message_timer <= 0.0:
		return
	_message_timer = maxf(_message_timer - delta, 0.0)
	_message_label.modulate.a = clampf(_message_timer / 0.6, 0.0, 1.0)


# ------------------------------------------------------------------ build

func _panel_style() -> StyleBoxTexture:
	## Marco generado: piedra oscura con esquinas de bronce; el centro
	## queda libre para el texto nativo. Nine-slice 50/48.
	var style := StyleBoxTexture.new()
	style.texture = PANEL_TEX
	style.patch_margin_left = 50
	style.patch_margin_right = 50
	style.patch_margin_top = 48
	style.patch_margin_bottom = 48
	style.texture_margin_left = 34.0
	style.texture_margin_right = 34.0
	style.texture_margin_top = 32.0
	style.texture_margin_bottom = 32.0
	return style


func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _panel_style())
	return panel


func _slim_panel() -> PanelContainer:
	## Panel plano grafito/bronce para la franja superior: sin los
	## margenes de textura del marco grande, no invade el centro a
	## 1152x648 (docs/23 UI-01). Coherente con el fondo de AbilitySlot.
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.12, 0.15, 0.92)
	style.border_color = COLOR_BRONZE
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _margins(left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)
	return margin


func _label(text: String, size_px: int, color: Color) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = text
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label


func _vbox(separation: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", separation)
	return box


func _hbox(separation: int) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", separation)
	return box


func _build() -> void:
	_build_top_left()
	_build_boss_bar()
	_build_bottom_bar()
	_build_message()
	_build_death_overlay()


func _build_top_left() -> void:
	var root := _margins(12, 12, 12, 12)
	root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	add_child(root)
	var panel := _slim_panel()
	root.add_child(panel)
	var inner := _margins(10, 8, 10, 8)
	panel.add_child(inner)
	var box := _vbox(3)
	inner.add_child(box)
	# Objetivo con wrap a ancho fijo: el panel nunca crece de mas ni
	# invade el centro (causa del solape anterior, docs/23 §1 D).
	var objective := _label(
		"Objetivo: despeja la zona de combate", 15, COLOR_IVORY
	)
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective.custom_minimum_size.x = 246.0
	box.add_child(objective)
	_enemies_label = _label("Enemigos restantes: ?", 15, COLOR_IVORY)
	box.add_child(_enemies_label)
	# Ayuda corta en dos lineas fijas dentro del panel superior.
	var hint := _label(
		"WASD moverse · Ratón apuntar\nLMB Básico · Q Estocada · Shift esquiva",
		11, COLOR_DIM
	)
	box.add_child(hint)


func _build_boss_bar() -> void:
	var root := CenterContainer.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_anchors_preset(Control.PRESET_TOP_WIDE)
	root.offset_top = 8.0
	root.offset_bottom = 68.0
	add_child(root)
	_boss_panel = _slim_panel()
	_boss_panel.name = "BossPanel"
	root.add_child(_boss_panel)
	var inner := _margins(16, 8, 16, 10)
	_boss_panel.add_child(inner)
	var box := _vbox(4)
	inner.add_child(box)
	_boss_name_label = _label("", 15, COLOR_BRONZE)
	_boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_boss_name_label)
	_boss_bar = ProgressBar.new()
	_boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_bar.custom_minimum_size = Vector2(460, 13)
	_boss_bar.max_value = 1000.0
	_boss_bar.value = 1000.0
	_boss_bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.05, 0.05, 0.9)
	bg.border_color = COLOR_BRONZE
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.62, 0.16, 0.17)
	fill.set_corner_radius_all(3)
	_boss_bar.add_theme_stylebox_override("background", bg)
	_boss_bar.add_theme_stylebox_override("fill", fill)
	box.add_child(_boss_bar)
	_boss_panel.visible = false


func _make_orb(frame: Texture2D, ratio: float, fill: Color, top: Color,
		ghost: Color, pulse: bool) -> HudOrb:
	var orb := HudOrb.new()
	orb.frame_texture = frame
	orb.inner_ratio = ratio
	orb.fill_color = fill
	orb.fill_top_color = top
	orb.ghost_color = ghost
	orb.pulse_when_low = pulse
	return orb


func _make_slot(kind: String, key_text: String, slot_name: String,
		cost_text: String, locked: bool = false) -> AbilitySlot:
	var slot := AbilitySlot.new()
	slot.set_slot(kind, key_text, slot_name, cost_text)
	if locked:
		slot.set_locked(true)
	return slot


func _build_bottom_bar() -> void:
	## Unico contenedor inferior centrado: orbe vida | habilidades |
	## orbe Guardia. Al vivir en el mismo HBox, jamas se solapa con
	## nada a ninguna resolucion (docs/23 UI-01/02).
	var root := _margins(10, 8, 10, 10)
	root.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	root.grow_horizontal = Control.GROW_DIRECTION_BOTH
	root.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(root)
	var panel := _panel()
	root.add_child(panel)
	var inner := _margins(14, 10, 14, 10)
	panel.add_child(inner)
	var row := _hbox(16)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	inner.add_child(row)

	_life_orb = _make_orb(
		TEX_ORB_LIFE, 0.8,
		Color(0.52, 0.1, 0.12), Color(0.85, 0.35, 0.28, 0.9),
		Color(0.92, 0.58, 0.42, 0.65), true
	)
	row.add_child(_life_orb)

	var abilities := _hbox(8)
	row.add_child(abilities)
	_slot_basic = _make_slot("basic", "LMB", "Básico", "")
	_slot_estocada = _make_slot("estocada", "Q", "Estocada", "")
	_slot_sweep = _make_slot("barrido", "—", "Barrido", "", true)
	_slot_wall = _make_slot("muro", "—", "Muro Andante", "", true)
	_slot_dodge = _make_slot("dodge", "Shift", "Esquiva", "")
	abilities.add_child(_slot_basic)
	abilities.add_child(_slot_estocada)
	abilities.add_child(_slot_sweep)
	abilities.add_child(_slot_wall)
	abilities.add_child(_slot_dodge)

	_guard_orb = _make_orb(
		TEX_ORB_GUARD, 0.77,
		Color(0.07, 0.48, 0.5), Color(0.4, 0.88, 0.82, 0.9),
		Color(0.72, 0.95, 0.9, 0.55), false
	)
	row.add_child(_guard_orb)


func _build_message() -> void:
	_message_label = _label("", 19, COLOR_IVORY)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_message_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_message_label.offset_left = -320.0
	_message_label.offset_right = 320.0
	# Bajo la franja superior (panel slim): ya no comparte fila
	# con el objetivo ni con la barra de jefe reservada.
	_message_label.offset_top = 190.0
	_message_label.offset_bottom = 220.0
	_message_label.modulate.a = 0.0
	add_child(_message_label)


func _build_death_overlay() -> void:
	_death_overlay = CenterContainer.new()
	_death_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_death_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_death_overlay)
	var panel := _panel()
	_death_overlay.add_child(panel)
	var inner := _margins(22, 16, 22, 16)
	panel.add_child(inner)
	var box := _vbox(6)
	inner.add_child(box)
	# Retrato generado del Custodio (docs/23 ronda 2, imagen 9/10).
	var portrait := TextureRect.new()
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.texture = TEX_PORTRAIT
	portrait.custom_minimum_size = Vector2(84, 84)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.expansion_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.add_child(portrait)
	var title := _label("HAS CAÍDO", 30, Color(0.88, 0.55, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var sub := _label("Reapareciendo en el refugio...", 15, COLOR_IVORY)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	_death_overlay.visible = false


# ---------------------------------------------------------------- refresh

func _refresh() -> void:
	if _player == null or _player.health == null:
		return
	var health := _player.health
	var hp_frac := clampf(health.current_hp / maxf(health.max_hp, 1.0), 0.0, 1.0)
	_life_orb.set_frac(hp_frac)
	_life_orb.set_value_text(
		"%d/%d" % [int(round(health.current_hp)), int(health.max_hp)]
	)

	var guard_max := 100.0
	if _player.guard != null:
		guard_max = _player.guard.max_value
	var guard_value := _player.get_guard_value()
	_guard_orb.set_frac(clampf(guard_value / maxf(guard_max, 1.0), 0.0, 1.0))
	_guard_orb.set_value_text(
		"%d/%d" % [int(round(guard_value)), int(guard_max)]
	)

	if not _slot_texts_ready:
		_fill_slot_texts()

	var alive := _player.is_alive()
	_slot_basic.set_state(
		_player.get_cooldown_remaining("ataque_basico"),
		_skill_cooldown("basic", 0.38), alive
	)
	_slot_estocada.set_state(
		_player.get_cooldown_remaining("estocada_de_ancla"),
		_skill_cooldown("estocada", 0.45), alive
	)
	_slot_dodge.set_state(
		_player.get_cooldown_remaining("dodge"),
		PlayerController.DODGE_COOLDOWN_SEC, alive
	)
	# VS-02 sin implementar: siempre bloqueados, nunca "listos".
	_slot_sweep.set_state(0.0, 1.0, false)
	_slot_wall.set_state(0.0, 1.0, false)


func _skill_cooldown(slot: String, fallback: float) -> float:
	var def: Dictionary = _player.loadout.get(slot, {})
	return float(def.get("cooldown_sec", fallback))


func _fill_slot_texts() -> void:
	_slot_texts_ready = true
	_slot_basic.set_slot("basic", "LMB", "Básico", _effect_text("basic"))
	_slot_estocada.set_slot("estocada", "Q", "Estocada", _effect_text("estocada"))
	_slot_dodge.set_slot("dodge", "Shift", "Esquiva", "")


func _effect_text(slot: String) -> String:
	## Coste o ganancia de Guardia segun la definicion real de datos.
	var def: Dictionary = _player.loadout.get(slot, {})
	var cost := float(def.get("resource_cost", 0.0))
	if cost > 0.0:
		return "-%dG" % int(cost)
	var gain := float(def.get("resource_gain", 0.0))
	if gain > 0.0:
		return "+%dG" % int(gain)
	return ""
