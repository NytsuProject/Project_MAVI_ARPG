class_name DamageResolver
extends RefCounted
## PRE-04: resolutor puro y testeable de dano por impacto (ver docs/08 §2-§4).
##
## Reglas antiexploit que implementa:
## - increased se SUMA dentro de su categoria; more se MULTIPLICA (nunca al reves).
## - La conversion se aplica UNA sola vez: una porcion convertida deja de escalar
##   como el tipo original y un tipo creado por conversion no puede reconvertirse.
## - Ningun valor NaN/infinito, negativo en entradas o suma increased <= -100%
##   produce dano: el resultado es invalido (valid=false, final_damage=0) con errores.
## - Sin Ward (D-10): la defensa es armadura (fisico) o resistencia/penetracion (elemental).
##
## Entrada (Dictionary): base_damage, weapon_damage, weapon_coefficient,
## flat_damage, damage_type (def. "physical"), conversions [{from_type,to_type,fraction}],
## increased [fracciones], more [fracciones], increased_by_type {tipo:[...]},
## more_by_type {tipo:[...]}, critical (bool), critical_multiplier (def. 2.0),
## armor, armor_k, max_armor_reduction (def. 0.70),
## resistance, penetration, max_resistance (def. 0.75), min_resistance (def. -0.50).
## Salida (Dictionary): valid, errors, final_damage, pre_defense_damage,
## raw_total, damage_by_type, defense_multiplier_by_type, critical_applied.

const DAMAGE_TYPES: Array[String] = ["physical", "fire", "frost", "storm", "decay"]
const DEFAULT_ARMOR_REDUCTION_CAP := 0.70
const DEFAULT_MAX_RESISTANCE := 0.75
const DEFAULT_MIN_RESISTANCE := -0.50
const EPSILON := 0.000001


