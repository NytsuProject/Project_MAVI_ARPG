class_name EnemyVisual
extends Node2D
## Visual de enemigos con sprites GENERADOS (docs/22, ART-03). El
## controlador NO dibuja: lleva FSM/movimiento/daño (su fade de muerte
## modula al sprite). Este nodo:
##  - crea un AnimatedSprite2D con las poses del rol (Hostigador fino
##    `salt_stalker_*` vs Bruto pesado `salt_brute_*`, lienzos con
##    pivote en los pies, volteo por `flip_h` según el facing);
##  - dibuja el telegráfico con la MISMA geometría que el impacto;
##  - dibuja barras de vida/stagger diferenciadas por rol (docs/21 §6.5)
##    por encima del sprite.
## Los dibujos procedurales por rol (HarasserDrawing/BruteDrawing) se
## retiraron: el cuerpo ya no se compone de primitivas.

const STALKER_IDLE: Texture2D = preload(
	"res://assets/art/characters/enemies/salt_stalker/salt_stalker_idle.png"
)
const STALKER_ATTACK: Texture2D = preload(
	"res://assets/art/characters/enemies/salt_stalker/salt_stalker_attack.png"
)
const STALKER_DEAD: Texture2D = preload(
	"res://assets/art/characters/enemies/salt_stalker/salt_stalker_dead.png"
)
const BRUTE_IDLE: Texture2D = preload(
	"res://assets/art/characters/enemies/salt_brute/salt_brute_idle.png"
)
const BRUTE_ATTACK: Texture2D = preload(
	"res://assets/art/characters/enemies/salt_brute/salt_brute_attack.png"
)
const TEX_HIT_SPARK: Texture2D = preload(
	"res://assets/art/vfx/hit_spark.png"
)
const TEX_SALT_BURST: Texture2D = preload(
	"res://assets/art/vfx/salt_burst.png"
)
const BRUTE_DEAD: Texture2D = preload(
	"res://assets/art/characters/enemies/salt_brute/salt_brute_dead.png"
)
const CONTRAST_SHADER: Shader = preload(
	"res://scripts/visuals/characters/actor_contrast.gdshader"
)

var _enemy: EnemyController = null
var _sprite: AnimatedSprite2D = null
var _built_role: String = ""
var _flash: float = 0.0
var _walk_phase: float = 0.0
var _elapsed: float = 0.0
var _font: Font = null
var _bar_top: float = -58.0
var _last_hp: float = -1.0
var _death_burst_done: bool = false
var _ghost_frac: float = 1.0
var _ghost_delay: float = 0.0


func _ready() -> void:
	_font = ThemeDB.fallback_font
	_enemy = get_parent() as EnemyController
	if _enemy != null and _enemy.health != null:
		_enemy.health.health_changed.connect(_on_health_changed)


func _on_health_changed(current: float, _maximum: float) -> void:
	_flash = 0.12
	if _last_hp >= 0.0 and current < _last_hp:
		# docs/23 VFX-01: particulas de 26-46 px, no 60-110 px.
		_spawn_burst(TEX_HIT_SPARK, 12, 0.3, 1.0, 0.05, 0.09)
	_last_hp = current
	queue_redraw()


## Estalla particulas con una textura generada en la posicion del
## enemigo (hijo de `Actors`, sin rotacion heredada). Uso puntual por
## impacto/muerte, nunca por frame.
func _spawn_burst(tex: Texture2D, amount: int, lifetime: float,
		speed_mult: float, scale_min: float, scale_max: float) -> void:
	if _enemy == null:
		return
	var host: Node = _enemy.get_parent()
	if host == null:
		return
	var particles := CPUParticles2D.new()
	particles.texture = tex
	particles.amount = amount
	particles.lifetime = lifetime
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 6.0
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.initial_velocity_min = 50.0 * speed_mult
	particles.initial_velocity_max = 130.0 * speed_mult
	particles.gravity = Vector2(0, 240)
	particles.damping_min = 40.0
	particles.damping_max = 90.0
	particles.scale_amount_min = scale_min
	particles.scale_amount_max = scale_max
	host.add_child(particles)
	particles.global_position = _enemy.global_position + Vector2(0, -18)
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


func _process(delta: float) -> void:
	if _enemy == null:
		return
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
	_update_ghost(delta)
	_elapsed += delta
	_walk_phase += _enemy.velocity.length() * delta * 0.06
	_ensure_sprite()
	_update_sprite()
	queue_redraw()


## Fantasma de dano reciente para la barra (docs/23 UI-07): retiene
## el valor previo 0,5 s y luego se drena hacia el actual.
func _update_ghost(delta: float) -> void:
	if _enemy.health == null:
		return
	var frac := clampf(
		_enemy.health.current_hp / maxf(_enemy.health.max_hp, 1.0), 0.0, 1.0
	)
	if frac < _ghost_frac - 0.002:
		_ghost_frac = frac
		_ghost_delay = 0.5
	elif _ghost_frac > frac:
		if _ghost_delay > 0.0:
			_ghost_delay = maxf(_ghost_delay - delta, 0.0)
		else:
			_ghost_frac = maxf(frac, _ghost_frac - delta * 0.45)


