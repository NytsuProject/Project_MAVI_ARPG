extends Node2D
## Test VS-01 de integracion con escena: FSM enemiga, telegráfico real,
## esquiva con i-frames, stagger, bloqueo de orientacion del Bruto,
## muerte enemiga y reaparicion del jugador. Usa la zona real de VS-01.
## Ejecutar: godot --headless --path . tests/test_enemy_fsm.tscn
## Sale con codigo 1 si algo falla.

const ZoneScene: PackedScene = preload(
	"res://scenes/zones/combat_test.tscn"
)

var _passes := 0
var _failures := 0


func _ready() -> void:
	_run()


func _expect_true(name: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + name)
	else:
		_failures += 1
		print("FALLO " + name)


func _wait_until(condition: Callable, max_frames: int) -> bool:
	for i in range(max_frames):
		await get_tree().physics_frame
		if bool(condition.call()):
			return true
	return false


func _place(enemy: EnemyController, near_pos: Vector2) -> void:
	enemy.reset_to_spawn()
	enemy.global_position = near_pos
	if enemy.health != null:
		enemy.health.full_restore()


func _run() -> void:
	var zone: Node2D = ZoneScene.instantiate()
	add_child(zone)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var player := get_tree().get_first_node_in_group("player") as PlayerController
	var enemies: Array = zone.get("enemies")
	_expect_true("la zona VS-01 nace con 3 enemigos",
		int(zone.call("alive_enemy_count")) == 3)
	var harasser := enemies[0] as EnemyController
	var brute: EnemyController = null
	for entry in enemies:
		if str((entry as EnemyController).def.get("id", "")) == "bruto_salitre":
			brute = entry
	_expect_true("hay un Bruto en la zona", brute != null)

	# --- FSM: Approach -> Telegraph -> golpe real -> Recovery ---
	_place(harasser, player.global_position + Vector2(-180, 0))
	var saw_approach := false
	var hp_before := player.health.current_hp
	var reached_telegraph := false
	for i in range(600):
		await get_tree().physics_frame
		if harasser.current_state_name() == "Approach":
			saw_approach = true
		if harasser.current_state_name() == "Telegraph":
			reached_telegraph = true
			break
	_expect_true("Hostigador: Idle->Approach->Telegraph", saw_approach
		and reached_telegraph)
	var took_hit := await _wait_until(
		func() -> bool: return player.health.current_hp < hp_before, 300
	)
	_expect_true("el telegráfico se convierte en dano real una sola vez",
		took_hit)
	var saw_recovery := await _wait_until(
		func() -> bool:
			return harasser.current_state_name() == "Recovery",
		120
	)
	_expect_true("tras el golpe hay Recovery (ventana de castigo)", saw_recovery)

	# --- Esquiva: i-frames cubren el impacto si se esquiva tarde ---
	player.health.heal(999.0)
	_place(harasser, player.global_position + Vector2(-120, 0))
	var dodged := await _wait_until(
		func() -> bool:
			if harasser.current_state_name() == "Telegraph" \
					and harasser.state_time >= 0.30:
				player.try_dodge(Vector2.LEFT)
				return true
			return false,
		600
	)
	_expect_true("esquiva iniciada en el telegráfico tardio", dodged)
	var hp_at_dodge := player.health.current_hp
	var recovered := await _wait_until(
		func() -> bool:
			return harasser.current_state_name() == "Recovery",
		300
	)
	_expect_true("el golpe esquivado no hizo dano (i-frames)",
		recovered and is_equal_approx(
			player.health.current_hp, hp_at_dodge
		))

	# --- Stagger: interrumpe el telegráfico y protege al jugador ---
	player.health.heal(999.0)
	_place(harasser, player.global_position + Vector2(-120, 0))
	var in_telegraph := await _wait_until(
		func() -> bool:
			return harasser.current_state_name() == "Telegraph", 600
	)
	_expect_true("Hostigador vuelve a Telegraph para probar stagger",
		in_telegraph)
	var hp_before_stagger := player.health.current_hp
	harasser.add_stagger(999.0)
	_expect_true("stagger entra e interrumpe el ataque",
		harasser.current_state_name() == "Stagger")
	var stagger_done := await _wait_until(
		func() -> bool:
			return harasser.current_state_name() != "Stagger",
		300
	)
	_expect_true("tras el stagger no hubo dano del ataque interrumpido",
		stagger_done and is_equal_approx(
			player.health.current_hp, hp_before_stagger
		))

	# --- Bruto: bloquea su orientacion pasada la ventana de giro ---
	# Aparcamos al Hostigador para que no estorbe en el approach del Bruto.
	harasser.set_physics_process(false)
	harasser.global_position = Vector2(520, -260)
	player.health.heal(999.0)
	_place(brute, player.global_position + Vector2(-220, 0))
	var brute_locked := await _wait_until(
		func() -> bool:
			return brute.current_state_name() == "Telegraph" \
				and brute.state_time >= 0.35,
		900
	)
	_expect_true("Bruto en Telegraph (ventana de giro 0,3 s)", brute_locked)
	var locked_facing := brute.facing_dir
	# El jugador se mueve de lado DESPUES del bloqueo: el Bruto no gira.
	player.global_position += Vector2(0, -110)
	for i in range(12):
		await get_tree().physics_frame
	_expect_true("Bruto NO gira tras bloquear orientacion",
		brute.facing_dir.angle_to(locked_facing) == 0.0
		and brute.current_state_name() == "Telegraph")
	# Y el golpe cae donde estaba el jugador, no donde esta ahora:
	var hp_before_brute_hit := player.health.current_hp
	var brute_done := await _wait_until(
		func() -> bool:
			return brute.current_state_name() == "Recovery", 300
	)
	_expect_true("el impacto del Bruto respeta la direccion bloqueada",
		brute_done and is_equal_approx(
			player.health.current_hp, hp_before_brute_hit
		))

	# --- Muerte enemiga: estado Dead, colision fuera y liberacion ---
	harasser.set_physics_process(true)
	harasser.health.apply_damage(9999.0)
	_expect_true("Hostigador entra en Dead al morir",
		harasser.current_state_name() == "Dead")
	var freed := false
	for i in range(180):
		await get_tree().physics_frame
		if not is_instance_valid(harasser):
			freed = true
			break
	_expect_true("el cadaver se libera tras el fundido", freed)

	# --- Muerte del jugador: reaparece en el refugio sin perder nada ---
	var spawn := Vector2(-350, 0)
	player.health.apply_damage(99999.0)
	var respawned := await _wait_until(
		func() -> bool:
			return player.is_alive() \
				and player.global_position.distance_to(spawn) < 2.0 \
				and is_equal_approx(player.health.current_hp,
					player.health.max_hp),
		300
	)
	_expect_true("jugador reaparece en el refugio con vida llena", respawned)
	_expect_true("la zona restaura el encuentro tras la muerte",
		int(zone.call("alive_enemy_count")) == 3)

	print("ENEMY_FSM_TESTS passes=%d failures=%d" % [_passes, _failures])
	get_tree().quit(1 if _failures > 0 else 0)
