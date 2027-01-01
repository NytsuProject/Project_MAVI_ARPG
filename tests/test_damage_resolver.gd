extends SceneTree
## Tests PRE-04 del DamageResolver (sin escena visual).
## Ejecutar: godot --headless --path . -s tests/test_damage_resolver.gd
## Sale con codigo 1 si algun caso falla.

const Resolver = preload("res://scripts/gameplay/combat/damage_resolver.gd")

var _passes := 0
var _failures := 0


func _init() -> void:
	_run()
	print("DAMAGE_RESOLVER_TESTS passes=%d failures=%d" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)


func _expect(name: String, actual: float, expected: float, eps: float = 0.001) -> void:
	if absf(actual - expected) <= eps:
		_passes += 1
		print("PASO  %s = %s" % [name, str(actual)])
	else:
		_failures += 1
		print("FALLO %s: esperado %s, obtenido %s" % [name, str(expected), str(actual)])


func _expect_true(name: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + name)
	else:
		_failures += 1
		print("FALLO " + name)



func _expect_invalid(name: String, request: Dictionary) -> void:
	var result: Dictionary = Resolver.resolve_hit(request)
	var ok := not bool(result.get("valid", true))
	ok = ok and float(result.get("final_damage", -1.0)) == 0.0
	ok = ok and (result.get("errors", []) as Array).size() > 0
	_expect_true(name + " (invalido con errores)", ok)


func _expect_error_contains(name: String, request: Dictionary, needle: String) -> void:
	var result: Dictionary = Resolver.resolve_hit(request)
	var joined := ""
	for e in (result.get("errors", []) as Array):
		joined += str(e) + ";"
	_expect_true(name, not bool(result.get("valid", true)) and joined.contains(needle))

func _final(request: Dictionary) -> float:
	return float(Resolver.resolve_hit(request).get("final_damage", -1.0))


