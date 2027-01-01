class_name EnemyController
extends CharacterBody2D
## FSM enemiga reutilizable (VS-01, docs/19 §6.1):
##   Idle -> Approach -> Telegraph -> Attack -> Recovery -> ...
##   Stagger (transversal, interrumpe) y Dead (terminal).
##
## Estados y transiciones explicitos y tipados, sin framework generico.
## El telegráfico se dibuja con CombatGeometry.sector_polygon usando los
## mismos parametros (alcance/arco) que la consulta de impacto del Attack:
## el area pintada ES el area real. La consulta ocurre una sola vez, al
## entrar en Attack, y la defensa se resuelve por objetivo con
## DamageResolver (nunca hay dano calculado a mano aqui).

signal died(enemy: EnemyController)

enum State { IDLE, APPROACH, TELEGRAPH, ATTACK, RECOVERY, STAGGER, DEAD }

const STAGGER_DURATION_SEC := 1.2
const STAGGER_IMMUNE_SEC := 3.0
const STAGGER_TAKEN_MULTIPLIER := 1.25
const DEATH_FADE_SEC := 0.6
const BRUTE_TURN_LOCK_SEC := 0.3

@export var enemy_id: String = ""

var def: Dictionary = {}
var stats: CombatStats = null
var state: int = State.IDLE
var facing_dir: Vector2 = Vector2.DOWN
var state_time: float = 0.0
var stagger_meter: float = 0.0
var stagger_immune_remaining: float = 0.0
var spawn_position: Vector2 = Vector2.ZERO
var returning_to_spawn: bool = false
var target: Node2D = null

var health: HealthComponent = null
var hurtbox: Hurtbox = null
var collision_shape: CollisionShape2D = null

var _cooldowns := CooldownController.new()
var _attack_def: Dictionary = {}
var _flash: float = 0.0
var _fade_remaining: float = 0.0
var _dead_emitted: bool = false
var _body_color := Color(0.85, 0.45, 0.35)


func _ready() -> void:
	add_to_group("enemies")
	if def.is_empty() and enemy_id != "":
		def = _load_def(enemy_id)
	if not def.is_empty() and stats == null:
		_apply_def()
	spawn_position = global_position
	if health != null and not health.died.is_connected(_on_health_died):
		health.died.connect(_on_health_died)
	if health != null and not health.health_changed.is_connected(_on_health_changed):
		health.health_changed.connect(_on_health_changed)
	_resolve_target()


func setup(p_def: Dictionary) -> void:
	## Llamable antes de entrar al arbol (la zona instancia y configura).
	def = p_def.duplicate(true)
	_apply_def()


func _apply_def() -> void:
	stats = CombatStats.from_enemy_def(def)
	health = get_node_or_null("HealthComponent") as HealthComponent
	hurtbox = get_node_or_null("Hurtbox") as Hurtbox
	collision_shape = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if health != null:
		health.setup(stats.max_hp)
	if hurtbox != null:
		var unique_id := "%s_%d" % [str(def.get("id", "enemy")), get_instance_id()]
		hurtbox.setup(
			"enemy", float(def.get("radius", 14.0)), health, stats, unique_id
		)
	if collision_shape != null:
		# Forma propia por instancia: el sub recurso del .tscn se comparte.
		var shape := CircleShape2D.new()
		shape.radius = float(def.get("radius", 14.0))
		collision_shape.shape = shape
	match str(def.get("role", "")):
		"brute":
			_body_color = Color(0.75, 0.45, 0.25)
		"boss":
			_body_color = Color(0.55, 0.3, 0.55)
		_:
			_body_color = Color(0.85, 0.45, 0.35)


func _load_def(p_enemy_id: String) -> Dictionary:
	var registry := get_node_or_null("/root/ContentRegistry")
	if registry != null and registry.has_method("get_enemy"):
		var from_registry: Dictionary = registry.call("get_enemy", p_enemy_id)
		if not from_registry.is_empty():
			return from_registry
	var path := "res://data/enemies/%s.json" % p_enemy_id
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				return parsed
	return {}


