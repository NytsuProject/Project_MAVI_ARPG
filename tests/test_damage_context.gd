extends SceneTree
## Tests VS-01 del DamageContext + DamageResolver por objetivo.
## Verifica: porciones de la Estocada a mano, defensa POR OBJETIVO con el
## mismo contexto (Hostigador sin armadura vs Bruto con armadura),
## critico determinista y conversion sin doble escalado.
## Ejecutar: godot --headless --path . -s tests/test_damage_context.gd

const StatsScript: GDScript = preload(
	"res://scripts/gameplay/combat/combat_stats.gd"
)
const ContextScript: GDScript = preload(
	"res://scripts/gameplay/combat/damage_context.gd"
)
const ResolverScript: GDScript = preload(
	"res://scripts/gameplay/combat/damage_resolver.gd"
)

var _passes := 0
var _failures := 0


func _init() -> void:
	_run()
	print("DAMAGE_CONTEXT_TESTS passes=%d failures=%d" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)


func _expect(name: String, actual: float, expected: float,
		eps: float = 0.001) -> void:
	if absf(actual - expected) <= eps:
		_passes += 1
		print("PASO  %s = %s" % [name, str(actual)])
	else:
		_failures += 1
		print("FALLO %s: esperado %s, obtenido %s"
			% [name, str(expected), str(actual)])


func _expect_true(name: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + name)
	else:
		_failures += 1
		print("FALLO " + name)


func _estocada_def() -> Dictionary:
	return {
		"id": "estocada_de_ancla",
		"tags": ["use:attack", "delivery:melee", "damage:physical"],
		"damage_profile": {
			"scaling": "weapon",
			"weapon_coefficient": 1.35,
			"damage_types": [{"type": "physical", "fraction": 1.0}],
			"conversions": [],
		},
	}


func _final(ctx: DamageContext, target: CombatStats,
		critical: bool) -> float:
	return float(ResolverScript.resolve_hit(
		ctx.to_request(target, critical)).get("final_damage", -1.0))


func _run() -> void:
	var player: CombatStats = StatsScript.player_base(1)
	_expect_true("arma base del Custodio = 7 (VS-C09)",
		is_equal_approx(player.weapon_damage, 7.0))
	var ctx: DamageContext = ContextScript.from_ability(player, _estocada_def())
	_expect_true("una porcion fisica", ctx.portions.size() == 1)
	# 7 (rama) * 1,35 (coef. Estocada) = 9,45 a mano.
	_expect("porcion de Estocada", float(ctx.portions[0]["amount"]), 9.45)

	var harasser: CombatStats = StatsScript.from_enemy_def({
		"max_hp": 42.0, "armor": 0.0, "armor_k": 60.0, "move_speed": 105.0,
	})
	var brute: CombatStats = StatsScript.from_enemy_def({
		"max_hp": 135.0, "armor": 8.0, "armor_k": 60.0, "move_speed": 58.0,
	})
	# EL MISMO contexto contra dos defensas distintas por objetivo:
	_expect("Estocada vs Hostigador (sin armadura)", _final(ctx, harasser, false),
		9.45)
	# Bruto: reduccion 8/(8+60) = 0,117647 -> 9,45 * 0,882353 = 8,338235
	_expect("Estocada vs Bruto (armadura 8, K 60)", _final(ctx, brute, false),
		9.45 * (1.0 - 8.0 / 68.0))

	# El contexto NO guarda la defensa del objetivo: cambiar de objetivo
	# no deja resto del anterior (independencia por impacto).
	_expect("repetir vs Hostigador tras el Bruto", _final(ctx, harasser, false),
		9.45)

	# Critico: chance 1,0 siempre critico (x1,5 del Custodio, una vez).
	var crit_ctx: DamageContext = ContextScript.from_ability(player, _estocada_def())
	crit_ctx.crit_chance = 1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	_expect_true("critico garantizado con chance 1,0",
		crit_ctx.roll_critical(rng))
	_expect("Estocada critica vs Hostigador",
		_final(crit_ctx, harasser, true), 9.45 * 1.5)
	var no_crit_ctx: DamageContext = ContextScript.from_ability(
		player, _estocada_def()
	)
	no_crit_ctx.crit_chance = 0.0
	_expect_true("sin critico con chance 0,0", not no_crit_ctx.roll_critical(rng))

	# Conversion (preparada para VS-02): 40 % fisico -> fuego; la porcion
	# de fuego NO recibe el increased fisico ni se vuelve a convertir.
	var conv_ctx := DamageContext.from_portions(
		[{"type": "physical", "amount": 10.0}]
	)
	conv_ctx.conversions = [
		{"from_type": "physical", "to_type": "fire", "fraction": 0.4}
	]
	conv_ctx.increased_by_type = {"physical": [1.0]}  # +100 % solo fisico
	var resolved: Dictionary = ResolverScript.resolve_hit(
		conv_ctx.to_request(harasser, false)
	)
	# Fisico restante 6 * (1+1,0) = 12; fuego 4 sin escalar = 4. Total 16.
	_expect("conversion sin doble dipping (total)", float(
		resolved.get("final_damage", -1.0)), 16.0)
	_expect_true("resultado valido en conversion",
		bool(resolved.get("valid", false)))

	# Contexto enemigo (porciones fijas): Hostigador 8 fisico al jugador.
	var enemy_ctx: DamageContext = ContextScript.from_portions(
		[{"type": "physical", "amount": 8.0}]
	)
	# Jugador: armadura 4, K = 60+15*1 = 75 -> 8 * (1 - 4/79).
	_expect("golpe del Hostigador al jugador",
		_final(enemy_ctx, player, false), 8.0 * (1.0 - 4.0 / 79.0))
