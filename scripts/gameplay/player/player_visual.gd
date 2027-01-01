extends Node2D
## Visual del Custodio con sprites GENERADOS (docs/22, ART-03).
##
## El controlador rota este nodo al apuntado continuo (360°); el sprite
## se contra-rota para permanecer erguido y se voltea con `flip_h`
## según el signo de `facing_dir.x`: la geometría de combate no
## cambia, solo cambia la representación. Animaciones de un frame por
## estado (idle/run/attack/lunge/dodge) con bob procedural; la pose
## de impacto se suma al destello de sector (misma geometría que el
## impacto, conservado de VS-01) y la esquiva deja estelas.


const TEX_IDLE: Texture2D = preload(
	"res://assets/art/characters/custodian/custodian_idle.png"
)
const TEX_RUN: Texture2D = preload(
	"res://assets/art/characters/custodian/custodian_run.png"
)
const TEX_ATTACK: Texture2D = preload(
	"res://assets/art/characters/custodian/custodian_attack.png"
)
const TEX_LUNGE: Texture2D = preload(
	"res://assets/art/characters/custodian/custodian_lunge.png"
)
const TEX_DODGE: Texture2D = preload(
	"res://assets/art/characters/custodian/custodian_dodge.png"
)
const TEX_HURT: Texture2D = preload(
	"res://assets/art/characters/custodian/custodian_hurt.png"
)
const TEX_DEAD: Texture2D = preload(
	"res://assets/art/characters/custodian/custodian_dead.png"
)
const TEX_GUARD_WAVE: Texture2D = preload(
	"res://assets/art/vfx/guard_wave.png"
)

const CANVAS_SIZE := Vector2(448, 358)
const FEET_Y := 337.0
const SPRITE_SCALE := 0.164

var _player: PlayerController = null
var _sprite: AnimatedSprite2D = null
var _walk_phase: float = 0.0
var _time: float = 0.0
var _afterimage_timer: float = 0.0
var _last_guard_v: float = -1.0
var _guard_wave_cd: float = 0.0


func _ready() -> void:
	_player = get_parent() as PlayerController
	_sprite = AnimatedSprite2D.new()
	_sprite.centered = false
	_sprite.offset = Vector2(-CANVAS_SIZE.x * 0.5, -FEET_Y)
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	add_child(_sprite)
	var frames := SpriteFrames.new()
	_add_anim(frames, "idle", TEX_IDLE, true, 6.0)
	_add_anim(frames, "run", TEX_RUN, true, 8.0)
	_add_anim(frames, "attack", TEX_ATTACK, false, 10.0)
	_add_anim(frames, "lunge", TEX_LUNGE, false, 10.0)
	_add_anim(frames, "dodge", TEX_DODGE, false, 10.0)
	_add_anim(frames, "hurt", TEX_HURT, false, 10.0)
	_add_anim(frames, "dead", TEX_DEAD, false, 10.0)
	_sprite.sprite_frames = frames
	_sprite.play("idle")


func _add_anim(frames: SpriteFrames, anim: String, tex: Texture2D,
		loop: bool, fps: float) -> void:
	frames.add_animation(anim)
	frames.set_animation_loop(anim, loop)
	frames.set_animation_speed(anim, fps)
	frames.add_frame(anim, tex)


