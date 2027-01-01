extends SceneTree
## Integracion VS-01 sin escena: SkillController + ejecutor + resolver
## contra hurtboxes falsas. Cubre: basico mata al Hostigador en 6 golpes,
## Estocada multi-objetivo, Guardia sin duplicar, defensa individual por
## objetivo, critico individual, muerte a mitad de cast y registro de
## golpeados (nunca dos veces el mismo objetivo en un cast).
## Ejecutar: godot --headless --path . -s tests/test_skill_combat.gd

const StatsScript: GDScript = preload(
	"res://scripts/gameplay/combat/combat_stats.gd"
)
const HealthScript: GDScript = preload(
	"res://scripts/gameplay/combat/health_component.gd"
)
const GuardScript: GDScript = preload(
	"res://scripts/gameplay/combat/guard_resource.gd"
)
const ControllerScript: GDScript = preload(
	"res://scripts/gameplay/combat/skill_controller.gd"
)
const RuntimeScript: GDScript = preload(
	"res://scripts/gameplay/combat/skill_runtime.gd"
)
const ExecutorScript: GDScript = preload(
	"res://scripts/gameplay/combat/melee_pattern_executor.gd"
)

var _passes := 0
var _failures := 0
var _stagger_calls: Array = []


func _init() -> void:
	_run()
	print("SKILL_COMBAT_TESTS passes=%d failures=%d" % [_passes, _failures])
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


func _basic_def() -> Dictionary:
	return {
		"id": "ataque_basico",
		"tags": ["use:attack", "delivery:melee", "damage:physical"],
		"resource_cost": 0.0, "resource_gain": 2.0, "cooldown_sec": 0.38,
		"range": 70.0, "arc_degrees": 80.0, "stagger_amount": 3.0,
		"damage_profile": {
			"weapon_coefficient": 1.0,
			"damage_types": [{"type": "physical", "fraction": 1.0}],
			"conversions": [],
		},
	}


func _estocada_def() -> Dictionary:
	return {
		"id": "estocada_de_ancla",
		"tags": ["use:attack", "delivery:melee", "damage:physical"],
		"resource_cost": 0.0, "resource_gain": 7.0, "cooldown_sec": 0.45,
		"range": 92.0, "arc_degrees": 46.0, "stagger_amount": 12.0,
		"damage_profile": {
			"weapon_coefficient": 1.35,
			"damage_types": [{"type": "physical", "fraction": 1.0}],
			"conversions": [],
		},
	}


func _target(tid: String, pos: Vector2, radius: float, hp: float,
		armor: float, armor_k: float, with_stagger: bool = false) -> Dictionary:
	var health: HealthComponent = HealthScript.new()
	health.setup(hp)
	var stats: CombatStats = StatsScript.new()
	stats.max_hp = hp
	stats.armor = armor
	stats.armor_k = armor_k
	stats.crit_chance = 0.0
	var out: Dictionary = {
		"id": tid, "position": pos, "radius": radius, "team": "enemy",
		"health": health, "stats": stats, "taken_multiplier": 1.0,
	}
	if with_stagger:
		out["on_stagger"] = func(amount: float) -> void:
			_stagger_calls.append(amount)
	return out


func _controller() -> SkillController:
	var controller: SkillController = ControllerScript.new()
	var stats: CombatStats = StatsScript.player_base(1)
	stats.crit_chance = 0.0  # determinista salvo el test de critico
	var guard: GuardResource = GuardScript.new()
	guard.max_value = 100.0
	controller.setup(stats, guard)
	controller.rng.seed = 12345
	return controller


func _advance(controller: SkillController, seconds: float) -> void:
	# Sin arbol no corre _physics_process: se avanza el reloj a mano.
	controller.tick_cooldowns(seconds)


