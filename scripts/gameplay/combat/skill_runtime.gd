class_name SkillRuntime
extends RefCounted
## Estado de UN cast (VS-01, docs/19 §10). Se crea al ejecutar y se
## descarta al terminar: ningun estado de cast vive en el actor.
##
## El registro de golpeados garantiza que un mismo cast nunca golpea dos
## veces al mismo objetivo (clave para patrones persistentes y para que
## la muerte de un objetivo a mitad de cast no duplique efectos).
## El presupuesto de triggers acota reacciones encadenadas (docs/05 §5).

var caster: Object = null
var ability_def: Dictionary = {}
var ability_id: String = ""
var origin: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.RIGHT
var stats_snapshot: CombatStats = null
var context: DamageContext = null
var trigger_budget: int = 16
var triggers_used: int = 0
var finished: bool = false

var _hit_ids: Dictionary = {}


func _init(
	p_caster: Object = null,
	p_def: Dictionary = {},
	p_origin: Vector2 = Vector2.ZERO,
	p_direction: Vector2 = Vector2.RIGHT,
	p_stats: CombatStats = null,
	p_context: DamageContext = null
) -> void:
	caster = p_caster
	ability_def = p_def
	ability_id = str(p_def.get("id", ""))
	origin = p_origin
	direction = p_direction.normalized() if p_direction.length() > 0.0001 else Vector2.RIGHT
	stats_snapshot = p_stats.clone() if p_stats != null else null
	context = p_context


func mark_hit(target_id: String) -> bool:
	## true solo la primera vez que este cast toca a ese objetivo.
	if _hit_ids.has(target_id):
		return false
	_hit_ids[target_id] = true
	return true


func has_hit(target_id: String) -> bool:
	return _hit_ids.has(target_id)


func hit_count() -> int:
	return _hit_ids.size()


func consume_trigger() -> bool:
	if triggers_used >= trigger_budget:
		return false
	triggers_used += 1
	return true
