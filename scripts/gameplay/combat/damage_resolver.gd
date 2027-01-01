class_name DamageResolver
extends RefCounted
## PRE-04/PRE-05: resolutor puro y testeable de dano por impacto (docs/08 §2-§4).
##
## CONTRATO DE ENTRADA (v2, multiples tipos):
## - "portions": Array de {type, amount>=0} por tipo ORIGINAL. Varias entradas
##   del mismo tipo se suman. Refleja damage_types[] del esquema de habilidad.
## - Compatibilidad legacy: sin "portions" se construye una unica porcion desde
##   base_damage + weapon_damage*weapon_coefficient + flat_damage con "damage_type".
##   Si "portions" esta presente, manda y los escalares legacy se ignoran.
## - "conversions": [{from_type,to_type,fraction}] — fraction es la parte de la
##   CANTIDAD ORIGINAL de from_type que pasa a to_type (una sola vez).
## - "increased"/"more": fracciones genericas elegibles ya filtradas por tags.
## - "increased_by_type"/"more_by_type": por tipo FINAL (post-conversion).
## - "critical"/"critical_multiplier": un critico por pool final, tras more.
## - Defensa: armor/armor_k/max_armor_reduction (solo fisico);
##   resistance generica o "resistance_by_type" (solo elementales, tiene
##   prioridad la especifica), penetration o "penetration_by_type",
##   acotadas por min/max_resistance. Sin Ward (D-10).
##
## REGLAS ANTIEEXPLOIT:
## - increased se SUMA; more se MULTIPLICA. Nunca al reves.
## - Una porcion convertida NUNCA vuelve a convertirse ni re-escala como el
##   tipo original: la conversion se calcula solo desde cantidades originales
##   y el escalado especifico se aplica por tipo final. Sin doble dipping.
## - Conversiones: from!=to, pares (from,to) unicos, suma por from <= 1,
##   from debe existir como porcion original, el grafo de conversiones
##   debe ser aciclico. Fraccion fuera de (0,1] es invalida.
## - Entradas no numericas, booleanas, NaN/infinito, negativas donde no
##   proceden, tipos desconocidos o desbordamiento intermedio/final
##   (>= infinito o NaN) invalidan el resultado: valid=false,
##   final_damage=0 y errors descriptivos. Nunca dano valido desde basura.
##
## SALIDA: valid, errors, final_damage, pre_defense_damage, raw_total,
## portions_by_type (pools tras conversion), converted_by_type,
## damage_by_type (final por tipo), defense_multiplier_by_type,
## critical_applied.

const DAMAGE_TYPES: Array[String] = ["physical", "fire", "frost", "storm", "decay"]
const ELEMENTAL_TYPES: Array[String] = ["fire", "frost", "storm", "decay"]
const DEFAULT_ARMOR_REDUCTION_CAP := 0.70
const DEFAULT_MAX_RESISTANCE := 0.75
const DEFAULT_MIN_RESISTANCE := -0.50
const EPSILON := 0.000001


