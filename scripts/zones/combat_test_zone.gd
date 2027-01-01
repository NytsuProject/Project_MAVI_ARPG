extends "res://scripts/bootstrap/bootstrap.gd"
## Zona de pruebas VS-01 (docs/19 §12): arena cerrada con 2 Hostigadores
## y 1 Bruto, refugio a la izquierda y reaparicion sin perdida.
##
## HEREDA la sonda PRE-02 de bootstrap.gd SIN TOCAR su contrato:
## window.__nacarProbeCount, window.__nacarPlayerX/Y y el titulo
## PRE02_COUNT=n se siguen publicando igual (tools/browser_probe.py).
## Esta zona solo añade el combate encima y conserva el nodo Player.

const HOSTIGADOR_SCENE: PackedScene = preload(
	"res://scenes/actors/enemies/hostigador_sal.tscn"
)
const BRUTO_SCENE: PackedScene = preload(
	"res://scenes/actors/enemies/bruto_salitre.tscn"
)
const RESPAWN_DELAY_SEC := 0.9

var player: PlayerController = null
var enemies: Array = []

var _spawn_position := Vector2(-350, 0)
var _respawning: bool = false

@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	super._ready()  # Sonda PRE-02: persistencia + titulo + __nacar* (igual que antes).
	player = get_node_or_null("Player") as PlayerController
	if player != null:
		player.player_died.connect(_on_player_died)
		if player.skill_controller != null:
			player.skill_controller.guard_changed.connect(_on_guard_changed_for_probe)
		player.dodge_performed.connect(_on_dodge_for_probe)
		if player.health != null:
			player.health.health_changed.connect(_on_hp_for_probe)
	if hud != null and hud.has_method("bind"):
		hud.call("bind", player)
	if probe_label != null:
		probe_label.text += (
			"\nVS-01: WASD mover, raton apuntar, LMB basico, Q Estocada,"
			+ " Shift esquiva."
		)
	_spawn_enemies()


func _draw() -> void:
	# Suelo de sal provisional (paleta PRE-03) + refugio marcado.
	draw_rect(
		Rect2(-576, -316, 1152, 632), Color(0.16, 0.17, 0.15)
	)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for i in range(70):
		var pos := Vector2(
			rng.randf_range(-560.0, 560.0), rng.randf_range(-300.0, 300.0)
		)
		draw_circle(pos, rng.randf_range(6.0, 26.0), Color(0.21, 0.21, 0.18, 0.5))
	draw_rect(
		Rect2(-576, -316, 1152, 632), Color(0.45, 0.4, 0.3), false, 10.0
	)
	# Refugio: anillo del punto de reaparicion (checkpoint provisional).
	draw_arc(_spawn_position, 34.0, 0.0, TAU, 40, Color(0.5, 0.8, 0.7, 0.8), 3.0)
	draw_arc(_spawn_position, 12.0, 0.0, TAU, 24, Color(0.5, 0.8, 0.7, 0.5), 2.0)


func alive_enemy_count() -> int:
	var count := 0
	for entry in enemies:
		if is_instance_valid(entry):
			var enemy := entry as EnemyController
			if enemy != null and enemy.health != null and enemy.health.is_alive():
				count += 1
	return count


func _spawn_enemies() -> void:
	var specs: Array = [
		{"scene": HOSTIGADOR_SCENE, "id": "hostigador_sal", "pos": Vector2(60, -70)},
		{"scene": HOSTIGADOR_SCENE, "id": "hostigador_sal", "pos": Vector2(190, 90)},
		{"scene": BRUTO_SCENE, "id": "bruto_salitre", "pos": Vector2(390, 0)},
	]
	for spec in specs:
		var def := _load_enemy_def(str(spec["id"]))
		var enemy := (spec["scene"] as PackedScene).instantiate() as EnemyController
		if enemy == null:
			continue
		enemy.setup(def)
		enemy.position = spec["pos"]
		add_child(enemy)
		enemy.died.connect(_on_enemy_died)
		enemies.append(enemy)
	_update_hud_counts()


func _load_enemy_def(enemy_id: String) -> Dictionary:
	var registry := get_node_or_null("/root/ContentRegistry")
	if registry != null and registry.has_method("get_enemy"):
		var from_registry: Dictionary = registry.call("get_enemy", enemy_id)
		if not from_registry.is_empty():
			return from_registry
	var path := "res://data/enemies/%s.json" % enemy_id
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				return parsed
	return {}


func _on_enemy_died(_enemy: EnemyController) -> void:
	_update_hud_counts()


func _update_hud_counts() -> void:
	if hud != null and hud.has_method("set_enemies_alive"):
		hud.call("set_enemies_alive", alive_enemy_count())


func _on_player_died() -> void:
	if _respawning:
		return
	_respawning = true
	if hud != null and hud.has_method("show_death"):
		hud.call("show_death")
	await get_tree().create_timer(RESPAWN_DELAY_SEC).timeout
	# Encuentro restaurado entero: enemigos nuevos en sus posiciones.
	for entry in enemies:
		if is_instance_valid(entry):
			(entry as Node).queue_free()
	enemies.clear()
	_spawn_enemies()
	if is_instance_valid(player):
		player.respawn_at(_spawn_position)
	if hud != null and hud.has_method("hide_death"):
		hud.call("hide_death")
	_respawning = false


func _on_guard_changed_for_probe(value: float, _maximum: float) -> void:
	# Instrumentacion web para el probe de navegador (misma familia que
	# __nacarPlayerX de la sonda PRE-02): permite verificar en navegador
	# real que el combate genera Guardia de verdad.
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__nacarGuard = %f;" % value)


func _on_dodge_for_probe() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__nacarDodges = (window.__nacarDodges || 0) + 1;")

func _on_hp_for_probe(current_hp: float, _maximum_hp: float) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__nacarPlayerHp = %f;" % current_hp)
