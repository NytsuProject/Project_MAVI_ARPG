class_name HealthComponent
extends Node
## Vida de un actor (jugador o enemigo), VS-01 docs/19 §10.
##
## Recibe dano ya resuelto por DamageResolver (este componente no calcula
## mitigacion: eso es del resolver por tipo y de la defensa del actor).
## `taken_multiplier` es del DEFENSOR (p. ej. vulnerable durante stagger);
## nunca lo pone el atacante. Invulnerabilidad temporal propia (esquiva):
## sin escalas de tiempo globales.

signal health_changed(current_hp: float, maximum_hp: float)
signal died
signal healed(amount: float)

var max_hp: float = 100.0
var current_hp: float = 100.0
var invulnerable_remaining: float = 0.0
var _dead: bool = false


func setup(p_max_hp: float) -> void:
	max_hp = maxf(p_max_hp, 1.0)
	current_hp = max_hp
	invulnerable_remaining = 0.0
	_dead = false


func apply_damage(amount: float, taken_multiplier: float = 1.0) -> float:
	## Devuelve el dano realmente aplicado (0 si invulnerable/muerto/invalido).
	if _dead or amount <= 0.0 or not is_finite(amount):
		return 0.0
	if invulnerable_remaining > 0.0:
		return 0.0
	var applied := amount * maxf(taken_multiplier, 0.0)
	if not is_finite(applied) or applied <= 0.0:
		return 0.0
	current_hp = maxf(current_hp - applied, 0.0)
	health_changed.emit(current_hp, max_hp)
	if current_hp <= 0.0 and not _dead:
		_dead = true
		died.emit()
	return applied


func heal(amount: float) -> float:
	if _dead or amount <= 0.0 or not is_finite(amount):
		return 0.0
	var before := current_hp
	current_hp = minf(current_hp + amount, max_hp)
	var gained := current_hp - before
	if gained > 0.0:
		health_changed.emit(current_hp, max_hp)
		healed.emit(gained)
	return gained


func full_restore() -> void:
	current_hp = max_hp
	invulnerable_remaining = 0.0
	_dead = false
	health_changed.emit(current_hp, max_hp)


func set_invulnerable(duration_sec: float) -> void:
	invulnerable_remaining = maxf(invulnerable_remaining, maxf(duration_sec, 0.0))


func is_invulnerable() -> bool:
	return invulnerable_remaining > 0.0


func is_alive() -> bool:
	return not _dead and current_hp > 0.0


func tick(delta: float) -> void:
	## Manual para tests sin escena; en juego lo llama _physics_process.
	if invulnerable_remaining > 0.0:
		invulnerable_remaining = maxf(invulnerable_remaining - delta, 0.0)


func _physics_process(delta: float) -> void:
	tick(delta)