func _run() -> void:
	var origin := Vector2.ZERO
	var right := Vector2.RIGHT

	# --- Basico contra Hostigador (42 PV): 7 de dano = 6 golpes exactos ---
	var controller := _controller()
	var harasser := _target("hostigador", Vector2(50, 0), 14.0, 42.0, 0.0, 60.0)
	var basic := _basic_def()
	var hits := 0
	for i in range(10):
		var results := controller.try_cast_ability(
			basic, origin, right, [harasser]
		)
		if results.size() > 0:
			hits += 1
		_advance(controller, 0.38)
		if not (harasser["health"] as HealthComponent).is_alive():
			break
	_expect_true("basico mata al Hostigador en <= 6 golpes (criterio §13.1)",
		hits <= 6 and not (harasser["health"] as HealthComponent).is_alive())
	_expect_true("exactamente 6 golpes", hits == 6)

	# --- Cooldown real: sin avanzar el reloj no hay segundo cast ---
	var cd_controller := _controller()
	var dummy := _target("dummy", Vector2(40, 0), 14.0, 500.0, 0.0, 60.0)
	cd_controller.try_cast_ability(_basic_def(), origin, right, [dummy])
	var blocked_results := cd_controller.try_cast_ability(
		_basic_def(), origin, right, [dummy]
	)
	_expect_true("segundo cast en cooldown rechazado sin dano",
		blocked_results.is_empty()
		and is_equal_approx((dummy["health"] as HealthComponent).current_hp, 493.0))

	# --- Estocada: dos en el sector, uno detras no; Guardia por objetivo ---
	_stagger_calls.clear()
	var multi := _controller()
	var in_a := _target("a", Vector2(60, -18), 14.0, 200.0, 0.0, 60.0, true)
	var in_b := _target("b", Vector2(60, 18), 14.0, 200.0, 0.0, 60.0, true)
	var behind := _target("detras", Vector2(-50, 0), 14.0, 200.0, 0.0, 60.0, true)
	var targets: Array = [in_a, in_b, behind]
	var results := multi.try_cast_ability(_estocada_def(), origin, right, targets)
	_expect_true("Estocada golpea a los 2 del sector y no al de detras",
		results.size() == 2
		and is_equal_approx((behind["health"] as HealthComponent).current_hp, 200.0))
	_expect("Guardia: 7 por objetivo impactado", multi.guard.value, 14.0)
	_expect_true("stagger aplicado una vez por objetivo",
		_stagger_calls.size() == 2
		and is_equal_approx(float(_stagger_calls[0]), 12.0)
		and is_equal_approx(float(_stagger_calls[1]), 12.0))
	# Sin avanzar reloj de Guardia (ICD 1 s) el segundo impacto no duplica:
	_advance(multi, 0.45)
	multi.try_cast_ability(_estocada_def(), origin, right, targets)
	_expect("ICD de Guardia: sin duplicar al repetir cast", multi.guard.value, 14.0)
	_advance(multi, 0.6)
	multi.try_cast_ability(_estocada_def(), origin, right, targets)
	_expect("tras 1,05 s el ICD vence y vuelve a generar", multi.guard.value, 28.0)

	# --- Defensa individual en el mismo cast ---
	var mixed := _controller()
	var soft := _target("blando", Vector2(50, -10), 14.0, 500.0, 0.0, 60.0)
	var armored := _target("blindado", Vector2(50, 10), 20.0, 500.0, 8.0, 60.0)
	var mixed_results := mixed.try_cast_ability(
		_estocada_def(), origin, right, [soft, armored]
	)
	var by_id := {}
	for entry in mixed_results:
		by_id[str(entry["target_id"])] = float(entry["applied"])
	_expect("mismo cast: sin armadura 9,45", float(by_id.get("blando", -1.0)), 9.45)
	_expect("mismo cast: armadura 8/K60 8,338",
		float(by_id.get("blindado", -1.0)), 9.45 * (1.0 - 8.0 / 68.0))

	# --- Critico individual por objetivo (chance 50 %, semilla fija) ---
	var crit_controller := _controller()
	(crit_controller.stats as CombatStats).crit_chance = 0.5
	crit_controller.rng.seed = 777
	var c1 := _target("c1", Vector2(50, -10), 14.0, 500.0, 0.0, 60.0)
	var c2 := _target("c2", Vector2(50, 10), 14.0, 500.0, 0.0, 60.0)
	var crit_results := crit_controller.try_cast_ability(
		_basic_def(), origin, right, [c1, c2]
	)
	var crit_flags_ok := crit_results.size() == 2
	for entry in crit_results:
		var dmg := float(entry["applied"])
		var is_crit := bool(entry["critical"])
		var expected := 10.5 if is_crit else 7.0
		if not (is_equal_approx(dmg, expected) and dmg > 0.0):
			crit_flags_ok = false
	_expect_true("cada objetivo: dano coherente con SU critico (7 o 10,5)",
		crit_flags_ok)

	# --- Muerte durante el cast: el resto del sector se resuelve igual ---
	var lethal := _controller()
	var dying := _target("moribundo", Vector2(50, -12), 14.0, 5.0, 0.0, 60.0)
	var survivor := _target("superviviente", Vector2(50, 12), 14.0, 42.0, 0.0, 60.0)
	var lethal_results := lethal.try_cast_ability(
		_estocada_def(), origin, right, [dying, survivor]
	)
	_expect_true("el que muere a mitad de cast no cancela al resto",
		lethal_results.size() == 2
		and not (dying["health"] as HealthComponent).is_alive()
		and is_equal_approx(
			(survivor["health"] as HealthComponent).current_hp, 42.0 - 9.45
		))

	# --- Registro de golpeados: un runtime nunca repite objetivo ---
	var runtime: SkillRuntime = RuntimeScript.new(
		null, _estocada_def(), origin, right, null, null
	)
	_expect_true("mark_hit primera vez", runtime.mark_hit("x"))
	_expect_true("mark_hit segunda vez lo rechaza", not runtime.mark_hit("x"))
	var ctx_from := DamageContext.from_ability(
		StatsScript.player_base(1), _estocada_def()
	)
	runtime.context = ctx_from
	var once_target := _target("una_vez", Vector2(50, 0), 14.0, 500.0, 0.0, 60.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var first := ExecutorScript.execute_instant(
		runtime, [once_target], "enemy", rng
	)
	runtime.finished = false
	var second := ExecutorScript.execute_instant(
		runtime, [once_target], "enemy", rng
	)
	_expect_true("mismo runtime no golpea dos veces al mismo objetivo",
		first.size() == 1 and second.is_empty())
