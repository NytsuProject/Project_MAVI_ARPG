class_name CombatHUD
extends CanvasLayer
## HUD de la zona de combate rediseñado (docs/21 §6): fantasía oscura
## marítima (grafito azulado, bronce envejecido, marfil, turquesa
## nácar). TODO el layout usa MarginContainer/PanelContainer/HBox/
## VBox/CenterContainer con anchors y size flags: ninguna posicion
## absoluta por etiqueta, asi que no hay solapes a 1152x648, 1280x720,
## 1366x768, 1920x1080 ni ultrawide.
##
## Zonas: arriba-izquierda objetivo/enemigos; abajo-izquierda panel
## del personaje (vida y Guardia con fondo/borde/relleno/numeros);
## abajo-centro barra de habilidades (basico, Estocada, esquiva; los
## slots de Barrido/Muro son VS-02 y aun no existen); arriba-centro
## mensajes temporales. Sin logica de juego: lee estado cada frame de
## fisica y pinta. La instrumentacion PRE-02 vive fuera (oculta).

const COLOR_IVORY := Color(0.92, 0.89, 0.8)
const COLOR_DIM := Color(0.72, 0.7, 0.64)
const COLOR_BRONZE := Color(0.55, 0.42, 0.25)
const COLOR_HP := Color(0.62, 0.25, 0.2)
const COLOR_GUARD := Color(0.78, 0.6, 0.32)
const PANEL_TEX: Texture2D = preload(
	"res://assets/art/ui/panel_frame.png"
)

var _player: PlayerController = null
var _enemies_label: Label = null
var _hp_bar: StatBar = null
var _hp_label: Label = null
var _guard_bar: StatBar = null
var _guard_label: Label = null
var _slot_basic: AbilitySlot = null
var _slot_estocada: AbilitySlot = null
var _slot_dodge: AbilitySlot = null
var _message_label: Label = null
var _message_timer: float = 0.0
var _death_overlay: CenterContainer = null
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


func _physics_process(_delta: float) -> void:
	_refresh()


func _process(delta: float) -> void:
	if _message_label == null or _message_timer <= 0.0:
		return
	_message_timer = maxf(_message_timer - delta, 0.0)
	_message_label.modulate.a = clampf(_message_timer / 0.6, 0.0, 1.0)


# ------------------------------------------------------------------ build

func _panel_style() -> StyleBoxTexture:
	## Marco generado (docs/22 ART-04): piedra oscura con esquinas de
	## bronce; el centro queda libre para el texto nativo. Nine-slice
	## 50/48 = margen transparente del lienzo (12/10) + grosor del marco.
	var style := StyleBoxTexture.new()
	style.texture = PANEL_TEX
	style.nine_slice_left = 50
	style.nine_slice_right = 50
	style.nine_slice_top = 48
	style.nine_slice_bottom = 48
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


func _spacer() -> Control:
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return spacer


func _bar_row(title: String, bar_width: float, bar_height: float,
		fill_color: Color) -> Array:
	## Fila titulo+numeros sobre barra: devuelve [vbox, numbers, bar].
	var box := _vbox(3)
	var head := _hbox(6)
	head.add_child(_label(title, 12, COLOR_DIM))
	head.add_child(_spacer())
	var numbers := _label("0/0", 14, COLOR_IVORY)
	head.add_child(numbers)
	box.add_child(head)
	var bar := StatBar.new()
	bar.custom_minimum_size = Vector2(bar_width, bar_height)
	bar.set_fill_color(fill_color)
	box.add_child(bar)
	return [box, numbers, bar]


func _build() -> void:
	_build_top_left()
	_build_bottom_left()
	_build_ability_bar()
	_build_message()
	_build_death_overlay()


func _build_top_left() -> void:
	var root := _margins(12, 12, 12, 12)
	root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	add_child(root)
	var panel := _panel()
	root.add_child(panel)
	var inner := _margins(10, 8, 10, 8)
	panel.add_child(inner)
	var box := _vbox(2)
	inner.add_child(box)
	box.add_child(_label("Objetivo: despeja la zona de combate", 15, COLOR_IVORY))
	_enemies_label = _label("Enemigos restantes: ?", 15, COLOR_IVORY)
	box.add_child(_enemies_label)


func _build_bottom_left() -> void:
	var root := _margins(12, 0, 12, 12)
	root.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	root.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(root)
	var panel := _panel()
	root.add_child(panel)
	var inner := _margins(12, 10, 12, 10)
	panel.add_child(inner)
	var box := _vbox(6)
	inner.add_child(box)

	var hp_row := _bar_row("VIDA", 260.0, 16.0, COLOR_HP)
	_hp_label = hp_row[1]
	_hp_bar = hp_row[2]
	box.add_child(hp_row[0])

	var guard_row := _bar_row("GUARDIA", 260.0, 11.0, COLOR_GUARD)
	_guard_label = guard_row[1]
	_guard_bar = guard_row[2]
	box.add_child(guard_row[0])

	var hint := _label(
		"WASD mover · Ratón apuntar · LMB básico · Q Estocada · Shift/Espacio esquivar",
		12, COLOR_DIM
	)
	box.add_child(hint)


func _build_ability_bar() -> void:
	var root := CenterContainer.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	root.grow_horizontal = Control.GROW_DIRECTION_BOTH
	root.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_theme_constant_override("margin_bottom", 0)
	add_child(root)
	var panel := _panel()
	root.add_child(panel)
	var inner := _margins(8, 8, 8, 6)
	panel.add_child(inner)
	var row := _hbox(8)
	inner.add_child(row)
	_slot_basic = _make_slot("basic", "LMB", "Básico", "")
	_slot_estocada = _make_slot("estocada", "Q", "Estocada", "")
	_slot_dodge = _make_slot("dodge", "Shift", "Esquiva", "")
	row.add_child(_slot_basic)
	row.add_child(_slot_estocada)
	row.add_child(_slot_dodge)


func _make_slot(kind: String, key_text: String, slot_name: String,
		cost_text: String) -> AbilitySlot:
	var slot := AbilitySlot.new()
	slot.set_slot(kind, key_text, slot_name, cost_text)
	return slot


func _build_message() -> void:
	_message_label = _label("", 19, COLOR_IVORY)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_message_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_message_label.offset_left = -300.0
	_message_label.offset_right = 300.0
	_message_label.offset_top = 14.0
	_message_label.offset_bottom = 44.0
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
	_hp_bar.set_value_frac(hp_frac)
	_hp_label.text = "%d/%d" % [int(round(health.current_hp)), int(health.max_hp)]

	var guard_max := 100.0
	if _player.guard != null:
		guard_max = _player.guard.max_value
	var guard_value := _player.get_guard_value()
	_guard_bar.set_value_frac(clampf(guard_value / maxf(guard_max, 1.0), 0.0, 1.0))
	_guard_label.text = "%d/%d" % [int(round(guard_value)), int(guard_max)]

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
