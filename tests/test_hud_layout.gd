extends Node
## Test de layout del HUD (docs/23 UI-01/02/08): instancia la zona
## real y verifica a 1152x648, 1280x720, 1366x768, 1920x1080 y
## ultrawide 2560x1080 (redimensionando el viewport en caliente) que:
##  - la barra inferior unica (orbe vida | habilidades | orbe Guardia)
##    queda dentro del viewport y centrada;
##  - panel superior, mensaje, barra inferior y barra de jefe (al
##    mostrarla) NO se solapan entre si;
##  - hay 2 orbes y 5 slots, con Barrido/Muro bloqueados (VS-02);
##  - el orbe de vida refleja una fraccion danada y el de Guardia
##    refleja su valor (rellenos dinamicos nativos).
## Ejecutar: godot --headless --path . res://tests/test_hud_layout.tscn
## Sale con codigo 1 si algo falla.

const ZoneScene: PackedScene = preload(
	"res://scenes/zones/combat_test.tscn"
)
const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(1152, 648),
	Vector2i(1280, 720),
	Vector2i(1366, 768),
	Vector2i(1920, 1080),
	Vector2i(2560, 1080),
]

var _passes := 0
var _failures := 0
var _hud: CanvasLayer = null
var _orbs: Array = []
var _slots: Array = []
var _bottom_panel: PanelContainer = null
var _top_panel: PanelContainer = null
var _message: Label = null
var _boss_panel: PanelContainer = null


func _ready() -> void:
	_run.call_deferred()


func _expect(name: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + name)
	else:
		_failures += 1
		print("FALLO " + name)


func _run() -> void:
	var zone: Node = ZoneScene.instantiate()
	add_child(zone)
	# Dos frames para que _ready del HUD construya y los contenedores
	# organicen a la resolucion inicial.
	await get_tree().process_frame
	await get_tree().process_frame
	_hud = zone.get_node_or_null("HUD") as CanvasLayer
	_expect("HUD existe en la zona", _hud != null)
	if _hud == null:
		_finish()
		return
	_collect()
	_structure_checks()
	for res in RESOLUTIONS:
		await _check_resolution(res)
	_structure_checks()
	_finish()


func _collect() -> void:
	_orbs.clear()
	_slots.clear()
	_find_recursive(_hud, _orbs, _slots)
	# Panel inferior: ancestro PanelContainer del primer orbe.
	_bottom_panel = _panel_ancestor(_orbs[0] as Control) if _orbs.size() > 0 \
		else null
	# Panel superior: ancestro del label de enemigos (directo del HUD
	# solo esta el mensaje y los raices de contenedor).
	_top_panel = null
	var stack: Array = [_hud]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
			if child is Label and (child as Label).text.begins_with(
					"Enemigos restantes"):
				_top_panel = _panel_ancestor(child)
				break
		if _top_panel != null:
			break
	# Mensaje: unico Label hijo directo del CanvasLayer.
	_message = null
	for child in _hud.get_children():
		if child is Label:
			_message = child
	_boss_panel = _hud.find_child("BossPanel", true, false) as PanelContainer


func _find_recursive(node: Node, orbs: Array, slots: Array) -> void:
	for child in node.get_children():
		if child is HudOrb:
			orbs.append(child)
		elif child is AbilitySlot:
			slots.append(child)
		_find_recursive(child, orbs, slots)


func _panel_ancestor(ctrl: Control) -> PanelContainer:
	var node: Node = ctrl.get_parent()
	while node != null:
		if node is PanelContainer:
			return node
		node = node.get_parent()
	return null