## Construye el sprite cuando el rol ya es conocido (la definición la
## carga el controlador en su _ready, posterior al de los hijos).
func _ensure_sprite() -> void:
	if _sprite != null or _enemy == null or _enemy.def.is_empty():
		return
	var role := str(_enemy.def.get("role", ""))
	_built_role = role
	_sprite = AnimatedSprite2D.new()
	_sprite.centered = false
	var frames := SpriteFrames.new()
	# Escalas +10 % Hostigador / +7 % Bruto (docs/23 VIS-01): solo
	# representacion; radios, velocidades y FSM no cambian.
	if role == "brute":
		_sprite.offset = Vector2(-256, -407)
		_sprite.scale = Vector2(0.2, 0.2)
		_bar_top = -100.0
		_add_anim(frames, "idle", BRUTE_IDLE, true)
		_add_anim(frames, "attack", BRUTE_ATTACK, false)
		_add_anim(frames, "dead", BRUTE_DEAD, false)
		_sprite.material = _contrast_material(
			Color(1.0, 0.85, 0.6, 1.0), 0.22, 1.1, 1.08, 6.0
		)
	else:
		_sprite.offset = Vector2(-224, -337)
		_sprite.scale = Vector2(0.165, 0.165)
		_bar_top = -66.0
		_add_anim(frames, "idle", STALKER_IDLE, true)
		_add_anim(frames, "attack", STALKER_ATTACK, false)
		_add_anim(frames, "dead", STALKER_DEAD, false)
		_sprite.material = _contrast_material(
			Color(0.75, 0.95, 0.9, 1.0), 0.3, 1.12, 1.18, 7.0
		)
	_sprite.sprite_frames = frames
	add_child(_sprite)
	_sprite.play("idle")