static func resolve_hit(request: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	var original := _original_portions(request, errors)

	var generic_increased := _fraction_array(request.get("increased", []), "increased", errors)
	var generic_more := _fraction_array(request.get("more", []), "more", errors)
	var increased_by_type := _fractions_by_type(
		request.get("increased_by_type", {}), "increased_by_type", errors
	)
	var more_by_type := _fractions_by_type(request.get("more_by_type", {}), "more_by_type", errors)

	var critical := false
	if typeof(request.get("critical", false)) == TYPE_BOOL:
		critical = bool(request.get("critical", false))
	else:
		errors.append("critical: debe ser bool")
	var critical_multiplier := _number(request, "critical_multiplier", 2.0, errors, false)
	if critical and critical_multiplier < 1.0:
		errors.append("critical_multiplier < 1.0 con critico activo")

	# --- Conversion unica desde cantidades originales ----------------------
	var conversions := _validated_conversions(request.get("conversions", []), original, errors)
	var remaining: Dictionary = original.duplicate()
	var incoming: Dictionary = {}
	for conv in conversions:
		var from_type: String = conv["from_type"]
		var to_type: String = conv["to_type"]
		var moved: float = float(original[from_type]) * float(conv["fraction"])
		remaining[from_type] = float(remaining[from_type]) - moved
		incoming[to_type] = float(incoming.get(to_type, 0.0)) + moved

	var pools: Dictionary = {}
	for key in remaining.keys():
		pools[key] = float(remaining[key]) + float(incoming.get(key, 0.0))
	for key in incoming.keys():
		if not pools.has(key):
			pools[key] = float(incoming[key])

	# --- Defensa ------------------------------------------------------------
	var armor := _number(request, "armor", 0.0, errors, false)
	var armor_k := _number(request, "armor_k", 0.0, errors, false)
	var max_armor_reduction := _number(
		request, "max_armor_reduction", DEFAULT_ARMOR_REDUCTION_CAP, errors, false
	)
	if max_armor_reduction < 0.0 or max_armor_reduction > 1.0:
		errors.append("max_armor_reduction fuera de [0,1]")
	if armor > 0.0 and armor_k <= 0.0:
		errors.append("armor > 0 requiere armor_k > 0")
	var resistance := _number(request, "resistance", 0.0, errors, true)
	var resistance_by_type := _numbers_by_elemental_type(
		request.get("resistance_by_type", {}), "resistance_by_type", errors, true
	)
	var penetration := _number(request, "penetration", 0.0, errors, false)
	var penetration_by_type := _numbers_by_elemental_type(
		request.get("penetration_by_type", {}), "penetration_by_type", errors, false
	)
	var max_resistance := _number(request, "max_resistance", DEFAULT_MAX_RESISTANCE, errors, false)
	var min_resistance := _number(request, "min_resistance", DEFAULT_MIN_RESISTANCE, errors, true)
	if min_resistance > max_resistance:
		errors.append("min_resistance > max_resistance")

	# --- Escalado por pool final y defensa ----------------------------------
	var final_damage := 0.0
	var pre_defense_damage := 0.0
	var damage_by_type: Dictionary = {}
	var defense_by_type: Dictionary = {}
	var portions_by_type: Dictionary = {}
	for key in pools.keys():
		var type_name := str(key)
		var pool_amount := float(pools[key])
		if pool_amount <= EPSILON:
			continue
		portions_by_type[type_name] = pool_amount
		var increased_sum := 0.0
		for v in generic_increased:
			increased_sum += float(v)
		for v in (increased_by_type.get(type_name, []) as Array):
			increased_sum += float(v)
		if increased_sum <= -1.0:
			errors.append("suma increased <= -100%% para " + type_name)
			continue
		var scaled := pool_amount * (1.0 + increased_sum)
		var all_more: Array = []
		all_more.append_array(generic_more)
		all_more.append_array(more_by_type.get(type_name, []) as Array)
		for m in all_more:
			scaled *= 1.0 + float(m)
		if critical:
			scaled *= critical_multiplier
		if not _is_finite(scaled):
			errors.append("desbordamiento: dano pre-defensa no finito para " + type_name)
			continue
		pre_defense_damage += scaled
		var type_resistance := float(resistance_by_type.get(type_name, resistance))
		var type_penetration := float(penetration_by_type.get(type_name, penetration))
		var defense_multiplier := _defense_multiplier(
			type_name, armor, armor_k, max_armor_reduction,
			type_resistance, type_penetration, max_resistance, min_resistance
		)
		var final_portion := scaled * defense_multiplier
		if not _is_finite(final_portion):
			errors.append("desbordamiento: dano final no finito para " + type_name)
			continue
		final_damage += final_portion
		if not _is_finite(final_damage):
			errors.append("desbordamiento: dano total no finito")
			final_damage = 0.0
			continue
		damage_by_type[type_name] = final_portion
		defense_by_type[type_name] = defense_multiplier

	var valid := errors.is_empty()
	var raw_total := 0.0
	for key in original.keys():
		raw_total += float(original[key])
	return {
		"valid": valid,
		"errors": errors,
		"final_damage": final_damage if valid else 0.0,
		"pre_defense_damage": pre_defense_damage,
		"raw_total": raw_total,
		"portions_by_type": portions_by_type,
		"converted_by_type": incoming,
		"damage_by_type": damage_by_type if valid else {},
		"defense_multiplier_by_type": defense_by_type,
		"critical_applied": critical and valid,
	}


static func _original_portions(request: Dictionary, errors: Array[String]) -> Dictionary:
	var result: Dictionary = {}
	if request.has("portions"):
		var raw: Variant = request["portions"]
		if not (raw is Array):
			errors.append("portions: debe ser un Array de {type, amount}")
			return result
		for entry in (raw as Array):
			if not (entry is Dictionary):
				errors.append("portions: entrada no es un Dictionary")
				continue
			var type_name := str(entry.get("type", ""))
			if not DAMAGE_TYPES.has(type_name):
				errors.append("portions: tipo desconocido '" + type_name + "'")
				continue
			var amount := _variant_number(entry.get("amount", NAN), "portions.amount", errors, false)
			result[type_name] = float(result.get(type_name, 0.0)) + amount
		return result
	# Ruta legacy: una unica porcion escalar.
	var base_damage := _number(request, "base_damage", 0.0, errors, false)
	var weapon_damage := _number(request, "weapon_damage", 0.0, errors, false)
	var weapon_coefficient := _number(request, "weapon_coefficient", 1.0, errors, false)
	var flat_damage := _number(request, "flat_damage", 0.0, errors, false)
	var damage_type := str(request.get("damage_type", "physical"))
	if not DAMAGE_TYPES.has(damage_type):
		errors.append("damage_type desconocido: " + damage_type)
		return result
	var amount_total := base_damage + weapon_damage * weapon_coefficient + flat_damage
	if not _is_finite(amount_total):
		errors.append("desbordamiento en dano bruto legacy")
		return result
	result[damage_type] = amount_total
	return result


static func _validated_conversions(
		value: Variant, original: Dictionary, errors: Array[String]
) -> Array:
	var result: Array = []
	if not (value is Array):
		errors.append("conversions: debe ser un Array")
		return result
	var graph: Dictionary = {}
	var seen_pairs: Dictionary = {}
	var fraction_by_from: Dictionary = {}
	for entry in (value as Array):
		if not (entry is Dictionary):
			errors.append("conversion no es un Dictionary")
			continue
		var from_type := str(entry.get("from_type", ""))
		var to_type := str(entry.get("to_type", ""))
		var fraction := _variant_number(entry.get("fraction", NAN), "conversion.fraction", errors, false)
		if not DAMAGE_TYPES.has(from_type) or not DAMAGE_TYPES.has(to_type):
			errors.append("conversion con tipo desconocido: %s -> %s" % [from_type, to_type])
			continue
		if from_type == to_type:
			errors.append("conversion del mismo tipo: " + from_type)
			continue
		if fraction <= 0.0 or fraction > 1.0:
			errors.append("conversion.fraction fuera de (0,1] para %s: %s" % [from_type, str(fraction)])
			continue
		if not original.has(from_type):
			errors.append("conversion sin porcion original de " + from_type)
			continue
		var pair_key := from_type + "->" + to_type
		if seen_pairs.has(pair_key):
			errors.append("conversion duplicada: " + pair_key)
			continue
		seen_pairs[pair_key] = true
		var from_total: float = float(fraction_by_from.get(from_type, 0.0)) + fraction
		fraction_by_from[from_type] = from_total
		if from_total > 1.0 + EPSILON:
			errors.append("fracciones de conversion de %s suman > 1" % from_type)
			continue
		if not graph.has(from_type):
			graph[from_type] = []
		(graph[from_type] as Array).append(to_type)
		result.append({"from_type": from_type, "to_type": to_type, "fraction": fraction})
	if _has_cycle(graph):
		errors.append("conversiones: el grafo contiene un ciclo")
		return []
	return result


static func _has_cycle(graph: Dictionary) -> bool:
	var state: Dictionary = {}
	for start in graph.keys():
		if _visit_for_cycle(str(start), graph, state):
			return true
	return false


static func _visit_for_cycle(node: String, graph: Dictionary, state: Dictionary) -> bool:
	var mark := int(state.get(node, 0))
	if mark == 1:
		return true
	if mark == 2:
		return false
	state[node] = 1
	for next in (graph.get(node, []) as Array):
		if _visit_for_cycle(str(next), graph, state):
			return true
	state[node] = 2
	return false


static func _defense_multiplier(
		type_name: String, armor: float, armor_k: float, max_armor_reduction: float,
		resistance: float, penetration: float, max_resistance: float, min_resistance: float
) -> float:
	if type_name == "physical":
		if armor <= 0.0 or armor_k <= 0.0:
			return 1.0
		var reduction := armor / (armor + armor_k)
		reduction = minf(reduction, max_armor_reduction)
		return 1.0 - reduction
	var effective_resistance := clampf(resistance - penetration, min_resistance, max_resistance)
	return 1.0 - effective_resistance


static func _is_finite(value: float) -> bool:
	return not is_nan(value) and not is_inf(value)


static func _number(
		request: Dictionary, key: String, default_value: float,
		errors: Array[String], allow_negative: bool
) -> float:
	return _variant_number(request.get(key, default_value), key, errors, allow_negative)


static func _variant_number(
		value: Variant, field: String, errors: Array[String], allow_negative: bool = false
) -> float:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		errors.append(field + ": no es un numero (tipo %s)" % type_string(typeof(value)))
		return 0.0
	var number := float(value)
	if is_nan(number) or is_inf(number):
		errors.append(field + ": NaN/infinito no permitido")
		return 0.0
	if not allow_negative and number < 0.0:
		errors.append(field + ": negativo no permitido: " + str(number))
	return number


static func _fraction_array(value: Variant, field: String, errors: Array[String]) -> Array:
	var result: Array = []
	if not (value is Array):
		errors.append(field + ": debe ser un Array")
		return result
	for item in (value as Array):
		if typeof(item) != TYPE_INT and typeof(item) != TYPE_FLOAT:
			errors.append(field + ": elemento no numerico")
			continue
		var number := float(item)
		if is_nan(number) or is_inf(number):
			errors.append(field + ": NaN/infinito no permitido")
			continue
		if number <= -1.0:
			errors.append(field + ": multiplicador <= -100%%")
			continue
		result.append(number)
	return result


static func _fractions_by_type(value: Variant, field: String, errors: Array[String]) -> Dictionary:
	var result: Dictionary = {}
	if not (value is Dictionary):
		errors.append(field + ": debe ser un Dictionary por tipo")
		return result
	for key in (value as Dictionary).keys():
		var type_name := str(key)
		if not DAMAGE_TYPES.has(type_name):
			errors.append(field + ": tipo desconocido " + type_name)
			continue
		result[type_name] = _fraction_array((value as Dictionary)[key], field + "." + type_name, errors)
	return result


static func _numbers_by_elemental_type(
		value: Variant, field: String, errors: Array[String], allow_negative: bool
) -> Dictionary:
	var result: Dictionary = {}
	if not (value is Dictionary):
		errors.append(field + ": debe ser un Dictionary por tipo")
		return result
	for key in (value as Dictionary).keys():
		var type_name := str(key)
		if not ELEMENTAL_TYPES.has(type_name):
			errors.append(field + ": clave no elemental '" + type_name + "'")
			continue
		result[type_name] = _variant_number(
			(value as Dictionary)[key], field + "." + type_name, errors, allow_negative
		)
	return result