func _process(delta: float) -> void:
	if _player == null or _player.health == null or _sprite == null:
		return
	_time += delta
	var speed := _player.velocity.length()
	var moving := speed > 12.0
	_walk_phase += speed * delta * 0.045

	# Sprite erguido pese a la rotación de apuntado del nodo padre.
	_sprite.flip_h = _player.facing_dir.x < 0.0
	_sprite.rotation = -rotation
	var bob := -absf(sin(_walk_phase * 2.0)) * 2.2 if moving \
		else sin(_time * 2.2) * 0.7
	_sprite.position = Vector2(0, bob)

	var alive := _player.health.is_alive()
	var anim := "idle"
	if not alive:
		anim = "dead"
		_sprite.modulate = Color(0.8, 0.8, 0.85)
	elif speed > 420.0:
		anim = "dodge"
		_spawn_afterimage(delta)
	elif _player.attack_flash > 0.0:
		anim = "lunge" if _player.last_cast_range > 80.0 else "attack"
	elif _player.hurt_flash > 0.05:
		anim = "hurt"
	elif moving:
		anim = "run"
	if alive:
		var hurt_t := 0.0
		if _player.hurt_flash > 0.0:
			hurt_t = clampf(_player.hurt_flash / 0.18, 0.0, 1.0)
		_sprite.modulate = Color(1, 1, 1).lerp(
			Color(1.5, 0.65, 0.55), hurt_t * 0.8
		)
	_guard_wave_cd = maxf(_guard_wave_cd - delta, 0.0)
	var guard_v := _player.get_guard_value()
	if _last_guard_v < 0.0:
		_last_guard_v = guard_v
	elif alive and guard_v > _last_guard_v + 0.5 and _guard_wave_cd <= 0.0:
		_guard_wave_cd = 0.3
		_spawn_guard_wave()
	_last_guard_v = guard_v
	if _sprite.animation != anim:
		_sprite.play(anim)
	elif not _sprite.is_playing():
		_sprite.play(anim)
	queue_redraw()


## Onda expansiva al ganar Guardia (textura generada), con cooldown
## propio para no saturar el combate.
func _spawn_guard_wave() -> void:
	var host: Node = get_parent().get_parent()
	if host == null:
		host = get_parent()
	if host == null or not (host is Node2D):
		return
	var wave := Sprite2D.new()
	wave.texture = TEX_GUARD_WAVE
	wave.modulate = Color(0.8, 1.0, 0.98, 0.85)
	wave.scale = Vector2(0.14, 0.14)
	host.add_child(wave)
	wave.global_position = _player.global_position + Vector2(0, -8)
	var tween := wave.create_tween()
	tween.set_parallel(true)
	tween.tween_property(wave, "scale", Vector2(0.27, 0.27), 0.35)
	tween.tween_property(wave, "modulate:a", 0.0, 0.35)
	tween.chain().tween_callback(wave.queue_free)


func _spawn_afterimage(delta: float) -> void:
	_afterimage_timer -= delta
	if _afterimage_timer > 0.0:
		return
	_afterimage_timer = 0.045
	var host: Node = get_parent().get_parent()
	if host == null:
		host = get_parent()
	if host == null or not (host is Node2D):
		return
	var ghost := Sprite2D.new()
	ghost.texture = TEX_DODGE
	ghost.centered = false
	ghost.offset = Vector2(-CANVAS_SIZE.x * 0.5, -FEET_Y)
	ghost.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	ghost.flip_h = _sprite.flip_h
	ghost.modulate = Color(0.6, 0.95, 0.9, 0.35)
	host.add_child(ghost)
	ghost.global_position = _player.global_position
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.3)
	tween.tween_callback(ghost.queue_free)


func _draw() -> void:
	# Sombra de contacto (circular: este nodo rota con el apuntado).
	draw_circle(Vector2(1, 5), 13.0, Color(0.04, 0.04, 0.04, 0.3))
	if _player == null or _player.health == null:
		return
	if not _player.health.is_alive():
		return
	# Destello del sector al atacar (misma geometría que el impacto;
	# sutil: la pose del sprite ya lleva la estela del arma).
	if _player.attack_flash > 0.0:
		var alpha := clampf(_player.attack_flash / 0.14, 0.0, 1.0) * 0.2
		var points := CombatGeometry.sector_polygon(
			Vector2.ZERO, Vector2.RIGHT,
			_player.last_cast_range, _player.last_cast_arc, 14
		)
		draw_colored_polygon(points, Color(0.75, 0.95, 0.9, alpha))