## Material de contraste por rol: rim frio y agresivo en Hostigador,
## calido y contenido en el Bruto (docs/23 VIS-01/02).
func _contrast_material(rim: Color, rim_strength: float, contrast: float,
		saturation: float, outline_px: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = CONTRAST_SHADER
	mat.set_shader_parameter("rim_color", rim)
	mat.set_shader_parameter("rim_strength", rim_strength)
	mat.set_shader_parameter("contrast", contrast)
	mat.set_shader_parameter("saturation", saturation)
	mat.set_shader_parameter("brightness", 1.05)
	mat.set_shader_parameter("outline_px", outline_px)
	mat.set_shader_parameter(
		"outline_color", Color(0.02, 0.035, 0.045, 1.0)
	)
	return mat


func _add_anim(frames: SpriteFrames, anim: String, tex: Texture2D,
		loop: bool) -> void:
	frames.add_animation(anim)
	frames.set_animation_loop(anim, loop)
	frames.set_animation_speed(anim, 8.0)
	frames.add_frame(anim, tex)


func _update_sprite() -> void:
	if _sprite == null:
		return
	_sprite.flip_h = _enemy.facing_dir.x < 0.0
	var moving := _enemy.velocity.length() > 5.0
	var bob := -absf(sin(_walk_phase * 2.0)) * 1.8 if moving \
		else sin(_elapsed * 2.0) * 0.5
	_sprite.position = Vector2(0, bob)
	var anim := "idle"
	match _enemy.state:
		EnemyController.State.DEAD:
			anim = "dead"
			if not _death_burst_done:
				_death_burst_done = true
				# docs/23 VFX-01: 41-72 px por particula, vida mas corta.
				_spawn_burst(TEX_SALT_BURST, 20, 0.55, 1.3, 0.08, 0.14)
		EnemyController.State.ATTACK:
			anim = "attack"
		_:
			anim = "idle"
			_death_burst_done = false
	if _sprite.animation != anim:
		_sprite.play(anim)
	elif not _sprite.is_playing():
		_sprite.play(anim)
	# Flash de impacto y tinte de stagger sobre el sprite (la muerte la
	# funde el modulate del controlador, no hace falta tocarlo aqui).
	var mod := Color(1, 1, 1)
	if _flash > 0.0:
		mod = mod.lerp(
			Color(1.6, 1.45, 1.35), clampf(_flash / 0.12, 0.0, 1.0) * 0.7
		)
	if _enemy.state == EnemyController.State.STAGGER:
		mod = mod.lerp(Color(1.3, 1.15, 0.6), 0.35)
	_sprite.modulate = mod


func _draw() -> void:
	if _enemy == null or _enemy.stats == null or _enemy.health == null:
		return
	_draw_contact_shadow()
	_draw_telegraph()
	_draw_bars()


## Sombra de contacto en los pies (docs/23 VIS-01): elipse por rol,
## ancha en el Bruto (peso) y estrecha en el Hostigador.
func _draw_contact_shadow() -> void:
	var radii := Vector2(18, 6)
	if _built_role == "brute":
		radii = Vector2(27, 9)
	var points := PackedVector2Array()
	for i in range(20):
		var a := TAU * float(i) / 20.0
		points.append(
			Vector2(cos(a) * radii.x, 3.0 + sin(a) * radii.y)
		)
	draw_colored_polygon(points, Color(0.02, 0.03, 0.03, 0.3))


func _draw_telegraph() -> void:
	if _enemy.state != EnemyController.State.TELEGRAPH:
		return
	var attack := _enemy.get_current_attack()
	if attack.is_empty():
		return
	var points := CombatGeometry.sector_polygon(
		Vector2.ZERO,
		_enemy.facing_dir,
		float(attack.get("range", 48.0)),
		float(attack.get("arc_degrees", 90.0)),
		20
	)
	# Pulso suave con el progreso del telegráfico (misma area geometrica).
	var progress := clampf(
		_enemy.state_time / maxf(float(attack.get("telegraph_sec", 0.45)), 0.001),
		0.0, 1.0
	)
	var alpha := 0.22 + 0.2 * progress
	draw_colored_polygon(points, Color(0.9, 0.25, 0.2, alpha))
	var outline := PackedVector2Array(points)
	outline.append(points[0])
	draw_polyline(outline, Color(0.98, 0.5, 0.38, 0.95), 2.0)


func _draw_bars() -> void:
	var health := _enemy.health
	var radius := float(_enemy.def.get("radius", 14.0))
	# Barras por jerarquia (docs/23 UI-07): Hostigador compacta sin
	# marco; Bruto con marco de bronce, ticks de cuarto, chevron y
	# nombre; jefe reservado mas ancho. Relleno rojo apagado con
	# fantasma de dano reciente; solo visibles si hay dano (sin ruido).
	var role := str(_enemy.def.get("role", _built_role))
	var tier := 1.0
	var bar_h := 5.0
	var framed := false
	var ticks := false
	var fill := Color(0.66, 0.18, 0.14)
	if role == "brute":
		tier = 1.35
		bar_h = 7.0
		framed = true
		ticks = true
		fill = Color(0.72, 0.22, 0.16)
	elif role == "boss":
		tier = 1.8
		bar_h = 9.0
		framed = true
		ticks = true
		fill = Color(0.8, 0.16, 0.2)
	var bar_w := maxf(radius * 2.0 * tier, 34.0)
	if _enemy.state != EnemyController.State.DEAD \
			and health.current_hp < health.max_hp:
		var bar_pos := Vector2(-bar_w * 0.5, _bar_top)
		var frac := clampf(
			health.current_hp / maxf(health.max_hp, 1.0), 0.0, 1.0
		)
		if framed:
			draw_rect(Rect2(bar_pos - Vector2(2, 2),
				Vector2(bar_w + 4.0, bar_h + 4.0)),
				Color(0.72, 0.55, 0.3, 0.95), false, 1.5)
			if role == "brute":
				var chevron := PackedVector2Array([
					Vector2(0, _bar_top - 1.0),
					Vector2(-5, _bar_top - 7.0),
					Vector2(5, _bar_top - 7.0),
				])
				draw_colored_polygon(chevron, Color(0.72, 0.55, 0.3, 0.95))
			if _font != null:
				var label_text := str(_enemy.def.get("name", role.to_upper()))
				if label_text != "":
					draw_string(_font, bar_pos + Vector2(0, -4),
						label_text, HORIZONTAL_ALIGNMENT_CENTER, bar_w, 10,
						Color(0.9, 0.8, 0.6))
		_draw_bar(bar_pos, bar_w, bar_h, frac, _ghost_frac, fill, ticks)
	var threshold := float(_enemy.def.get("stagger_threshold", 0.0))
	if threshold > 0.0 \
			and (_enemy.stagger_meter > 0.0
				or _enemy.state == EnemyController.State.STAGGER):
		var frac := 1.0 if _enemy.state == EnemyController.State.STAGGER \
			else _enemy.stagger_meter / threshold
		_draw_bar(
			Vector2(-bar_w * 0.5, _bar_top + 9.0), bar_w, 4.0, frac, frac,
			Color(0.95, 0.8, 0.3), false
		)


func _draw_bar(pos: Vector2, width: float, height: float, frac: float,
		ghost_frac: float, color: Color, ticks: bool) -> void:
	draw_rect(Rect2(pos, Vector2(width, height)), Color(0.05, 0.05, 0.06, 0.85))
	var ghost_w := width * clampf(maxf(ghost_frac, frac), 0.0, 1.0)
	if ghost_w > width * clampf(frac, 0.0, 1.0) + 0.5:
		draw_rect(Rect2(pos, Vector2(ghost_w, height)),
			Color(0.88, 0.55, 0.38, 0.7))
	draw_rect(
		Rect2(pos, Vector2(width * clampf(frac, 0.0, 1.0), height)), color
	)
	if ticks:
		for i in range(1, 4):
			var tx := pos.x + width * float(i) / 4.0
			draw_line(Vector2(tx, pos.y), Vector2(tx, pos.y + height),
				Color(0.06, 0.05, 0.05, 0.85), 1.0)