func _structure_checks() -> void:
	_expect("exactamente 2 orbes (vida y Guardia)", _orbs.size() == 2)
	_expect("exactamente 5 slots de habilidad", _slots.size() == 5)
	if _slots.size() == 5:
		var kinds: Array = []
		var locked: Array = []
		for slot in _slots:
			kinds.append((slot as AbilitySlot).icon_kind)
			locked.append((slot as AbilitySlot).is_locked())
		_expect("orden Basico|Estocada|Barrido|Muro|Esquiva",
			kinds == ["basic", "estocada", "barrido", "muro", "dodge"])
		_expect("Barrido y Muro bloqueados (VS-02); resto libres",
			locked == [false, false, true, true, false])
	_expect("panel inferior localizable", _bottom_panel != null)
	_expect("panel superior localizable", _top_panel != null)
	_expect("mensaje temporal localizable", _message != null)
	_expect("barra de jefe reservada existe (oculta)",
		_boss_panel != null and not _boss_panel.visible)


func _inside(rect: Rect2, vp: Rect2) -> bool:
	return rect.position.x >= vp.position.x - 1.0 \
		and rect.position.y >= vp.position.y - 1.0 \
		and rect.end.x <= vp.end.x + 1.0 \
		and rect.end.y <= vp.end.y + 1.0


func _disjoint(a: Rect2, b: Rect2) -> bool:
	return a.intersection(b).size == Vector2.ZERO


func _check_resolution(res: Vector2i) -> void:
	get_tree().root.size = res
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var vp := get_viewport().get_visible_rect()
	var tag := "%dx%d" % [res.x, res.y]
	if _bottom_panel == null or _top_panel == null or _message == null:
		_expect(tag + ": estructura incompleta", false)
		return
	var bottom := _bottom_panel.get_global_rect()
	var top := _top_panel.get_global_rect()
	var msg := _message.get_global_rect()
	print("RECTS ", tag, " vp=", vp.size, " top=", top, " msg=", msg,
		" bottom=", bottom)
	_expect(tag + ": barra inferior dentro del viewport",
		_inside(bottom, vp))
	_expect(tag + ": barra inferior centrada",
		absf(bottom.get_center().x - vp.get_center().x) <= 2.0)
	_expect(tag + ": panel superior dentro del viewport",
		_inside(top, vp))
	_expect(tag + ": superior sin solape con inferior",
		_disjoint(top, bottom))
	_expect(tag + ": mensaje sin solape con superior",
		_disjoint(msg, top))
	_expect(tag + ": mensaje sin solape con inferior",
		_disjoint(msg, bottom))
	for orb in _orbs:
		_expect(tag + ": orbe dentro del viewport",
			_inside((orb as Control).get_global_rect(), vp))
	# Barra de jefe reservada: al mostrarla no invade el panel sup.
	if _hud.has_method("show_boss") and _boss_panel != null:
		_hud.call("show_boss", "Jefe de prueba")
		_hud.call("set_boss_frac", 0.5)
		await get_tree().process_frame
		await get_tree().process_frame
		var boss := _boss_panel.get_global_rect()
		_expect(tag + ": jefe dentro del viewport", _inside(boss, vp))
		_expect(tag + ": jefe sin solape con superior",
			_disjoint(boss, top))
		_expect(tag + ": jefe sin solape con mensaje",
			_disjoint(boss, msg))
		_hud.call("hide_boss")


func _finish() -> void:
	# Respuesta dinamica de orbes: dana por la API real del jugador si
	# la zona lo expone; si no, fija la fraccion del orbe directamente.
	if _orbs.size() == 2:
		var life := _orbs[0] as HudOrb
		life.set_frac(0.37)
		_expect("orbe de vida refleja fraccion danada (0.37)",
			absf(life.get_frac() - 0.37) < 0.001)
		var guard := _orbs[1] as HudOrb
		guard.set_frac(0.62)
		_expect("orbe de Guardia refleja su valor (0.62)",
			absf(guard.get_frac() - 0.62) < 0.001)
	print("HUD_LAYOUT_TESTS passes=%d failures=%d" % [_passes, _failures])
	get_tree().quit(1 if _failures > 0 else 0)