func current_state_name() -> String:
	var names: Array[String] = [
		"Idle", "Approach", "Telegraph", "Attack", "Recovery", "Stagger", "Dead"
	]
	return names[clampi(state, 0, names.size() - 1)]


func reset_to_spawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	stagger_meter = 0.0
	stagger_immune_remaining = 0.0
	returning_to_spawn = false
	_dead_emitted = false
	_fade_remaining = 0.0
	modulate = Color(1, 1, 1, 1)
	_cooldowns.clear_all()
	_attack_def = {}
	if health != null:
		health.full_restore()
	_set_collision_enabled(true)
	_enter_state(State.IDLE)
	queue_redraw()


func add_stagger(amount: float) -> void:
	## Lo llama el ejecutor de impactos del jugador (via hurtbox).
	if state == State.DEAD or amount <= 0.0:
		return
	if stagger_immune_remaining > 0.0:
		return
	stagger_meter += amount
	var threshold := float(def.get("stagger_threshold", 0.0))
	if threshold > 0.0 and stagger_meter >= threshold:
		stagger_meter = 0.0
		_enter_state(State.STAGGER)


func _enter_state(new_state: int) -> void:
	state = new_state
	state_time = 0.0
	if new_state == State.ATTACK:
		_execute_attack()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if stats == null or health == null:
		return
	_cooldowns.tick(delta)
	if stagger_immune_remaining > 0.0:
		stagger_immune_remaining = maxf(stagger_immune_remaining - delta, 0.0)
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
	if hurtbox != null:
		hurtbox.taken_multiplier = (
			STAGGER_TAKEN_MULTIPLIER if state == State.STAGGER else 1.0
		)
	if state == State.DEAD:
		_fade_remaining -= delta
		modulate.a = clampf(_fade_remaining / DEATH_FADE_SEC, 0.0, 1.0)
		if _fade_remaining <= 0.0:
			queue_free()
		return
	state_time += delta
	_resolve_target()
	match state:
		State.IDLE:
			_update_idle()
		State.APPROACH:
			_update_approach()
		State.TELEGRAPH:
			_update_telegraph()
		State.ATTACK:
			if state_time >= float(_attack_def.get("strike_sec", 0.15)):
				_enter_state(State.RECOVERY)
		State.RECOVERY:
			if state_time >= float(_attack_def.get("recovery_sec", 0.7)):
				_decide_next()
		State.STAGGER:
			if state_time >= STAGGER_DURATION_SEC:
				stagger_immune_remaining = STAGGER_IMMUNE_SEC
				_decide_next()
	queue_redraw()


func _update_idle() -> void:
	if returning_to_spawn:
		_move_toward(spawn_position, stats.move_speed)
		if global_position.distance_to(spawn_position) < 4.0:
			returning_to_spawn = false
			health.full_restore()
			stagger_meter = 0.0
			_cooldowns.clear_all()
			velocity = Vector2.ZERO
		return
	velocity = Vector2.ZERO
	_face_target()
	if _player_in_aggro():
		_enter_state(State.APPROACH)


func _update_approach() -> void:
	if not _target_alive():
		velocity = Vector2.ZERO
		_enter_state(State.IDLE)
		return
	var dist := global_position.distance_to(target.global_position)
	if dist > _ai_value("leash_range", 620.0):
		returning_to_spawn = true
		velocity = Vector2.ZERO
		_enter_state(State.IDLE)
		return
	_face_target()
	var stop_range := _ai_value("attack_range", 46.0)
	if dist > stop_range:
		_move_toward(target.global_position, stats.move_speed)
		return
	velocity = Vector2.ZERO
	var attack := _pick_attack(dist)
	if not attack.is_empty():
		_begin_telegraph(attack)