func _run() -> void:
	# 1) Base + arma*coeficiente + plano, sin modificadores.
	_expect("base+arma*coef+plano", _final({
		"base_damage": 10.0, "weapon_damage": 20.0, "weapon_coefficient": 1.5, "flat_damage": 5.0,
	}), 45.0)

	# 2) increased se SUMA: 100 * (1+0.2+0.3) = 150 (no 156 multiplicado).
	_expect("increased suma", _final({
		"base_damage": 100.0, "increased": [0.2, 0.3],
	}), 150.0)

	# 3) more se MULTIPLICA: 100 * 1.2 * 1.2 = 144.
	_expect("more multiplica", _final({
		"base_damage": 100.0, "more": [0.2, 0.2],
	}), 144.0)

	# 4) Critico una sola vez, tras increased/more: 100 * 1.5 * 2 = 300.
	var crit: Dictionary = Resolver.resolve_hit({
		"base_damage": 100.0, "increased": [0.5], "critical": true, "critical_multiplier": 2.0,
	})
	_expect("critico x2 tras increased", float(crit.get("final_damage", -1.0)), 300.0)
	_expect_true("critico marcado aplicado", bool(crit.get("critical_applied", false)))

	# 5) Conversion unica al 50%: fisico 50 con armadura (mitad) = 25;
	#    fuego 50 con resistencia 20% = 40; total 65 y reparto por tipo.
	var conv: Dictionary = Resolver.resolve_hit({
		"base_damage": 100.0, "damage_type": "physical",
		"conversions": [{"from_type": "physical", "to_type": "fire", "fraction": 0.5}],
		"armor": 100.0, "armor_k": 100.0, "resistance": 0.2,
	})
	_expect("conversion total", float(conv.get("final_damage", -1.0)), 65.0)
	var by_type: Dictionary = conv.get("damage_by_type", {})
	_expect("conversion fisico", float(by_type.get("physical", -1.0)), 25.0)
	_expect("conversion fuego", float(by_type.get("fire", -1.0)), 40.0)

	# 6) Armadura: cap 70% -> 100 bruto con armadura enorme = 30.
	_expect("armadura cap 70%", _final({
		"base_damage": 100.0, "armor": 9900.0, "armor_k": 100.0,
	}), 30.0)

	# 7) Resistencia por encima del cap: res 90% -> efectiva 75% -> 25.
	_expect("resistencia cap 75%", _final({
		"base_damage": 100.0, "damage_type": "fire", "resistance": 0.9,
	}), 25.0)

	# 8) Penetracion y suelo -50%: res 0 - pen 1.0 -> efectiva -50% -> 150.
	_expect("penetracion suelo -50%", _final({
		"base_damage": 100.0, "damage_type": "fire", "penetration": 1.0,
	}), 150.0)

	# 9) Conversion en cadena prohibida (fire creado no puede reconvertir).
	var chain: Dictionary = Resolver.resolve_hit({
		"base_damage": 100.0,
		"conversions": [
			{"from_type": "physical", "to_type": "fire", "fraction": 0.5},
			{"from_type": "fire", "to_type": "frost", "fraction": 0.5},
		],
	})
	var chain_invalid := not bool(chain.get("valid", true))
	chain_invalid = chain_invalid and float(chain.get("final_damage", -1.0)) == 0.0
	_expect_true("conversion en cadena invalida", chain_invalid)

	# 10) Entradas invalidas: negativo, NaN, increased <= -100%.
	var neg: Dictionary = Resolver.resolve_hit({"base_damage": -5.0})
	_expect_true("base negativa invalida", not bool(neg.get("valid", true)))
	var nan_case: Dictionary = Resolver.resolve_hit({"base_damage": NAN})
	_expect_true("NaN invalido", not bool(nan_case.get("valid", true)))
	var over_neg: Dictionary = Resolver.resolve_hit({"base_damage": 100.0, "increased": [-0.6, -0.6]})
	_expect_true("increased <= -100% invalido", not bool(over_neg.get("valid", true)))


	# 11) PRE-05: porciones multitipo (contrato v2, sin ruta legacy).
	var multi: Dictionary = Resolver.resolve_hit({
		"portions": [
			{"type": "physical", "amount": 100.0},
			{"type": "fire", "amount": 100.0},
		],
		"armor": 100.0, "armor_k": 100.0,
		"resistance_by_type": {"fire": 0.25},
	})
	_expect("multitipo fisico+fuego", float(multi.get("final_damage", -1.0)), 125.0)
	_expect("multitipo raw_total", float(multi.get("raw_total", -1.0)), 200.0)

	# 12) Elemental puro por porciones con resistencia generica.
	_expect("tormenta pura", _final({
		"portions": [{"type": "storm", "amount": 80.0}], "resistance": 0.2,
	}), 64.0)

	# 13) Conversion parcial de UN tipo: el fisico no se toca.
	var partial: Dictionary = Resolver.resolve_hit({
		"portions": [
			{"type": "physical", "amount": 100.0},
			{"type": "fire", "amount": 100.0},
		],
		"conversions": [{"from_type": "fire", "to_type": "frost", "fraction": 0.5}],
	})
	_expect("conversion parcial total", float(partial.get("final_damage", -1.0)), 200.0)
	var partial_pools: Dictionary = partial.get("portions_by_type", {})
	_expect("pool fuego tras conversion", float(partial_pools.get("fire", -1.0)), 50.0)
	_expect("pool frio tras conversion", float(partial_pools.get("frost", -1.0)), 50.0)

	# 14) Conversion dividida en dos destinos (suma 0.5 <= 1).
	var split_conv: Dictionary = Resolver.resolve_hit({
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [
			{"from_type": "physical", "to_type": "fire", "fraction": 0.3},
			{"from_type": "physical", "to_type": "frost", "fraction": 0.2},
		],
	})
	_expect("conversion dividida total", float(split_conv.get("final_damage", -1.0)), 100.0)
	var split_pools: Dictionary = split_conv.get("portions_by_type", {})
	_expect("conversion dividida fisico restante", float(split_pools.get("physical", -1.0)), 50.0)

	# 15) El escalado especifico es por tipo FINAL: convertido a fuego
	#     recibe el increased de fuego, no el de fisico.
	_expect("escalado por tipo final", _final({
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [{"from_type": "physical", "to_type": "fire", "fraction": 1.0}],
		"increased_by_type": {"fire": [0.5], "physical": [0.9]},
	}), 150.0)

	# 16) Sin reconversion: lo convertido a fuego NO cuenta como fuego
	#     original para convertir a frio; solo el fuego original convierte.
	var no_chain: Dictionary = Resolver.resolve_hit({
		"portions": [
			{"type": "physical", "amount": 100.0},
			{"type": "fire", "amount": 100.0},
		],
		"conversions": [
			{"from_type": "physical", "to_type": "fire", "fraction": 0.5},
			{"from_type": "fire", "to_type": "frost", "fraction": 0.5},
		],
	})
	var nc_pools: Dictionary = no_chain.get("portions_by_type", {})
	_expect("sin reconversion pool fuego", float(nc_pools.get("fire", -1.0)), 100.0)
	_expect("sin reconversion pool frio", float(nc_pools.get("frost", -1.0)), 50.0)
	_expect("sin reconversion total", float(no_chain.get("final_damage", -1.0)), 200.0)

	# 17) Critico una vez por pool final, no compuesto por conversion.
	_expect("critico por pool final", _final({
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [{"from_type": "physical", "to_type": "fire", "fraction": 0.5}],
		"critical": true, "critical_multiplier": 2.0,
	}), 200.0)

	# 18) Entradas repetidas del mismo tipo se suman; cero es valido.
	_expect("entradas mismo tipo suman", _final({
		"portions": [
			{"type": "physical", "amount": 30.0},
			{"type": "physical", "amount": 70.0},
		],
	}), 100.0)
	_expect("porciones vacias valido cero", _final({"portions": []}), 0.0)

	# 19) Valores extremos validos se acotan (resistencias).
	_expect("resistencia extrema alta acotada", _final({
		"portions": [{"type": "fire", "amount": 100.0}],
		"resistance_by_type": {"fire": 999.0},
	}), 25.0)
	_expect("resistencia extrema baja acotada", _final({
		"portions": [{"type": "fire", "amount": 100.0}],
		"resistance_by_type": {"fire": -999.0},
	}), 150.0)

	# 20) Robustez: todo invalido debe ser valid=false con errores.
	_expect_invalid("ciclo de conversiones", {
		"portions": [
			{"type": "physical", "amount": 100.0},
			{"type": "fire", "amount": 100.0},
		],
		"conversions": [
			{"from_type": "physical", "to_type": "fire", "fraction": 0.5},
			{"from_type": "fire", "to_type": "physical", "fraction": 0.5},
		],
	})
	_expect_invalid("fracciones de conversion suman >1", {
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [
			{"from_type": "physical", "to_type": "fire", "fraction": 0.7},
			{"from_type": "physical", "to_type": "frost", "fraction": 0.5},
		],
	})
	_expect_invalid("conversion duplicada", {
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [
			{"from_type": "physical", "to_type": "fire", "fraction": 0.3},
			{"from_type": "physical", "to_type": "fire", "fraction": 0.3},
		],
	})
	_expect_invalid("conversion fraccion cero", {
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [{"from_type": "physical", "to_type": "fire", "fraction": 0.0}],
	})
	_expect_invalid("conversion fraccion >1", {
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [{"from_type": "physical", "to_type": "fire", "fraction": 1.5}],
	})
	_expect_invalid("conversion desde tipo ausente", {
		"portions": [{"type": "physical", "amount": 100.0}],
		"conversions": [{"from_type": "frost", "to_type": "fire", "fraction": 0.5}],
	})
	_expect_invalid("tipo de porcion desconocido", {
		"portions": [{"type": "poison", "amount": 10.0}],
	})
	_expect_invalid("amount NaN", {
		"portions": [{"type": "physical", "amount": NAN}],
	})
	_expect_invalid("amount infinito", {
		"portions": [{"type": "physical", "amount": INF}],
	})
	_expect_invalid("amount string", {
		"portions": [{"type": "physical", "amount": "100"}],
	})
	_expect_invalid("amount bool", {
		"portions": [{"type": "physical", "amount": true}],
	})
	_expect_invalid("portions no es array", {"portions": "100"})
	_expect_invalid("increased NaN", {"base_damage": 100.0, "increased": [NAN]})
	_expect_invalid("more -100%", {"base_damage": 100.0, "more": [-1.0]})
	_expect_invalid("increased_by_type desconocido", {
		"base_damage": 10.0, "increased_by_type": {"poison": [0.2]},
	})
	_expect_invalid("resistance_by_type con physical", {
		"base_damage": 10.0, "resistance_by_type": {"physical": 0.5},
	})
	_expect_invalid("penetration negativa", {"base_damage": 10.0, "penetration": -0.1})
	_expect_invalid("armor_k negativa", {"base_damage": 10.0, "armor": 10.0, "armor_k": -1.0})
	_expect_invalid("critico multiplicador <1", {
		"base_damage": 10.0, "critical": true, "critical_multiplier": 0.5,
	})
	_expect_error_contains("desbordamiento detectado", {
		"base_damage": 1.0e308, "more": [9.0],
	}, "desbordamiento")

	# 11) Sin Ward en v1: la salida no expone termino ward y la defensa es la documentada.
	var plain_result: Dictionary = Resolver.resolve_hit({"base_damage": 10.0})
	_expect_true("sin termino Ward en el resultado", not plain_result.has("ward_damage"))
