class_name PlayerController
extends CharacterBody2D
## Custodio de la slice (VS-01, docs/19 §5): movimiento WASD en 8
## direcciones sin depender del cursor, apuntado continuo al cursor,
## ataque basico (LMB), Estocada de Ancla (Q), esquiva (Shift/Space) con
## i-frames propios y Guardia como recurso de clase.
##
## La velocidad diagonal se normaliza (nunca supera la cardinal), la
## esquiva usa move_and_collide (no atraviesa paredes) y no hay ninguna
## escala de tiempo global. Mover y apuntar son independientes.

signal player_died
signal attack_performed(results: Array)
signal dodge_performed

const DODGE_COOLDOWN_ID := "dodge"
const DODGE_DISTANCE := 120.0
const DODGE_DURATION := 0.16
const DODGE_IFRAMES := 0.18
const DODGE_COOLDOWN_SEC := 2.5
const CAMERA_LOOKAHEAD_MAX := 60.0

@export var speed_px_per_sec: float = 220.0

var facing_dir: Vector2 = Vector2.RIGHT
var stats: CombatStats = null
var guard: GuardResource = null
var loadout: Dictionary = {}  # "basic" / "estocada" -> definicion (Dictionary)
var attack_flash: float = 0.0
var last_cast_range: float = 70.0
var last_cast_arc: float = 80.0
var hurt_flash: float = 0.0

var _dodge_dash := DashPatternExecutor.new()
var _last_hp: float = -1.0

@onready var health: HealthComponent = $HealthComponent
@onready var skill_controller: SkillController = $SkillController
@onready var status_controller: StatusController = $StatusController
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var visual: Node2D = $Visual
@onready var camera: Camera2D = $Camera2D


static func compute_velocity(input_dir: Vector2, speed: float) -> Vector2:
	if input_dir.length() <= 0.0001:
		return Vector2.ZERO
	return input_dir.normalized() * speed


func _ready() -> void:
	add_to_group("player")
	_ensure_default_actions()
	stats = CombatStats.player_base(1)
	guard = GuardResource.new()
	guard.max_value = stats.resource_max
	health.setup(stats.max_hp)
	_last_hp = stats.max_hp
	skill_controller.setup(stats, guard)
	skill_controller.own_team = "player"
	skill_controller.target_team = "enemy"
	hurtbox.setup("player", 14.0, health, stats, "player")
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)
	_load_definitions()


func _physics_process(delta: float) -> void:
	if health == null or not health.is_alive():
		velocity = Vector2.ZERO
		return
	_update_facing()
	var input_dir := Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	if Input.is_action_just_pressed("dodge"):
		try_dodge(input_dir)
	if Input.is_action_just_pressed("basic_attack"):
		try_cast_slot("basic")
	if Input.is_action_just_pressed("skill_estocada"):
		try_cast_slot("estocada")
	if _dodge_dash.active:
		_dodge_dash.tick(delta)
		velocity = Vector2.ZERO
	else:
		velocity = compute_velocity(input_dir, speed_px_per_sec)
		move_and_slide()
	_update_camera(delta)
	if attack_flash > 0.0:
		attack_flash = maxf(attack_flash - delta, 0.0)
	if hurt_flash > 0.0:
		hurt_flash = maxf(hurt_flash - delta, 0.0)
	if attack_flash > 0.0 or hurt_flash > 0.0:
		visual.queue_redraw()


func _update_facing() -> void:
	# Apuntado continuo al cursor en coordenadas del mundo (la camara ya
	# esta aplicada por get_global_mouse_position). Sin snap a 8 dirs.
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length() > 2.0:
		facing_dir = to_mouse.normalized()
	visual.rotation = facing_dir.angle()


func _update_camera(delta: float) -> void:
	if camera == null:
		return
	# Anticipacion hacia el cursor acotada a 60 px (docs/19 §11).
	var to_mouse := get_global_mouse_position() - global_position
	var target_offset := to_mouse.limit_length(CAMERA_LOOKAHEAD_MAX * 2.0) * 0.5
	camera.offset = camera.offset.lerp(target_offset, minf(1.0, delta * 6.0))