func _update_telegraph() -> void:
	# El Bruto compromete su direccion a los 0,3 s; el Hostigador puede
	# seguir girando durante todo su telegráfico (0,45 s).
	if state_time <= _turn_lock_sec():
		_face_target()
	if state_time >= float(_attack_def.get("telegraph_sec", 0.45)):
		_enter_state(State.ATTACK)


func _decide_next() -> void:
	if not _target_alive():
		_enter_state(State.IDLE)
		return
	var dist := global_position.distance_to(target.global_position)
	if dist > _ai_value("leash_range", 620.0):
		returning_to_spawn = true
		_enter_state(State.IDLE)
		return
	var attack := _pick_attack(dist)
	if not attack.is_empty():
		_begin_telegraph(attack)
	else:
		_enter_state(State.APPROACH)


func _begin_telegraph(attack: Dictionary) -> void:
	_attack_def = attack
	_enter_state(State.TELEGRAPH)


func _execute_attack() -> void:
	## Una sola consulta por ataque, con la geometria del telegráfico.
	if _attack_def.is_empty():
		return
	_cooldowns.start(
		str(_attack_def.get("id", "")),
		float(_attack_def.get("cooldown_sec", 0.0))
	)
	var targets := _collect_hurtbox_dicts()
	var shape := str(_attack_def.get("shape", "melee_sector"))
	var hit_dicts: Array = []
	match shape:
		"area_circle":
			hit_dicts = MeleePatternExecutor.collect_circle_targets(
				global_position,
				float(_attack_def.get("range", 60.0)),
				targets,
				"player"
			)
		"area_ring":
			hit_dicts = MeleePatternExecutor.collect_ring_targets(
				global_position,
				float(_attack_def.get("inner_radius", 0.0)),
				float(_attack_def.get("range", 60.0)),
				targets,
				"player"
			)
		_:
			hit_dicts = MeleePatternExecutor.collect_targets(
				global_position,
				facing_dir,
				float(_attack_def.get("range", 48.0)),
				float(_attack_def.get("arc_degrees", 90.0)),
				targets,
				"player"
			)
	var context := DamageContext.from_portions(
		_attack_def.get("portions", []), ["use:attack"]
	)
	for entry in hit_dicts:
		var target_dict: Dictionary = entry
		var target_health := target_dict.get("health") as HealthComponent
		var target_stats := target_dict.get("stats") as CombatStats
		if target_health == null or target_stats == null:
			continue
		var resolved: Dictionary = DamageResolver.resolve_hit(
			context.to_request(target_stats, false)
		)
		if bool(resolved.get("valid", false)):
			target_health.apply_damage(
				float(resolved.get("final_damage", 0.0)),
				float(target_dict.get("taken_multiplier", 1.0))
			)


func _pick_attack(dist: float) -> Dictionary:
	var attacks: Array = def.get("attacks", [])
	for entry in attacks:
		if not (entry is Dictionary):
			continue
		var attack: Dictionary = entry
		if not _cooldowns.is_ready(str(attack.get("id", ""))):
			continue
		if dist <= float(attack.get("range", 0.0)) + 30.0:
			return attack
	return {}


func _turn_lock_sec() -> float:
	if str(def.get("role", "")) == "brute":
		return BRUTE_TURN_LOCK_SEC
	return float(_attack_def.get("telegraph_sec", 0.45))


func _ai_value(key: String, fallback: float) -> float:
	var ai: Dictionary = def.get("ai", {})
	return float(ai.get(key, fallback))


func _move_toward(point: Vector2, speed: float) -> void:
	var to_point := point - global_position
	if to_point.length() < 1.0:
		velocity = Vector2.ZERO
		return
	velocity = to_point.normalized() * speed
	move_and_slide()


func _face_target() -> void:
	if target == null:
		return
	var to_target := target.global_position - global_position
	if to_target.length() > 1.0:
		facing_dir = to_target.normalized()


func _resolve_target() -> void:
	if target != null or not is_inside_tree():
		return
	target = get_tree().get_first_node_in_group("player") as Node2D


