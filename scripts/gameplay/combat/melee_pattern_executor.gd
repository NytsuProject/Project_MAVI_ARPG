class_name MeleePatternExecutor
extends RefCounted
## Ejecutor de entregas instantaneas por forma (VS-01): sector melee/cono,
## circulo y anillo. Es LA via de impacto del jugador en VS-01 y la de los
## ataques enemigos: ambos comparten la misma consulta geometrica.
##
## Barrido de Marea (VS-02) sera otro cast con este mismo ejecutor
## (arco mayor): ningun cambio de arquitectura. Las formas persistentes
## futuras repetiran la consulta por tick contra otro SkillRuntime.
##
## Flujo por objetivo (docs/19 §10.2): roll de critico propio -> peticion
## con la defensa DE ESE objetivo -> DamageResolver -> salud -> stagger.
## Si un objetivo muere a mitad de la resolucion, los demas se resuelven
## igualmente y el muerto no recibe nada mas (mark_hit + is_alive).

static func collect_targets(
	origin: Vector2,
	direction: Vector2,
	range_px: float,
	arc_degrees: float,
	targets: Array,
	wanted_team: String
) -> Array:
	var out: Array = []
	for entry in targets:
		if not (entry is Dictionary):
			continue
		var target: Dictionary = entry
		if str(target.get("team", "")) != wanted_team:
			continue
		var target_health := target.get("health") as HealthComponent
		if target_health == null or not target_health.is_alive():
			continue
		var pos: Vector2 = target.get("position", Vector2.ZERO)
		var radius := float(target.get("radius", 0.0))
		if CombatGeometry.sector_touches_circle(
			origin, direction, range_px, arc_degrees, pos, radius
		):
			out.append(target)
	return out


static func collect_circle_targets(
	center: Vector2, radius_px: float, targets: Array, wanted_team: String
) -> Array:
	var out: Array = []
	for entry in targets:
		if not (entry is Dictionary):
			continue
		var target: Dictionary = entry
		if str(target.get("team", "")) != wanted_team:
			continue
		var target_health := target.get("health") as HealthComponent
		if target_health == null or not target_health.is_alive():
			continue
		var pos: Vector2 = target.get("position", Vector2.ZERO)
		if CombatGeometry.circle_touches_circle(
			center, radius_px, pos, float(target.get("radius", 0.0))
		):
			out.append(target)
	return out


static func collect_ring_targets(
	center: Vector2,
	inner_radius: float,
	outer_radius: float,
	targets: Array,
	wanted_team: String
) -> Array:
	var out: Array = []
	for entry in targets:
		if not (entry is Dictionary):
			continue
		var target: Dictionary = entry
		if str(target.get("team", "")) != wanted_team:
			continue
		var target_health := target.get("health") as HealthComponent
		if target_health == null or not target_health.is_alive():
			continue
		var pos: Vector2 = target.get("position", Vector2.ZERO)
		if CombatGeometry.ring_touches_circle(
			center, inner_radius, outer_radius, pos, float(target.get("radius", 0.0))
		):
			out.append(target)
	return out


static func execute_instant(
	runtime: SkillRuntime, targets: Array, wanted_team: String, rng: RandomNumberGenerator
) -> Array:
	var results: Array = []
	if runtime == null or runtime.context == null:
		return results
	var def := runtime.ability_def
	var range_px := float(def.get("range", 70.0))
	var arc_degrees := float(def.get("arc_degrees", 80.0))
	var stagger_amount := float(def.get("stagger_amount", 0.0))
	var in_sector := collect_targets(
		runtime.origin, runtime.direction, range_px, arc_degrees, targets, wanted_team
	)
	for entry in in_sector:
		var target: Dictionary = entry
		var target_id := str(target.get("id", ""))
		if not runtime.mark_hit(target_id):
			continue
		var target_health := target.get("health") as HealthComponent
		var target_stats := target.get("stats") as CombatStats
		if target_health == null or target_stats == null:
			continue
		var critical := runtime.context.roll_critical(rng)
		var request := runtime.context.to_request(target_stats, critical)
		var resolved: Dictionary = DamageResolver.resolve_hit(request)
		var valid := bool(resolved.get("valid", false))
		var applied := 0.0
		if valid:
			applied = target_health.apply_damage(
				float(resolved.get("final_damage", 0.0)),
				float(target.get("taken_multiplier", 1.0))
			)
		if stagger_amount > 0.0 and applied > 0.0:
			var on_stagger: Variant = target.get("on_stagger")
			if on_stagger is Callable:
				(on_stagger as Callable).call(stagger_amount)
		results.append(
			{
				"target_id": target_id,
				"damage": float(resolved.get("final_damage", 0.0)) if valid else 0.0,
				"applied": applied,
				"critical": critical,
				"valid": valid,
				"died": not target_health.is_alive(),
			}
		)
	runtime.finished = true
	return results
