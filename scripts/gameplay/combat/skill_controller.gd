class_name SkillController
extends Node
## Valida y ejecuta habilidades del actor (VS-01, docs/19 §10).
##
## Responsabilidades: cooldowns y coste de recurso (sin Guard BLOCKED:
## `blocked` lo pone el dueño si muerto/pausado), construccion del
## DamageContext via fabrica, ejecucion del patron y registro de Guardia
## SOLO sobre impactos aplicados, con ICD por (fuente, objetivo).
## Ninguna habilidad calcula dano aqui: todo pasa por DamageResolver.
##
## En VS-02 esta misma clase ejecutara Barrido/Muro y compilara
## nodos/conductos en el contexto, sin cambiar su interfaz publica.

signal cast_executed(ability_id: String)
signal hits_landed(results: Array)
signal guard_changed(value: float, maximum: float)

var stats: CombatStats = null
var guard: GuardResource = null
var cooldowns: CooldownController = CooldownController.new()
var own_team: String = "player"
var target_team: String = "enemy"
var blocked: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()


func setup(p_stats: CombatStats, p_guard: GuardResource) -> void:
	stats = p_stats
	guard = p_guard
	if guard != null and not guard.changed.is_connected(_on_guard_changed):
		guard.changed.connect(_on_guard_changed)


func _on_guard_changed(value: float, maximum: float) -> void:
	guard_changed.emit(value, maximum)


func _physics_process(delta: float) -> void:
	tick_cooldowns(delta)


func tick_cooldowns(delta: float) -> void:
	cooldowns.tick(delta)
	if guard != null:
		guard.tick(delta)


func can_cast(ability_def: Dictionary) -> Dictionary:
	if ability_def.is_empty():
		return {"ok": false, "reason": "no_definition"}
	if blocked:
		return {"ok": false, "reason": "blocked"}
	var ability_id := str(ability_def.get("id", ""))
	if not cooldowns.is_ready(ability_id):
		return {
			"ok": false,
			"reason": "cooldown",
			"remaining": cooldowns.remaining(ability_id),
		}
	var cost := float(ability_def.get("resource_cost", 0.0))
	if cost > 0.0 and (guard == null or not guard.can_afford(cost)):
		return {"ok": false, "reason": "insufficient_guard"}
	return {"ok": true, "reason": ""}


func collect_hurtbox_dicts() -> Array:
	var out: Array = []
	if not is_inside_tree():
		return out
	for node in get_tree().get_nodes_in_group("hurtboxes"):
		var hurtbox := node as Hurtbox
		if hurtbox != null:
			var entry := hurtbox.to_target_dict()
			if not entry.is_empty():
				out.append(entry)
	return out


func try_cast_ability(
	ability_def: Dictionary,
	origin: Vector2,
	direction: Vector2,
	hurtbox_dicts: Array
) -> Array:
	## Ejecuta un cast instantaneo melee/sector. Devuelve los resultados
	## por objetivo (vacio si no se pudo lanzar o si no golpeo a nadie;
	## se distingue con can_cast antes de llamar).
	var check := can_cast(ability_def)
	if not bool(check.get("ok", false)) or stats == null:
		return []
	var ability_id := str(ability_def.get("id", ""))
	var context := DamageContext.from_ability(stats, ability_def)
	var runtime := SkillRuntime.new(self, ability_def, origin, direction, stats, context)
	var results := MeleePatternExecutor.execute_instant(
		runtime, hurtbox_dicts, target_team, rng
	)
	cooldowns.start(ability_id, float(ability_def.get("cooldown_sec", 0.0)))
	# Guardia: solo impactos aplicados; el ICD por (fuente, objetivo)
	# vive en GuardResource y evita duplicados del mismo cast.
	var gain_amount := float(ability_def.get("resource_gain", 0.0))
	if guard != null and gain_amount > 0.0:
		for entry in results:
			var result: Dictionary = entry
			if float(result.get("applied", 0.0)) > 0.0:
				guard.gain(ability_id, str(result.get("target_id", "")), gain_amount)
	cast_executed.emit(ability_id)
	if results.size() > 0:
		hits_landed.emit(results)
	return results