func _target_alive() -> bool:
	if target == null:
		return false
	if target.has_method("is_alive"):
		return bool(target.call("is_alive"))
	return true


func _player_in_aggro() -> bool:
	if not _target_alive():
		return false
	return global_position.distance_to(target.global_position) <= _ai_value(
		"aggro_range", 420.0
	)


func _collect_hurtbox_dicts() -> Array:
	var out: Array = []
	for node in get_tree().get_nodes_in_group("hurtboxes"):
		var hurtbox_node := node as Hurtbox
		if hurtbox_node != null:
			var entry := hurtbox_node.to_target_dict()
			if not entry.is_empty():
				out.append(entry)
	return out


func _on_health_changed(_current: float, _maximum: float) -> void:
	_flash = 0.12
	queue_redraw()


func _on_health_died() -> void:
	if state == State.DEAD:
		return
	_fade_remaining = DEATH_FADE_SEC
	velocity = Vector2.ZERO
	_set_collision_enabled(false)
	_enter_state(State.DEAD)
	if not _dead_emitted:
		_dead_emitted = true
		died.emit(self)


func _set_collision_enabled(enabled: bool) -> void:
	if collision_shape != null:
		collision_shape.set_deferred("disabled", not enabled)
	if hurtbox != null:
		hurtbox.set_deferred("monitorable", enabled)


func _draw() -> void:
	if stats == null or health == null:
		return
	var radius := float(def.get("radius", 14.0))
	# Telegráfico: MISMA geometria que el impacto (sector del ataque).
	if state == State.TELEGRAPH and not _attack_def.is_empty():
		var points := CombatGeometry.sector_polygon(
			Vector2.ZERO,
			facing_dir,
			float(_attack_def.get("range", 48.0)),
			float(_attack_def.get("arc_degrees", 90.0)),
			20
		)
		draw_colored_polygon(points, Color(0.9, 0.25, 0.2, 0.35))
		var outline := PackedVector2Array(points)
		outline.append(points[0])
		draw_polyline(outline, Color(0.95, 0.45, 0.35, 0.9), 2.0)
	# Cuerpo provisional.
	var body_color := _body_color
	if _flash > 0.0:
		body_color = body_color.lerp(
			Color(1, 1, 1), clampf(_flash / 0.12, 0.0, 1.0) * 0.7
		)
	if state == State.STAGGER:
		body_color = body_color.lerp(Color(1.0, 0.9, 0.4), 0.45)
	draw_circle(Vector2.ZERO, radius, body_color)
	# Indicador de direccion.
	var tip := facing_dir * radius * 1.5
	var side := facing_dir.rotated(0.55) * radius * 0.75
	var side2 := facing_dir.rotated(-0.55) * radius * 0.75
	draw_colored_polygon(
		PackedVector2Array([tip, side, side2]), Color(0.15, 0.12, 0.1, 0.85)
	)
	# Barras: vida si esta danado; stagger si se esta llenando/lleno.
	if state != State.DEAD and health.current_hp < health.max_hp:
		_draw_bar(Vector2(-radius, -radius - 13.0), radius * 2.0, 5.0,
			health.current_hp / maxf(health.max_hp, 1.0),
			Color(0.35, 0.8, 0.4))
	var threshold := float(def.get("stagger_threshold", 0.0))
	if threshold > 0.0 and (stagger_meter > 0.0 or state == State.STAGGER):
		var frac := 1.0 if state == State.STAGGER else stagger_meter / threshold
		_draw_bar(Vector2(-radius, -radius - 6.0), radius * 2.0, 4.0, frac,
			Color(0.95, 0.8, 0.3))


func _draw_bar(pos: Vector2, width: float, height: float, frac: float,
	color: Color) -> void:
	draw_rect(Rect2(pos, Vector2(width, height)), Color(0.08, 0.08, 0.08, 0.8))
	draw_rect(
		Rect2(pos, Vector2(width * clampf(frac, 0.0, 1.0), height)), color
	)
