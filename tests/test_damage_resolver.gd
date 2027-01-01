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

	# 11) Sin Ward en v1: la salida no expone termino ward y la defensa es la documentada.
	var plain_result: Dictionary = Resolver.resolve_hit({"base_damage": 10.0})
	_expect_true("sin termino Ward en el resultado", not plain_result.has("ward_damage"))