static func resolve_hit(request: Dictionary) -> Dictionary:
	var errors: Array[String] = []

	var base_damage := _number(request, "base_damage", 0.0, errors, false)
	var weapon_damage := _number(request, "weapon_damage", 0.0, errors, false)
	var weapon_coefficient := _number(request, "weapon_coefficient", 1.0, errors, false)
	var flat_damage := _number(request, "flat_damage", 0.0, errors, false)
	var raw_total := base_damage + weapon_damage * weapon_coefficient + flat_damage

	var damage_type := str(request.get("damage_type", "physical"))
	if not DAMAGE_TYPES.has(damage_type):
		errors.append("damage_type desconocido: " + damage_type)

	var generic_increased := _fraction_array(request.get("increased", []), "increased", errors)
	var generic_more := _fraction_array(request.get("more", []), "more", errors)
	var increased_by_type := _fractions_by_type(
		request.get("increased_by_type", {}), "increased_by_type", errors
	)
	var more_by_type := _fractions_by_type(request.get("more_by_type", {}), "more_by_type", errors)

	var critical := bool(request.get("critical", false))
	var critical_multiplier := _number(request, "critical_multiplier", 2.0, errors, false)
	if critical and critical_multiplier < 1.0:
		errors.append("critical_multiplier < 1.0 con critico activo")

	# --- Conversion unica -------------------------------------------------
	var portions: Dictionary = {}
	if DAMAGE_TYPES.has(damage_type):
		portions[damage_type] = raw_total
	var original_types: Dictionary = portions.duplicate()
	var created_types: Dictionary = {}
	var consumed_sources: Dictionary = {}
	var raw_conversions: Variant = request.get("conversions", [])
	var conversions: Array = raw_conversions if raw_conversions is Array else []
	for entry in conversions:
		if not (entry is Dictionary):
			errors.append("conversion no es un Dictionary")
			continue
		var from_type := str(entry.get("from_type", ""))
		var to_type := str(entry.get("to_type", ""))
		var fraction := _variant_number(entry.get("fraction", NAN), "conversion.fraction", errors)
		if not DAMAGE_TYPES.has(from_type) or not DAMAGE_TYPES.has(to_type):
			errors.append("conversion con tipo desconocido: %s -> %s" % [from_type, to_type])
			continue
		if from_type == to_type:
			errors.append("conversion del mismo tipo: " + from_type)
			continue
		if fraction < 0.0 or fraction > 1.0:
			errors.append("conversion.fraction fuera de [0,1]: %s" % str(fraction))
			continue
		if not original_types.has(from_type) or consumed_sources.has(from_type):
			errors.append("conversion invalida: la fuente %s ya fue consumida o no es original" % from_type)
			continue
		if created_types.has(from_type) and not original_types.has(from_type):
			errors.append("conversion en cadena prohibida sobre tipo creado: " + from_type)
			continue
		var amount: float = float(portions.get(from_type, 0.0)) * fraction
		portions[from_type] = float(portions.get(from_type, 0.0)) - amount
		portions[to_type] = float(portions.get(to_type, 0.0)) + amount
		consumed_sources[from_type] = true
		created_types[to_type] = true

	# --- Defensa (compartida por tramo) -----------------------------------
	var armor := _number(request, "armor", 0.0, errors, false)
	var armor_k := _number(request, "armor_k", 0.0, errors, true)
	var max_armor_reduction := _number(
		request, "max_armor_reduction", DEFAULT_ARMOR_REDUCTION_CAP, errors, false
	)
	if max_armor_reduction < 0.0 or max_armor_reduction > 1.0:
		errors.append("max_armor_reduction fuera de [0,1]")
	var resistance := _number(request, "resistance", 0.0, errors, true)
	var penetration := _number(request, "penetration", 0.0, errors, false)
	var max_resistance := _number(request, "max_resistance", DEFAULT_MAX_RESISTANCE, errors, false)
	var min_resistance := _number(request, "min_resistance", DEFAULT_MIN_RESISTANCE, errors, true)
	if armor > 0.0 and armor_k <= 0.0:
		errors.append("armor > 0 requiere armor_k > 0")
	if min_resistance > max_resistance:
		errors.append("min_resistance > max_resistance")

	# --- Escalado por tramo convertido ------------------------------------
	var final_damage := 0.0
	var pre_defense_damage := 0.0
	var damage_by_type: Dictionary = {}
	var defense_by_type: Dictionary = {}
	for type_key in portions.keys():
		var type_name := str(type_key)
		var portion_amount := float(portions[type_key])
		if portion_amount <= EPSILON:
			continue
		var increased_sum := 0.0
		for v in generic_increased:
			increased_sum += v
		for v in (increased_by_type.get(type_name, []) as Array):
			increased_sum += float(v)
		if increased_sum <= -1.0:
			errors.append("suma increased <= -100%% para %s" % type_name)
			continue
		var scaled := portion_amount * (1.0 + increased_sum)
		var all_more: Array = []
		all_more.append_array(generic_more)
		all_more.append_array(more_by_type.get(type_name, []) as Array)
		for m in all_more:
			scaled *= 1.0 + float(m)
		if critical:
			scaled *= critical_multiplier
		pre_defense_damage += scaled

		var defense_multiplier := _defense_multiplier(
			type_name, armor, armor_k, max_armor_reduction,
			resistance, penetration, max_resistance, min_resistance
		)
		var final_portion := scaled * defense_multiplier
		final_damage += final_portion
		damage_by_type[type_name] = final_portion
		defense_by_type[type_name] = defense_multiplier

	var valid := errors.is_empty()
	return {
		"valid": valid,
		"errors": errors,
		"final_damage": final_damage if valid else 0.0,
		"pre_defense_damage": pre_defense_damage,
		"raw_total": raw_total,
		"damage_by_type": damage_by_type if valid else {},
		"defense_multiplier_by_type": defense_by_type,
		"critical_applied": critical and valid,
	}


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


static func _number(
		request: Dictionary, key: String, default_value: float,
		errors: Array[String], allow_negative: bool
) -> float:
	return _variant_number(request.get(key, default_value), key, errors, allow_negative)


static func _variant_number(
		value: Variant, field: String, errors: Array[String], allow_negative: bool = false
) -> float:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		errors.append(field + ": no es un numero")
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
			errors.append(field + ": multiplicador more <= -100%%")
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
