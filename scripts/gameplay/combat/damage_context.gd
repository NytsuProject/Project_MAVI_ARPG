class_name DamageContext
extends RefCounted
## Datos ofensivos de UN cast (VS-01, docs/19 §10.1).
##
## Lo construye la fabrica desde las estadisticas del atacante + la
## definicion de habilidad (+ en VS-02: especializacion y conductos).
## Contiene SOLO datos del atacante: la defensa del objetivo se inyecta
## en cada impacto con to_request(target_stats, critical), porque un
## mismo cast puede golpear a objetivos con defensas distintas.
##
## El calculo de dano lo hace siempre DamageResolver; este contexto solo
## prepara sus entradas (porciones, conversiones, increased/more, critico).

var portions: Array = []  # [{type: String, amount: float}] tipos ORIGINALES
var conversions: Array = []  # [{from_type, to_type, fraction}]
var increased: Array = []
var more: Array = []
var increased_by_type: Dictionary = {}
var more_by_type: Dictionary = {}
var crit_chance: float = 0.0
var crit_multiplier: float = 1.5
var tags: Array = []
var trigger_budget: int = 16


static func from_ability(stats: CombatStats, ability_def: Dictionary) -> DamageContext:
	var ctx := DamageContext.new()
	if stats == null:
		return ctx
	ctx.tags = (ability_def.get("tags", []) as Array).duplicate()
	var profile: Dictionary = ability_def.get("damage_profile", {})
	var coefficient := float(profile.get("weapon_coefficient", 1.0))
	var base_damage := float(profile.get("base_damage", 0.0))
	# El plano elegible se filtra por tags de la habilidad (docs/19 §10.1):
	# en VS-01 solo entran use:attack / use:spell.
	var flat := 0.0
	if ctx.tags.has("use:attack") or ctx.tags.has("use:spell"):
		flat = stats.flat_damage
	var raw_total := base_damage + stats.weapon_damage * coefficient + flat
	var types: Array = profile.get(
		"damage_types", [{"type": "physical", "fraction": 1.0}]
	)
	for entry in types:
		if not (entry is Dictionary):
			continue
		var amount := raw_total * float(entry.get("fraction", 0.0))
		if amount > 0.0:
			ctx.portions.append(
				{"type": str(entry.get("type", "physical")), "amount": amount}
			)
	var convs: Array = profile.get("conversions", [])
	for conv in convs:
		if conv is Dictionary:
			ctx.conversions.append((conv as Dictionary).duplicate())
	ctx.crit_chance = stats.crit_chance
	ctx.crit_multiplier = stats.crit_multiplier
	return ctx


static func from_portions(p_portions: Array, p_tags: Array = []) -> DamageContext:
	## Contexto para ataques enemigos (porciones fijas de su definicion).
	var ctx := DamageContext.new()
	ctx.tags = p_tags.duplicate()
	for entry in p_portions:
		if entry is Dictionary:
			ctx.portions.append(
				{
					"type": str(entry.get("type", "physical")),
					"amount": float(entry.get("amount", 0.0)),
				}
			)
	return ctx


func roll_critical(rng: RandomNumberGenerator) -> bool:
	## Un roll por objetivo e impacto (lo llama el ejecutor por objetivo).
	if crit_chance <= 0.0:
		return false
	if crit_chance >= 1.0:
		return true
	if rng != null:
		return rng.randf() < crit_chance
	return randf() < crit_chance


func to_request(target_stats: CombatStats, critical: bool) -> Dictionary:
	## Entrada para DamageResolver con la defensa DEL OBJETIVO concreto.
	var request: Dictionary = {
		"portions": portions.duplicate(true),
		"conversions": conversions.duplicate(true),
		"increased": increased.duplicate(),
		"more": more.duplicate(),
		"increased_by_type": increased_by_type.duplicate(true),
		"more_by_type": more_by_type.duplicate(true),
		"critical": critical,
		"critical_multiplier": crit_multiplier,
	}
	if target_stats != null:
		for key in target_stats.defense_dict().keys():
			request[key] = target_stats.defense_dict()[key]
	return request