func try_cast_slot(slot: String) -> Array:
	var def: Dictionary = loadout.get(slot, {})
	if def.is_empty() or health == null or not health.is_alive():
		return []
	skill_controller.blocked = false
	var will_cast := bool(skill_controller.can_cast(def).get("ok", false))
	var results := skill_controller.try_cast_ability(
		def, global_position, facing_dir, skill_controller.collect_hurtbox_dicts()
	)
	if will_cast:
		attack_flash = 0.14
		last_cast_range = float(def.get("range", 70.0))
		last_cast_arc = float(def.get("arc_degrees", 80.0))
		visual.queue_redraw()
		attack_performed.emit(results)
	return results


func try_dodge(input_dir: Vector2) -> bool:
	if health == null or not health.is_alive():
		return false
	if not skill_controller.cooldowns.is_ready(DODGE_COOLDOWN_ID):
		return false
	var dir := input_dir
	if dir.length() <= 0.1:
		dir = facing_dir
	_dodge_dash.begin(self, dir, DODGE_DISTANCE, DODGE_DURATION)
	health.set_invulnerable(DODGE_IFRAMES)
	skill_controller.cooldowns.start(DODGE_COOLDOWN_ID, DODGE_COOLDOWN_SEC)
	dodge_performed.emit()
	return true


func is_alive() -> bool:
	return health != null and health.is_alive()


func get_cooldown_remaining(cooldown_id: String) -> float:
	if skill_controller == null:
		return 0.0
	return skill_controller.cooldowns.remaining(cooldown_id)


func get_guard_value() -> float:
	return guard.value if guard != null else 0.0


func respawn_at(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	_dodge_dash.cancel()
	attack_flash = 0.0
	hurt_flash = 0.0
	if guard != null:
		guard.reset_all()
	if skill_controller != null:
		skill_controller.cooldowns.clear_all()
	health.full_restore()
	_last_hp = health.current_hp
	visual.queue_redraw()


func _on_health_changed(current_hp: float, _maximum_hp: float) -> void:
	if _last_hp >= 0.0 and current_hp < _last_hp:
		hurt_flash = 0.18
		visual.queue_redraw()
	_last_hp = current_hp


func _on_died() -> void:
	_dodge_dash.cancel()
	visual.queue_redraw()
	player_died.emit()


func _load_definitions() -> void:
	for pair in [["basic", "ataque_basico"], ["estocada", "estocada_de_ancla"]]:
		var def := _get_skill_def(str(pair[1]))
		if not def.is_empty():
			loadout[str(pair[0])] = def


func _get_skill_def(skill_id: String) -> Dictionary:
	var registry := get_node_or_null("/root/ContentRegistry")
	if registry != null and registry.has_method("get_skill"):
		var from_registry: Dictionary = registry.call("get_skill", skill_id)
		if not from_registry.is_empty():
			return from_registry
	var path := "res://data/skills/%s.json" % skill_id
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				return parsed
	return {}


static func _ensure_default_actions() -> void:
	## Garantiza las acciones de combate aunque el InputMap del proyecto
	## no se haya re-guardado en el editor (mismo patron que PRE-03).
	## No pisa remapeos del jugador. El raton se registra aqui porque
	## serializar InputEventMouseButton a mano en project.godot es fragil.
	var key_bindings := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"skill_estocada": [KEY_Q],
		"dodge": [KEY_SHIFT, KEY_SPACE],
	}
	for action in key_bindings.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		if InputMap.action_get_events(action).is_empty():
			for keycode in key_bindings[action]:
				var event := InputEventKey.new()
				event.physical_keycode = keycode
				InputMap.action_add_event(action, event)
	if not InputMap.has_action("basic_attack"):
		InputMap.add_action("basic_attack")
	if InputMap.action_get_events("basic_attack").is_empty():
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("basic_attack", click)
